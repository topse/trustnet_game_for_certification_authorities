import 'package:trustnet_shared/trustnet_shared.dart'
    hide ConnectionCase, SignatureSteps;

import '../domain/catalog/defect_texts.dart';
import '../domain/catalog/explanations.dart';
import '../domain/catalog/rejection_reasons.dart';
import '../domain/catalog/theft_texts.dart';
import '../domain/catalog/verdict_texts.dart';
import '../domain/game/game.dart';
import '../domain/pki/pki.dart';
import 'certificate_details.dart';

/// Everything in this file gives solutions away. It may only reach a company
/// where the rules resolve a case (Architektur §8).

/// What is wrong with [issued], a certificate of the [issuer]. The texts
/// address the issuer or, [forExaminer], the company it was presented to.
List<String> issuedDefectTexts(
  Company issuer,
  IssuedCertificate issued,
  Iterable<Defect> defects, {
  bool forExaminer = false,
}) {
  final request = issued.answered.request;
  final certificate = issued.certificate;
  final signer = issued.signer;
  return [
    for (final defect in defects)
      defectText(
        defect,
        purpose: request.purpose,
        names: hostNames(certificate.subject, certificate.extensions.dnsNames),
        hostName: request.hostName,
        subtree: request.customer.subtree,
        namespace: signer?.namespace ?? issuer.namespace,
        otherSigner: signer == null || signer.slug == issuer.slug
            ? null
            : signer.name,
        issuerName: forExaminer ? issuer.name : null,
      ),
  ];
}

/// Why the projection's example of a stolen certificate was to be rejected. It
/// is revoked and otherwise flawless, as the [example] is.
CaseResolution stolenExampleResolution(Assessment example) =>
    connectionResolution(example).copyWith(
      explanation: [
        stolenExplanation(
          example.connection.issuer.name,
          revoked: true,
          hasList: true,
          decision: null,
        ),
      ],
    );

/// Why a certificate at the gate was to be trusted or rejected; [expired] if
/// nobody judged it in time. The [decision] on it matters for a stolen one.
CaseResolution connectionResolution(
  Assessment assessment, {
  Decision? decision,
  bool expired = false,
}) {
  final connection = assessment.connection;
  final defects = assessment.defects;
  final offered = reasonsOfRound(connection.round);
  final revoked = defects.contains(Defect.revoked);
  final stolen = connection.source is StolenSource;
  List<String> texts(Iterable<Defect> defects) => switch (connection.source) {
    StudentSource(:final issuer, :final certificate) => issuedDefectTexts(
      issuer,
      certificate,
      defects,
      forExaminer: true,
    ),
    AttackSource() || NeighbourSource() => _forgeryTexts(connection, defects),
  };
  return CaseResolution(
    rightVerdict: defects.isEmpty
        ? trustText
        : rejectText([
            // Any reason is right for a wrong validity; none explains it.
            if (!defects.contains(Defect.time))
              for (final reason in assessment.rightReasons)
                if (offered.contains(reason)) reason,
          ]),
    explanation: [
      if (expired) expiredText,
      ...switch (connection.source) {
        AttackSource(:final attack, :final disguised) => attackExplanation(
          attack,
          disguised: disguised,
          issuerName: connection.issuer.name,
          ownerName: connection.owner.name,
          certifiedName: connection.certificate.subject.commonName!,
          target: connection.target,
        ),
        NeighbourSource() => neighbourExplanation(connection.owner.name),
        StolenSource(:final issuer) => [
          stolenExplanation(
            issuer.name,
            revoked: revoked,
            hasList: assessment.issuerList != null,
            decision: decision,
          ),
        ],
        StudentSource(:final issuer, :final certificate)
            when assessment.onlyRevoked =>
          revokedExplanation(certificate.signer?.name ?? issuer.name),
        StudentSource(:final issuer) => studentExplanation(
          issuer.name,
          texts(defects),
        ),
      },
    ],
    certificate: certificateDetails(connection.certificate),
    highlighted: {
      ...highlightedFields(defects),
      if (stolen) CertificateField.serialNumber,
    },
    revocationList: revoked || stolen
        ? revocationListView(assessment.issuerList)
        : null,
    chain: chainPicture(
      assessment.chain,
      texts,
      issuedByPupils: connection.source is StudentSource,
    ),
  );
}

List<String> _forgeryTexts(
  ConnectionCase connection,
  Iterable<Defect> defects,
) {
  final certificate = connection.certificate;
  return [
    for (final defect in defects)
      defectText(
        defect,
        purpose: Purpose.tlsServer,
        names: hostNames(certificate.subject, certificate.extensions.dnsNames),
        hostName: connection.target,
        // Only the counter's texts need it.
        subtree: connection.target,
        namespace: connection.issuer.namespace,
        issuerName: connection.issuer.name,
      ),
  ];
}

/// The traced [chain] with the words of [texts] for the defects of the presented
/// certificate, which may be [issuedByPupils]. Those of the others have words of
/// their own (Katalog §6).
ChainPicture chainPicture(
  List<ChainLink> chain,
  List<String> Function(Iterable<Defect>) texts, {
  bool issuedByPupils = true,
}) {
  final last = chain.last;
  final end = last.cert;
  return ChainPicture(
    boxes: [
      for (final link in chain)
        ChainBox(
          certificate: certificateDetails(link.cert),
          name: _nameOf(link.cert.subject),
          origin: switch (link.origin) {
            LinkOrigin.presented => ChainOrigin.presented,
            LinkOrigin.sentAlong => ChainOrigin.sentAlong,
            LinkOrigin.directory => ChainOrigin.directory,
          },
          signatureMatches: link.signatureMatches,
          defects: _boxTexts(link, texts, issuedByPupils: issuedByPupils),
        ),
    ],
    missingAnchor: last.issuerFound
        ? null
        : missingAnchorText(
            selfSigned: end.issuer == end.subject,
            issuer: _nameOf(end.issuer),
          ),
  );
}

List<String> _boxTexts(
  ChainLink link,
  List<String> Function(Iterable<Defect>) texts, {
  required bool issuedByPupils,
}) {
  final presented = link.origin == LinkOrigin.presented;
  return [
    for (final defect in link.defects)
      ...switch (defect) {
        Defect.signature when !presented || !issuedByPupils => [
          forgedSignatureText(_nameOf(link.cert.issuer)),
        ],
        Defect.issuerNotCa when !presented => [
          unfitIssuerText(isCa: mayIssue(link.cert)),
        ],
        _ => texts([defect]),
      },
  ];
}

String _nameOf(DistinguishedName name) => name.commonName ?? '$name';

/// The checks a certificate for a request has to pass in its round. Defects
/// that count later are not told before their rule is introduced (Spielregeln
/// §6.3), so their checks are left out.
List<ChecklistItem> checklistOf(IssuedCertificate issued) => [
  for (final MapEntry(key: defect, value: text) in checklistTexts.entries)
    // There is no target at the counter.
    if (defect != Defect.targetName &&
        effectiveFromRound(defect) <= issued.round)
      ChecklistItem(text: text, passed: !issued.defects.contains(defect)),
];

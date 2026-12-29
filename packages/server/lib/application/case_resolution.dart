import 'package:trustnet_shared/trustnet_shared.dart'
    hide ConnectionCase, SignatureSteps;

import '../domain/catalog/defect_texts.dart';
import '../domain/catalog/explanations.dart';
import '../domain/catalog/rejection_reasons.dart';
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

/// Why a request was to be issued and what is wrong with the [issued]
/// certificate; without one the request has expired.
CaseResolution requestResolution(
  Company issuer, {
  IssuedCertificate? issued,
  List<Defect> defects = const [],
  List<ChainLink>? chain,
}) => CaseResolution(
  rightVerdict: issueText,
  explanation: switch (issued) {
    null => const [expiredText, expiredRequestText],
    final issued when defects.isNotEmpty => issuedDefectTexts(
      issuer,
      issued,
      defects,
    ),
    _ => requestExplanation(),
  },
  certificate: issued == null ? null : certificateDetails(issued.certificate),
  highlighted: highlightedFields(defects),
  chain: chain == null || issued == null
      ? null
      : chainPicture(
          chain,
          (defects) => issuedDefectTexts(issuer, issued, defects),
        ),
);

/// Why a certificate at the gate was to be trusted or rejected; [expired] if
/// nobody judged it in time.
CaseResolution connectionResolution(
  Assessment assessment, {
  bool expired = false,
}) {
  final connection = assessment.connection;
  final defects = assessment.defects;
  final offered = reasonsOfRound(connection.round);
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
        AttackSource(:final attack) => attackExplanation(
          attack,
          issuerName: connection.namedCompany,
        ),
        NeighbourSource() => neighbourExplanation(connection.namedCompany),
        StudentSource(:final issuer) => studentExplanation(
          issuer.name,
          texts(defects),
        ),
      },
    ],
    certificate: certificateDetails(connection.certificate),
    highlighted: highlightedFields(defects),
    chain: chainPicture(assessment.chain, texts),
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
        // No attack so far has a defect whose text needs these two.
        subtree: connection.target,
        namespace: connection.target,
        issuerName: connection.namedCompany,
      ),
  ];
}

/// The traced [chain] with the words of [texts] for its defects.
ChainPicture chainPicture(
  List<ChainLink> chain,
  List<String> Function(Iterable<Defect>) texts,
) {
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
          defects: texts(link.defects),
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

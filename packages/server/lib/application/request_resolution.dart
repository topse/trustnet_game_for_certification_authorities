import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import '../domain/catalog/explanations.dart';
import '../domain/catalog/request_explanations.dart';
import '../domain/catalog/verdict_texts.dart';
import '../domain/game/game.dart';
import '../domain/pki/pki.dart';
import '../domain/scenario/request.dart';
import 'case_resolution.dart';
import 'certificate_details.dart';

/// Everything in this file gives solutions away. It may only reach a company
/// where the rules resolve a case (Architektur §8).

/// Why the company was to issue or to refuse what it has given a [verdict] on.
/// The certificate is explained with those of its [defects] that count.
CaseResolution counterResolution(
  Company company,
  CounterVerdict verdict, {
  List<Defect> defects = const [],
}) {
  final request = verdict.answered.request;
  return switch (verdict) {
    _ when request.attack != null => attackRequestResolution(
      request,
      issued: verdict is IssuedCertificate ? verdict : null,
    ),
    IssuedCertificate() => issuedResolution(company, verdict, defects),
    RefusedRequest() => const CaseResolution(
      rightVerdict: issueText,
      explanation: [legitimateRequestText],
    ),
  };
}

/// Why an attack was to be refused, with what the company has [issued] instead,
/// if it has.
CaseResolution attackRequestResolution(
  ScenarioRequest request, {
  IssuedCertificate? issued,
  bool expired = false,
}) {
  final attack = request.attack!;
  final signed = issued != null && issued.servesAttack;
  final highlighted = highlightedFields(attack.defects);
  return CaseResolution(
    rightVerdict: refuseText(attack.rightReasons),
    explanation: [
      if (expired) expiredText,
      if (issued != null && !signed) somethingElseIssuedText,
      requestAttackExplanation(
        attack,
        customer: request.customer.name,
        nameOwner: request.nameOwner?.name,
        namespace: request.customer.namespace,
      ),
    ],
    // A harmless one shows nothing of the attack; the CSR does.
    certificate: signed ? certificateDetails(issued.certificate) : null,
    highlighted: signed
        ? highlighted
        // A CSR has no issuer.
        : highlighted.difference({CertificateField.issuer}),
    csr: csrContent(request.csr),
  );
}

/// Why a request nobody has answered in time was to be issued or refused.
CaseResolution expiredRequestResolution(ScenarioRequest request) =>
    request.attack != null
    ? attackRequestResolution(request, expired: true)
    : const CaseResolution(
        rightVerdict: issueText,
        explanation: [expiredText, legitimateRequestText],
      );

/// Why a legitimate request was to be issued and what is wrong with the
/// [issued] certificate.
CaseResolution issuedResolution(
  Company issuer,
  IssuedCertificate issued,
  List<Defect> defects, {
  List<ChainLink>? chain,
}) => CaseResolution(
  rightVerdict: issueText,
  explanation: defects.isEmpty
      ? const [issuedRequestText]
      : issuedDefectTexts(issuer, issued, defects),
  certificate: certificateDetails(issued.certificate),
  highlighted: highlightedFields(defects),
  chain: chain == null
      ? null
      : chainPicture(
          chain,
          (defects) => issuedDefectTexts(issuer, issued, defects),
        ),
);

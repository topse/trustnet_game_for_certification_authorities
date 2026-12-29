import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;
import 'package:trustnet_shared/trustnet_shared.dart'
    as shared
    show ConnectionCase;

import '../domain/game/game.dart';
import '../domain/pki/pki.dart' show Purpose;
import 'case_resolution.dart';
import 'certificate_details.dart';

/// What the [company] works on, or null if it has no desk. Only briefing cases
/// it has judged and complaints say what is right.
DeskView? deskView(Game game, Company company) {
  final counter = game.deskOf(company);
  final gate = game.gateOf(company);
  if (counter == null || gate == null) return null;
  return DeskView(
    counter: [
      for (final place in counter)
        CounterSlot(
          request: switch (place.open) {
            null => null,
            final open => RequestCase(
              id: open.id,
              request: _customerRequest(open),
              briefing: open.briefing,
              remaining: place.remaining,
            ),
          },
          briefing: switch (place.judgedBriefing) {
            null => null,
            final issued => _judgedRequest(company, issued),
          },
          lastClosed: place.lastClosed,
        ),
    ],
    complaints: [
      for (final complaint in game.complaintsOf(company))
        _complaintCase(company, complaint),
    ],
    gate: [
      for (final place in gate)
        GateSlot(
          connection: switch (place.open) {
            null => null,
            final open => _connectionCase(open, place.remaining),
          },
          briefing: switch (place.judgedBriefing) {
            null => null,
            final verdict => _judgedConnection(verdict),
          },
          lastClosed: place.lastClosed,
        ),
    ],
    rejectionReasons: game.offeredReasons,
    checksByHand: game.checksByHand,
  );
}

JudgedBriefing _judgedRequest(Company company, IssuedCertificate issued) {
  final defects = effectiveDefects(issued.defects, issued.round);
  return JudgedBriefing(
    id: issued.answered.id,
    subject: issued.answered.request.hostName,
    verdict: Verdict.issued,
    reason: null,
    right: defects.isEmpty,
    resolution: requestResolution(company, issued: issued, defects: defects),
    checklist: checklistOf(issued),
  );
}

JudgedBriefing _judgedConnection(GateVerdict verdict) => JudgedBriefing(
  id: verdict.connection.id,
  subject: verdict.connection.target,
  verdict: verdictOn(verdict.decision),
  reason: verdict.reason,
  right: verdict.decisionRight,
  resolution: connectionResolution(verdict.assessment),
  checklist: const [],
);

/// The verdict a [decision] at the gate is.
Verdict verdictOn(Decision decision) => switch (decision) {
  Decision.trust => Verdict.trusted,
  Decision.reject => Verdict.rejected,
};

ComplaintCase _complaintCase(Company company, Complaint complaint) {
  final rejected = complaint.rejected;
  final retry = complaint.retry;
  return ComplaintCase(
    id: complaint.id,
    rejectedBy: complaint.rejectedBy,
    request: _customerRequest(rejected.answered),
    certificate: certificateDetails(rejected.certificate),
    defects: issuedDefectTexts(company, rejected, complaint.defects),
    chain: chainPicture(
      complaint.chain,
      (defects) => issuedDefectTexts(company, rejected, defects),
    ),
    retryDefects: retry == null
        ? const []
        : issuedDefectTexts(company, retry.attempt, retry.defects),
  );
}

shared.ConnectionCase _connectionCase(
  ConnectionCase open,
  Duration? remaining,
) => shared.ConnectionCase(
  id: open.id,
  target: open.target,
  chain: [for (final c in open.chain) certificateDetails(c)],
  checks: [
    for (final (:certificate, :keyOrigin, :keyCertificate, :matches)
        in open.checks)
      SignatureCheck(
        certificate: hexWithColons(certificate.fingerprint),
        certificateName: certificate.subject.commonName ?? '',
        keyOrigin: keyOrigin,
        keyCertificate: hexWithColons(keyCertificate.fingerprint),
        keyName: keyCertificate.subject.commonName ?? '',
        matches: matches,
      ),
  ],
  briefing: open.briefing,
  remaining: remaining,
);

CustomerRequest _customerRequest(CounterCase open) {
  final request = open.request;
  return CustomerRequest(
    coverLetter: request.coverLetter,
    purpose: switch (request.purpose) {
      Purpose.tlsServer => CertificatePurpose.tlsServer,
      Purpose.tlsClient => CertificatePurpose.tlsClient,
    },
    customer: CustomerFile(
      number: request.customer.number,
      name: request.customer.name,
      subtree: request.customer.subtree,
    ),
    hostName: request.hostName,
    csrPem: request.csr.toPem(),
    csrFileName: request.csrFileName,
  );
}

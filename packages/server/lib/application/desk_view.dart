import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;
import 'package:trustnet_shared/trustnet_shared.dart'
    as shared
    show ConnectionCase;

import '../domain/game/game.dart';
import '../domain/pki/pki.dart' show Defect, Purpose;
import 'case_resolution.dart';
import 'certificate_details.dart';
import 'hints_view.dart';
import 'request_resolution.dart';
import 'side_task_view.dart';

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
              request: _customerRequest(game, open),
              briefing: open.briefing,
              remaining: place.remaining,
              hints: requestHints(game, company, open),
            ),
          },
          briefing: switch (place.judgedBriefing) {
            null => null,
            final verdict => _judgedRequest(company, verdict),
          },
          lastClosed: place.lastClosed,
        ),
    ],
    notice: _urgentNotice(game, company),
    complaints: [
      for (final complaint in game.complaintsOf(company))
        _complaintCase(game, company, complaint),
    ],
    gate: [
      for (final place in gate)
        GateSlot(
          connection: switch (place.open) {
            null => null,
            final open => _connectionCase(game, open, place.remaining),
          },
          briefing: switch (place.judgedBriefing) {
            null => null,
            final verdict => _judgedConnection(verdict),
          },
          lastClosed: place.lastClosed,
        ),
    ],
    refusalReasons: game.offeredRefusalReasons,
    rejectionReasons: game.offeredReasons,
    checksByHand: game.checksByHand,
    sideTask: switch (game.sideTaskOf(company)) {
      null => null,
      (:final task, :final remaining) => sideTaskView(
        task,
        remaining: remaining,
      ),
    },
  );
}

UrgentNotice? _urgentNotice(Game game, Company company) =>
    switch (game.noticeOf(company)) {
      null => null,
      (:final notice, :final since) => UrgentNotice(
        id: notice.id,
        customerName: notice.certificate.answered.request.customer.name,
        hostName: notice.certificate.answered.request.hostName,
        certificate: certificateDetails(notice.certificate.certificate),
        sinceReceived: since,
        revokedAfter: notice.revokedAfter,
        revoked: company.hasRevoked(notice.certificate.certificate),
        hints: noticeHints(game, notice),
      ),
    };

JudgedBriefing _judgedRequest(Company company, CounterVerdict verdict) {
  final defects = switch (verdict) {
    IssuedCertificate(:final defects, :final round) => effectiveDefects(
      defects,
      round,
    ),
    RefusedRequest() => const <Defect>[],
  };
  final attack = verdict.answered.request.attack;
  return JudgedBriefing(
    id: verdict.answered.id,
    subject: verdict.answered.request.hostName,
    verdict: switch (verdict) {
      IssuedCertificate() => Verdict.issued,
      RefusedRequest() => Verdict.refused,
    },
    reason: null,
    refusalReason: verdict is RefusedRequest ? verdict.reason : null,
    right: switch (verdict) {
      IssuedCertificate() => attack == null && defects.isEmpty,
      RefusedRequest(:final right) => right,
    },
    resolution: counterResolution(company, verdict, defects: defects),
    checklist: verdict is IssuedCertificate && attack == null
        ? checklistOf(verdict)
        : const [],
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

ComplaintCase _complaintCase(Game game, Company company, Complaint complaint) {
  final rejected = complaint.rejected;
  final retry = complaint.retry;
  return ComplaintCase(
    id: complaint.id,
    rejectedBy: complaint.rejectedBy,
    request: _customerRequest(game, rejected.answered),
    certificate: certificateDetails(rejected.certificate),
    defects: issuedDefectTexts(company, rejected, complaint.defects),
    chain: chainPicture(
      complaint.chain,
      (defects) => issuedDefectTexts(company, rejected, defects),
    ),
    retryDefects: retry == null
        ? const []
        : issuedDefectTexts(company, retry.attempt, retry.defects),
    revoked: game.complaintRevoked(company, complaint),
    replaced: complaint.replacement != null,
  );
}

shared.ConnectionCase _connectionCase(
  Game game,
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
  hints: connectionHints(game, open),
);

CustomerRequest _customerRequest(Game game, CounterCase open) {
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
    csr: game.showsCsrContent ? csrContent(request.csr) : null,
  );
}

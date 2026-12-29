import 'package:trustnet_shared/trustnet_shared.dart';

import '../domain/catalog/attacks.dart';
import '../domain/catalog/source_names.dart';
import '../domain/game/game.dart' hide ConnectionCase;
import 'case_resolution.dart';

/// Everything in this file gives solutions away and is for the console only.

/// The latest urgent notice of the [company]; null if there was none.
NoticeRecord? noticeRecord(Game game, Company company) =>
    switch (game.latestNoticeOf(company)) {
      null => null,
      (:final notice, :final since) => NoticeRecord(
        round: notice.round,
        hostName: notice.certificate.answered.request.hostName,
        sinceReceived: since,
        revokedAfter: notice.revokedAfter,
        uses: notice.uses,
      ),
    };

/// What happened at the counter of the [company] in the whole game.
CounterRecord counterRecord(Game game, Company company) {
  final (:open, :expired, :issued, :refused) = game.counterRecordOf(company);
  return CounterRecord(
    open: open,
    expired: expired,
    issued: [
      for (final certificate in issued.reversed)
        IssuedRecord(
          round: certificate.round,
          customerName: certificate.answered.request.customer.name,
          hostName: certificate.answered.request.hostName,
          defects: [
            for (final defect in certificate.defects)
              DefectNote(
                text: issuedDefectTexts(company, certificate, [defect]).single,
                effectiveFromRound: effectiveFromRound(defect),
              ),
          ],
          complaint: certificate.complaint,
          attack: certificate.answered.request.attack?.title,
        ),
    ],
    refused: [
      for (final RefusedRequest(:answered, :reason, :reasonRight)
          in refused.reversed)
        RefusedRecord(
          round: answered.round,
          customerName: answered.request.customer.name,
          hostName: answered.request.nameInCsr,
          reason: reason,
          attack: answered.request.attack?.title,
          reasonRight: reasonRight,
        ),
    ],
  );
}

/// The same for the gate.
GateRecord gateRecord(Game game, Company company) {
  final (:open, :expired, :verdicts) = game.gateRecordOf(company);
  return GateRecord(
    open: open,
    expired: expired,
    verdicts: [
      for (final verdict in verdicts.reversed)
        GateVerdictRecord(
          round: verdict.connection.round,
          target: verdict.connection.target,
          source: switch (verdict.connection.source) {
            AttackSource(:final attack) => attack.title,
            NeighbourSource() => neighbourSourceName,
            StolenSource(:final issuer) => stolenSourceName(issuer.name),
            StudentSource(:final issuer) => studentSourceName(issuer.name),
          },
          decision: verdict.decision,
          decisionRight: verdict.decisionRight,
          reasonRight: verdict.reasonRight,
        ),
    ],
  );
}

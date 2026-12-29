import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import '../domain/catalog/theft_texts.dart';
import '../domain/game/game.dart';
import '../domain/scoring/network_trust.dart';
import '../domain/scoring/played_round.dart';
import '../domain/scoring/scoring_event.dart';
import 'certificate_details.dart';

/// Everything in this file gives solutions away. It may only reach a company
/// where the rules resolve a case (Architektur §8).

/// The line of an urgent notice, with what the use of the stolen certificate
/// has cost its issuer among the events [ofRound]. The explanation counts what
/// has happened in all rounds [upToRound].
SettledCase settledNotice(
  NoticeSettled settled, {
  required List<ScoringEvent> ofRound,
  required Iterable<PlayedRound> upToRound,
}) {
  final notice = settled.notice;
  final certificate = notice.certificate;
  final uses = _usesOf(notice, ofRound);
  final allUses = [
    for (final round in upToRound) ..._usesOf(notice, round.events),
  ];
  // Of the cases S3 and of a copy that stood at a gate already.
  final verdicts = [
    for (final round in upToRound)
      for (final event in round.events)
        if (event is ConnectionJudged && event.afterTheft)
          if (event.verdict.connection.source
              case StudentSource(certificate: final presented)
              when presented == certificate)
            event,
  ];
  return SettledCase(
    id: notice.id,
    desk: settled.desk,
    briefing: settled.briefing,
    complaint: false,
    notice: true,
    subject: certificate.answered.request.hostName,
    verdict: settled.revokedAfter == null ? Verdict.expired : Verdict.revoked,
    reason: null,
    right: settled.right,
    points: uses.fold(settled.points, (sum, use) => sum + use.points),
    damage: rounded(uses.fold(0, (sum, use) => sum + use.damage)),
    resolution: CaseResolution(
      rightVerdict: revokeText,
      explanation: noticeExplanation(
        revokedAfter: settled.revokedAfter,
        uses: allUses.where((use) => !use.afterRevocation).length,
        laterUses: allUses.where((use) => use.afterRevocation).length,
        warned: verdicts.where((v) => !v.trusted && v.right).length,
        trusted: verdicts.any((v) => v.trusted),
      ),
      certificate: certificateDetails(certificate.certificate),
      highlighted: const {CertificateField.serialNumber},
      revocationList: revocationListView(settled.list),
    ),
  );
}

Iterable<StolenCertificateUsed> _usesOf(
  Notice notice,
  Iterable<ScoringEvent> events,
) => events.whereType<StolenCertificateUsed>().where(
  (use) => use.notice == notice,
);

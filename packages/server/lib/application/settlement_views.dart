import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart';

import '../domain/catalog/attacks.dart';
import '../domain/catalog/briefings.dart';
import '../domain/catalog/verdict_texts.dart';
import '../domain/game/game.dart' hide ConnectionCase;
import '../domain/scoring/network_trust.dart';
import '../domain/scoring/played_round.dart';
import '../domain/scoring/ranking.dart';
import '../domain/scoring/scorebook.dart';
import '../domain/scoring/scoring_event.dart';
import 'case_resolution.dart';
import 'desk_view.dart';
import 'notice_resolution.dart';
import 'request_resolution.dart';
import 'side_task_view.dart';

/// All rounds the [company] has behind it, the running one not among them.
SettlementsView settlementsView(Scorebook scores, Company company) =>
    SettlementsView(
      rounds: [
        for (final (index, round) in scores.settled.indexed)
          // A company that got its first CA later has no part in it.
          for (final standing in round.ranking)
            if (standing.company == company)
              _roundSettlement(
                round,
                standing,
                upToRound: scores.settled.take(index + 1),
              ),
      ],
    );

RoundSettlement _roundSettlement(
  PlayedRound round,
  Standing standing, {
  required Iterable<PlayedRound> upToRound,
}) {
  final company = standing.company;
  final events = round.eventsOf(company).toList();
  final hints = events.whereType<HintBought>();
  return RoundSettlement(
    round: round.number,
    topic: briefings[round.number - 1].topic,
    points: events.fold(0, (sum, event) => sum + event.points),
    total: standing.points,
    rank: standing.rank,
    companyCount: round.ranking.length,
    trustBefore: rounded(round.trustBefore),
    trustAfter: rounded(round.trustAfter),
    cases: _settledCases(company, round.casesOf(company).toList(), upToRound),
    ownCertificates: _ownCertificates(round, company),
    hints: hints.isEmpty
        ? null
        : BoughtHints(
            count: hints.length,
            points: hints.fold(0, (sum, hint) => sum + hint.points),
          ),
    sideTask: switch (round.sideTasks[company]) {
      null => null,
      final task => sideTaskView(task),
    },
  );
}

List<SettledCase> _settledCases(
  Company company,
  List<CaseEvent> events,
  Iterable<PlayedRound> upToRound,
) {
  // The deduction for a faulty certificate belongs to its case, if that was in
  // the same round.
  final issuedFaulty = {
    for (final event in events)
      if (event is RequestIssued && !event.right) event.certificate,
  };
  final due = {
    for (final event in events)
      if (event is FaultDue && issuedFaulty.contains(event.certificate))
        event.certificate: event,
  };
  return [
    for (final event in events)
      if (event is NoticeSettled)
        settledNotice(event, ofRound: events, upToRound: upToRound)
      else if (event is StolenCertificateUsed)
        // It stands in the line of its notice.
        ...const <SettledCase>[]
      else if (event is! FaultDue || !due.containsKey(event.certificate))
        _settledCase(
          company,
          event,
          event is RequestIssued ? due[event.certificate] : null,
        ),
  ];
}

SettledCase _settledCase(Company company, CaseEvent event, FaultDue? due) {
  final (
    :String id,
    :String subject,
    :Verdict verdict,
    :RejectionReason? reason,
    :CaseResolution resolution,
  ) = switch (event) {
    RequestIssued(:final certificate, :final defects) => (
      id: certificate.answered.id,
      subject: certificate.answered.request.hostName,
      verdict: Verdict.issued,
      reason: null,
      resolution: counterResolution(
        company,
        certificate,
        defects: due?.defects ?? defects,
      ),
    ),
    RequestRefused(:final refused) => (
      id: refused.answered.id,
      subject: refused.answered.request.hostName,
      verdict: Verdict.refused,
      reason: null,
      resolution: counterResolution(company, refused),
    ),
    FaultDue(:final certificate, :final defects) => (
      id: certificate.answered.id,
      subject: certificate.answered.request.hostName,
      verdict: Verdict.issued,
      reason: null,
      resolution: issuedResolution(company, certificate, defects),
    ),
    RequestExpired(:final request) => (
      id: request.id,
      subject: request.request.hostName,
      verdict: Verdict.expired,
      reason: null,
      resolution: expiredRequestResolution(request.request),
    ),
    ComplaintResolved(:final complaint, :final defects, :final chain) => (
      id: complaint.id,
      subject: complaint.rejected.answered.request.hostName,
      verdict: Verdict.issued,
      reason: null,
      resolution: issuedResolution(
        company,
        complaint.rejected,
        defects,
        chain: chain,
      ),
    ),
    ConnectionJudged(verdict: final judged) => (
      id: judged.connection.id,
      subject: judged.connection.target,
      verdict: verdictOn(judged.decision),
      reason: judged.reason,
      resolution: connectionResolution(
        judged.assessment,
        decision: judged.decision,
      ),
    ),
    ConnectionExpired(:final assessment) => (
      id: assessment.connection.id,
      subject: assessment.connection.target,
      verdict: Verdict.expired,
      reason: null,
      resolution: connectionResolution(assessment, expired: true),
    ),
    NoticeSettled() ||
    StolenCertificateUsed() => throw ArgumentError.value(event, 'event'),
  };
  return SettledCase(
    id: id,
    desk: event.desk,
    briefing: event.briefing,
    complaint: event is ComplaintResolved,
    subject: subject,
    verdict: verdict,
    reason: reason,
    refusalReason: event is RequestRefused ? event.refused.reason : null,
    right: event.right,
    points: event.points + (due?.points ?? 0),
    damage: rounded(event.damage),
    resolution: resolution,
  );
}

OwnCertificates _ownCertificates(PlayedRound round, Company company) {
  var trusted = 0, rejected = 0;
  for (final event in round.events.whereType<ConnectionJudged>()) {
    final source = event.verdict.connection.source;
    if (source is! StudentSource || source.issuer != company) continue;
    event.trusted ? trusted++ : rejected++;
  }
  return OwnCertificates(trusted: trusted, rejected: rejected);
}

/// The [standings] next to the ranks after the round before the last one.
List<RankedCompany> rankingView(Scorebook scores, List<Standing> standings) {
  final before = {
    for (final standing in scores.previousRanking)
      standing.company: standing.rank,
  };
  return [
    for (final standing in standings)
      RankedCompany(
        rank: standing.rank,
        name: standing.company.name,
        points: standing.points,
        previousRank: before[standing.company],
      ),
  ];
}

/// Only once the game has ended.
FinalStandings? finalStandings(Game game) =>
    game.status.state != GameState.ended
    ? null
    : FinalStandings(
        result: game.scores.classResult,
        trust: rounded(game.scores.trust.now),
        ranking: rankingView(game.scores, game.scores.ranking()),
      );

/// What the projection shows of the settlement. Anyone can read it, so nothing
/// of a later step is in it.
ProjectedSettlement? projectedSettlement(Game game) {
  final settlement = game.settlement;
  if (settlement == null) return null;
  final round = settlement.round;
  final step = settlement.step;
  final featured = settlement.featuredAttack;
  var trust = round.trustBefore;
  return ProjectedSettlement(
    step: step,
    trustBefore: rounded(round.trustBefore),
    trustAfter: rounded(round.trustAfter),
    incidents: [
      for (final incident in settlement.incidents)
        Incident(
          name: incident.attack?.shortName ?? issuingErrorName,
          deceived: incident.deceived,
          companyCount: incident.companyCount,
          desk: incident.attack?.desk ?? Desk.gate,
          trustAfter: rounded(trust = max(0, trust - incident.damage)),
        ),
    ],
    attackOfRound: step == SettlementStep.attackOfRound && featured != null
        ? AttackOfRound(
            name: featured.shortName,
            resolution: switch (featured) {
              GateAttack() => connectionResolution(
                game.exampleConnection(featured),
              ),
              TheftAttack() => stolenExampleResolution(
                game.exampleConnection(GateAttack.revoked),
              ),
              CounterAttack() => attackRequestResolution(
                game.exampleRequest(featured),
              ),
            },
          )
        : null,
    // As the round left it, like the settlement of each company: stations may
    // bring points meanwhile.
    ranking: step == SettlementStep.ranking
        ? rankingView(game.scores, round.ranking)
        : null,
    outlook: step == SettlementStep.outlook ? briefings[round.number] : null,
  );
}

ConsoleSettlement? consoleSettlement(Game game) {
  final settlement = game.settlement;
  if (settlement == null) return null;
  return ConsoleSettlement(
    step: settlement.step,
    outage: settlement.undecidedOutage,
    trustAfterOutage: game.config.trust.afterOutage,
    attacks: [
      for (final incident in settlement.attacks)
        AttackChoice(
          id: incident.attack!.id,
          name: incident.attack!.shortName,
          wrong: incident.wrong,
          verdicts: incident.verdicts.length,
        ),
    ],
    selectedAttack: settlement.featuredAttack?.id,
    nextRounds: [
      if (game.possibleActions.contains(GameAction.startNextRound))
        for (final briefing in briefings.take(game.config.roundCount))
          RoundChoice(
            number: briefing.round,
            topic: briefing.topic,
            played: game.scores.rounds.any((r) => r.number == briefing.round),
          ),
    ],
    proposedRound: game.proposedRound,
  );
}

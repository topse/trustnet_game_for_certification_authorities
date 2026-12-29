import 'package:trustnet_shared/trustnet_shared.dart';

import '../domain/game/game.dart';
import '../domain/scoring/played_round.dart';
import '../domain/scoring/scoring_event.dart';

HistoryView historyView(Game game) => HistoryView(
  companies: [
    for (final company in game.companies)
      CompanyHistory(
        name: company.name,
        tutorialPassed: game.tutorial.passedCount(company),
        points: game.scores.pointsOf(company, withRunning: true),
        rounds: [
          for (final round in game.scores.roundsOf(company))
            _roundOf(game, round, company),
        ],
      ),
  ],
);

CompanyRound _roundOf(Game game, PlayedRound round, Company company) {
  final notice = round.notices[company];
  return CompanyRound(
    round: round.number,
    running: round == game.scores.running,
    counter: _deskOf(game, round, company, Desk.counter),
    gate: _deskOf(game, round, company, Desk.gate),
    hints: round.eventsOf(company).whereType<HintBought>().length,
    complaints: round.complaints.where((other) => other == company).length,
    notice: notice != null,
    revokedAfter: notice?.revokedAfter,
    sideTask: round.sideTasks[company]?.progress,
    points: round.eventsOf(company).fold(0, (sum, e) => sum + e.points),
  );
}

DeskHistory _deskOf(Game game, PlayedRound round, Company company, Desk desk) {
  final (:right, :wrong, :expired) = game.scores.tallyIn(round, company, desk);
  final reasons = [
    for (final event in round.casesOf(company))
      if (event.desk == desk && !event.briefing) ?event.reasonRight,
  ];
  return DeskHistory(
    right: right,
    wrong: wrong,
    expired: expired,
    reasonsRight: reasons.where((right) => right).length,
    reasons: reasons.length,
  );
}

import 'package:dart_mappable/dart_mappable.dart';

import 'company.dart';
import 'game_status.dart';
import 'settlement.dart';

part 'projection.mapper.dart';

/// Everything the projection shows.
@MappableClass()
class ProjectionView with ProjectionViewMappable {
  const ProjectionView({
    required this.gameAddress,
    required this.companies,
    required this.game,
    required this.trust,
    required this.handledCases,
    this.sideTask,
    this.settlement,
    this.standings,
  });

  /// The address pupils type in, e.g. `http://192.168.1.20:4211`.
  final String gameAddress;

  final List<CompanySummary> companies;
  final GameStatus game;

  /// The network's trust after the last settlement, rounded; in
  /// [GameState.settlement] the [settlement] tells how it got there.
  final int trust;

  /// How many cases all companies together have judged in the running round.
  final int handledCases;

  /// That of the running round; null if it has none.
  final ProjectedSideTask? sideTask;

  /// Only in [GameState.settlement].
  final ProjectedSettlement? settlement;

  /// Only in [GameState.ended].
  final FinalStandings? standings;
}

@MappableClass()
class ProjectedSideTask with ProjectedSideTaskMappable {
  const ProjectedSideTask({required this.title, required this.solved});

  /// The name of the kind drawn; in German.
  final String title;

  /// How many companies have solved it so far.
  final int solved;
}

/// The steps the facilitator switches through (Bildschirme §3).
@MappableEnum()
enum SettlementStep { damage, outage, attackOfRound, ranking, outlook }

/// Anyone can read this: it holds only what has been shown so far.
@MappableClass()
class ProjectedSettlement with ProjectedSettlementMappable {
  const ProjectedSettlement({
    required this.step,
    required this.trustBefore,
    required this.trustAfter,
    required this.incidents,
    this.attackOfRound,
    this.ranking,
    this.outlook,
  });

  final SettlementStep step;
  final int trustBefore;
  final int trustAfter;

  /// In the order in which they appear in [SettlementStep.damage].
  final List<Incident> incidents;

  /// Only in [SettlementStep.attackOfRound].
  final AttackOfRound? attackOfRound;

  /// Only in [SettlementStep.ranking].
  final List<RankedCompany>? ranking;

  /// Only in [SettlementStep.outlook].
  final Briefing? outlook;
}

/// All verdicts on one attack; no company is named.
@MappableClass()
class Incident with IncidentMappable {
  const Incident({
    required this.name,
    required this.deceived,
    required this.companyCount,
    required this.desk,
    required this.trustAfter,
  });

  /// The short name of the attack; in German.
  final String name;

  /// How many companies fell for it; 0 if all have fended it off.
  final int deceived;

  /// How many companies judged it.
  final int companyCount;

  /// Tells whether they trusted or signed.
  final Desk desk;

  /// The network's trust after this incident, rounded.
  final int trustAfter;
}

@MappableClass()
class AttackOfRound with AttackOfRoundMappable {
  const AttackOfRound({required this.name, required this.resolution});

  final String name;

  /// Of one example.
  final CaseResolution resolution;
}

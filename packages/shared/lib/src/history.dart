import 'package:dart_mappable/dart_mappable.dart';

import 'duration_mapper.dart';
import 'side_task.dart';

part 'history.mapper.dart';

/// The results of all companies over all rounds, for the console only.
@MappableClass()
class HistoryView with HistoryViewMappable {
  const HistoryView({required this.companies});

  final List<CompanyHistory> companies;
}

@MappableClass()
class CompanyHistory with CompanyHistoryMappable {
  const CompanyHistory({
    required this.name,
    required this.tutorialPassed,
    required this.points,
    required this.rounds,
  });

  final String name;

  /// How many steps and stations are passed, of [tutorialLength].
  final int tutorialPassed;

  /// The score with the running round.
  final int points;

  /// The oldest first; the last one may be running. A repeated round appears
  /// twice.
  final List<CompanyRound> rounds;
}

/// Briefing cases don't count anywhere here.
@MappableClass(includeCustomMappers: [DurationMapper()])
class CompanyRound with CompanyRoundMappable {
  const CompanyRound({
    required this.round,
    required this.running,
    required this.counter,
    required this.gate,
    required this.hints,
    required this.complaints,
    required this.notice,
    required this.revokedAfter,
    required this.sideTask,
    required this.points,
  });

  final int round;
  final bool running;
  final DeskHistory counter;
  final DeskHistory gate;

  /// How many hint levels were bought.
  final int hints;

  /// How many complaints about certificates of the company came in.
  final int complaints;

  /// Whether the company got an urgent notice.
  final bool notice;

  /// From the [notice] to the revocation list; null if there is none (yet).
  final Duration? revokedAfter;

  /// Null if the company got no side task.
  final SideTaskState? sideTask;
  final int points;
}

@MappableClass()
class DeskHistory with DeskHistoryMappable {
  const DeskHistory({
    required this.right,
    required this.wrong,
    required this.expired,
    required this.reasonsRight,
    required this.reasons,
  });

  final int right;
  final int wrong;
  final int expired;

  /// Of the [reasons] given with a right refusal or rejection, how many were
  /// right.
  final int reasonsRight;
  final int reasons;
}

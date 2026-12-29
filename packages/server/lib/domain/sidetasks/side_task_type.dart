import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show SideTaskBoard, SideTaskKind;

import '../game/authorities.dart';
import '../game/company.dart';
import '../pki/pki.dart';

/// What a side task is built from.
class SideTaskContext {
  const SideTaskContext({
    required this.company,
    required this.authorities,
    required this.now,
    required this.random,
    required this.namesNeeded,
  });

  /// The one that gets the side task.
  final Company company;
  final Authorities authorities;
  final DateTime now;
  final Random random;

  /// How many of the eight pairs of the name blitz have to be right.
  final int namesNeeded;
}

/// A sort of side task (Katalog §8). The game knows nothing but this; a new
/// sort needs no change there.
abstract interface class SideTaskType {
  SideTaskKind get kind;

  /// The first round in which it can be drawn.
  int get minRound;

  /// In German.
  String get title;

  SideTaskInstance build(SideTaskContext context);
}

/// A side task as built for one company, with its solution.
class SideTaskInstance {
  const SideTaskInstance({
    required this.task,
    required this.board,
    required this.choices,
    required this.start,
    required this.solution,
    required this.notes,
    required this.explanation,
    this.needed,
  });

  /// What is to be done; in German.
  final String task;
  final InstanceBoard board;

  /// How many choices each row has.
  final int choices;

  /// The answer before anyone has worked on it, one entry for each row.
  final List<int?> start;

  /// The right choice for each row; null where any choice is right.
  final List<int?> solution;

  /// Why, for each row; in German. Null where there is nothing to say.
  final List<String?> notes;

  /// In German.
  final String explanation;

  /// How many rows with a solution have to be right; null for all.
  final int? needed;

  /// Whether the [answer], one choice for each row, solves the task.
  bool solvedBy(List<int?> answer) {
    var asked = 0, right = 0;
    for (final (row, choice) in solution.indexed) {
      if (choice == null) continue;
      asked++;
      if (answer[row] == choice) right++;
    }
    return right >= (needed ?? asked);
  }
}

/// What the company sees of an instance.
sealed class InstanceBoard {
  const InstanceBoard();
}

class PlainBoard extends InstanceBoard {
  const PlainBoard(this.board);

  final SideTaskBoard board;
}

/// Two rows, "issued by" and the trust anchor; the choices are the [cards].
class ChainCards extends InstanceBoard {
  const ChainCards({required this.certificate, required this.cards});

  final Certificate certificate;
  final List<Certificate> cards;
}

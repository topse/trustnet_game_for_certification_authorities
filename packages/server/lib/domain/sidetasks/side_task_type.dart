import 'dart:math';
import 'dart:typed_data';

import 'package:trustnet_shared/trustnet_shared.dart'
    show RejectionReason, SideTaskBoard, SideTaskKind, SignedContent;

import '../catalog/attacks.dart';
import '../game/authorities.dart';
import '../game/break_in_connections.dart';
import '../game/company.dart';
import '../game/gate.dart';
import '../game/gate_judgement.dart';
import '../pki/pki.dart';

/// What a side task is built from.
class SideTaskContext {
  const SideTaskContext({
    required this.company,
    required this.authorities,
    required this.now,
    required this.random,
    required this.round,
    required this.connections,
    required this.namesNeeded,
  });

  /// The one that gets the side task.
  final Company company;
  final Authorities authorities;
  final DateTime now;
  final Random random;

  /// The number of the running round.
  final int round;

  /// Builds what a break-in is defended against.
  final BreakInConnections connections;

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

  /// For a company that plays on its own or, in a duel, for the whole group.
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
    this.alsoRight = const {},
  });

  /// What is to be done; in German.
  final String task;
  final InstanceBoard board;

  /// How many choices each row has.
  final List<int> choices;

  /// The answer before anyone has worked on it, one entry for each row.
  final List<int?> start;

  /// The right choice for each row; null where any choice is right.
  final List<int?> solution;

  /// Why, for each row; in German. Null where there is nothing to say.
  final List<String?> notes;

  /// In German.
  final String explanation;

  /// By row, what is as right as the [solution].
  final Map<int, Set<int>> alsoRight;

  /// How many rows with a solution have to be right; null for all.
  final int? needed;

  /// Whether the [answer], one choice for each row, solves the task.
  bool solvedBy(List<int?> answer) {
    var asked = 0, right = 0;
    for (final (row, choice) in solution.indexed) {
      if (choice == null) continue;
      asked++;
      if (_rightIn(row, answer[row])) right++;
    }
    return right >= (needed ?? asked);
  }

  bool _rightIn(int row, int? choice) =>
      choice == solution[row] || (alsoRight[row]?.contains(choice) ?? false);

  /// The [solution] with the choices of the [answer] where they are as right.
  List<int?> solutionFor(List<int?> answer) => [
    for (final (row, choice) in solution.indexed)
      choice != null && _rightIn(row, answer[row]) ? answer[row] : choice,
  ];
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

/// One row; the choices are the [contents], of which the [issuer] has signed
/// one.
class SignedContents extends InstanceBoard {
  const SignedContents({
    required this.issuer,
    required this.signature,
    required this.signedChecksum,
    required this.contents,
  });

  final Certificate issuer;
  final Uint8List signature;

  /// The one in the [signature].
  final Uint8List signedChecksum;
  final List<({SignedContent content, Uint8List checksum})> contents;
}

/// The first part of a break-in. Two rows: the choices are the [attacks] and
/// the [positions].
class AttackChoices extends InstanceBoard {
  const AttackChoices({
    required this.target,
    required this.attacks,
    required this.positions,
  });

  final Company target;
  final List<GateAttack> attacks;
  final int positions;
}

/// The second part of a break-in. Two rows: the choices are the [connections]
/// and the [reasons].
class ForgedConnection extends InstanceBoard {
  const ForgedConnection({
    required this.attacker,
    required this.connections,
    required this.forged,
    required this.reasons,
  });

  /// Null if the coordinator attacks.
  final Company? attacker;
  final List<ConnectionCase> connections;

  /// The one that is an attack.
  final Assessment forged;
  final List<RejectionReason> reasons;

  GateAttack get attack => (forged.connection.source as AttackSource).attack;
}

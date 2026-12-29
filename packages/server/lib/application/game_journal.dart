import 'dart:typed_data';

/// One change of the running game with everything it depended on: replayed in
/// order, the steps lead to the same state (docs/adr/0001).
class GameStep {
  const GameStep({
    required this.at,
    required this.seed,
    required this.kind,
    required this.arguments,
    required this.inputs,
    required this.check,
  });

  /// In UTC. Never before that of the step before.
  final DateTime at;

  /// What the random numbers of the step follow from.
  final Uint8List seed;

  /// The name of a `GameChange`.
  final String kind;

  /// What was asked for, as JSON.
  final String arguments;

  /// What came from outside while the step ran, as JSON.
  final String inputs;

  /// Differs as soon as this step or one before does not lead to the same.
  final String check;
}

/// A game as it was found in the journal.
class StoredGame {
  const StoredGame(this.header, this.steps, {this.readable = true});

  /// What it began with, as JSON.
  final String header;
  final List<GameStep> steps;

  /// Whether each entry has the form it was written in.
  final bool readable;
}

/// Keeps the steps of the running game. Nobody waits until they are written;
/// what can't be is up to the implementation to report.
abstract interface class GameJournal {
  /// From now on the steps belong to another game, which began with this
  /// [header].
  ///
  /// With [replace] the games before are deleted. Without it they stay, and the
  /// new one is not written before its first [append]: until then the next
  /// start finds the game before again.
  void begin(String header, {required bool replace});

  void append(GameStep step);
}

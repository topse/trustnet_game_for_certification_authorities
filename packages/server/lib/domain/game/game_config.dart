/// The game's numbers (Spielregeln §12).
class GameConfig {
  const GameConfig({
    this.roundDuration = const Duration(minutes: 12),
    this.extension = const Duration(minutes: 2),
    this.roundCount = 4,
    this.slotsPerDesk = 2,
    this.refillDelay = const Duration(seconds: 5),
    this.requestDeadline = const Duration(minutes: 6),
    this.connectionDeadline = const Duration(minutes: 3),
    this.attackShare = 40,
    this.studentShare = 30,
    this.neighbourShare = 30,
    this.handCheckRounds = const {1},
  });

  final Duration roundDuration;

  /// What one extension adds to the running round.
  final Duration extension;

  final int roundCount;

  /// How many cases can be open at one desk.
  final int slotsPerDesk;

  /// How long a free place stays empty.
  final Duration refillDelay;

  final Duration requestDeadline;

  final Duration connectionDeadline;

  /// How often the gate shows an attack, a certificate of a pupils' company and
  /// one of a neighbour, relative to each other (Spielregeln §10, "normal").
  final int attackShare;
  final int studentShare;
  final int neighbourShare;

  /// The rounds in which signatures are checked step by step (Spielregeln
  /// §13.3).
  final Set<int> handCheckRounds;
}

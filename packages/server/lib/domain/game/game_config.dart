/// The game's numbers (Spielregeln §12).
class GameConfig {
  const GameConfig({
    this.roundDuration = const Duration(minutes: 12),
    this.extension = const Duration(minutes: 2),
    this.roundCount = 4,
    this.slotsPerDesk = 2,
    this.refillDelay = const Duration(seconds: 5),
    this.requestDeadline = const Duration(minutes: 6),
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
}

/// The game's numbers (Spielregeln §12).
class GameConfig {
  const GameConfig({
    this.roundDuration = const Duration(minutes: 12),
    this.extension = const Duration(minutes: 2),
    this.roundCount = 4,
  });

  final Duration roundDuration;

  /// What one extension adds to the running round.
  final Duration extension;

  final int roundCount;
}

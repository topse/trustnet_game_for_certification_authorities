/// When a round ends and when the companies are to swap desks. All times are
/// game time.
class RoundTime {
  RoundTime({required this.start, required Duration length})
    : _end = start + length;

  final Duration start;

  Duration _end;
  Duration get end => _end;

  bool _halftimeOver = false;

  /// Half of the round with all extensions so far; null once it is over.
  Duration? get halftime => _halftimeOver ? null : start + (_end - start) * 0.5;

  /// An extension after half time does not bring it back.
  void extend(Duration by) => _end += by;

  /// Says whether half time has come since the last call.
  bool passHalftime(Duration now) {
    final half = halftime;
    if (half == null || now < half) return false;
    return _halftimeOver = true;
  }
}

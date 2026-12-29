import 'play_clock.dart';

/// The time of one company: it passes like the game time, except while the
/// facilitator has stopped the company. Its deadlines and waiting times are
/// points on it, so that a hold needs no thought anywhere else.
class CompanyClock {
  CompanyClock(this._playClock);

  final PlayClock _playClock;

  /// When the company was stopped, in game time; the last one may last.
  final _holds = <({Duration from, Duration? until})>[];

  bool get held => _holds.isNotEmpty && _holds.last.until == null;

  void hold() {
    if (!held) _holds.add((from: _playClock.now, until: null));
  }

  void release() {
    if (!held) return;
    final (:from, until: _) = _holds.removeLast();
    _holds.add((from: from, until: _playClock.now));
  }

  Duration get now => at(_playClock.now);

  /// What it shows at that point of the game time.
  Duration at(Duration gameTime) {
    var time = gameTime;
    for (final (:from, :until) in _holds) {
      final end = until == null || gameTime < until ? gameTime : until;
      if (end > from) time -= end - from;
    }
    return time;
  }

  /// When it will show that [time], if the company is not stopped again. Asked
  /// for only while it is not held.
  Duration gameTimeOf(Duration time) =>
      time + (_playClock.now - at(_playClock.now));
}

import 'package:clock/clock.dart';

/// Game time: it passes like real time, except while paused. Deadlines and
/// waiting times are points on it, so that a pause holds all of them.
class PlayClock {
  PlayClock(this._clock) : _runningSince = _clock.now();

  final Clock _clock;

  /// The game time up to the last pause.
  Duration _before = Duration.zero;

  /// Null while paused.
  DateTime? _runningSince;

  bool get paused => _runningSince == null;

  Duration get now {
    final since = _runningSince;
    return since == null ? _before : _before + _clock.now().difference(since);
  }

  void pause() {
    _before = now;
    _runningSince = null;
  }

  void resume() => _runningSince ??= _clock.now();
}

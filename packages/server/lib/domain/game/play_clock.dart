import 'package:clock/clock.dart';

/// Game time: it passes like real time, except while paused. The round and the
/// clocks of the companies are measured in it, so that a pause holds all.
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

  /// Stops now or, if that is over already, at the moment [notAfter].
  void pause({Duration? notAfter}) {
    final reached = now;
    _before = notAfter != null && notAfter < reached ? notAfter : reached;
    _runningSince = null;
  }

  void resume() => _runningSince ??= _clock.now();
}

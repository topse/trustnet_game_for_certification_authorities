import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

/// The time left of a round or a deadline, ticking between the server's
/// answers; null when there is none.
class Countdown extends ValueNotifier<Duration?> {
  Countdown(this._clock) : super(null);

  final Clock _clock;

  Duration? _atAnswer;
  late DateTime _answeredAt;
  bool _paused = false;
  Timer? _tick;

  /// Takes over what the server said just now.
  void show(Duration? remaining, {bool paused = false}) {
    _atAnswer = remaining;
    _paused = paused;
    _answeredAt = _clock.now();
    _update();
  }

  /// [atAnswer], which grows as the round's time goes by, as it stands now:
  /// it stands still whenever the round's clock does. [remainingAtAnswer] is
  /// what was left of the round when the server said it.
  Duration countedOn(Duration atAnswer, Duration? remainingAtAnswer) {
    final left = value;
    if (remainingAtAnswer == null || left == null) return atAnswer;
    return atAnswer + remainingAtAnswer - left;
  }

  void _update() {
    _tick?.cancel();
    final atAnswer = _atAnswer;
    if (atAnswer == null || _paused) {
      value = atAnswer;
      return;
    }
    var left = atAnswer - _clock.now().difference(_answeredAt);
    if (left.isNegative) left = Duration.zero;
    value = left;
    if (left == Duration.zero) return;
    // Wakes up when the shown second changes.
    const second = Duration.microsecondsPerSecond;
    final rest = left.inMicroseconds % second;
    _tick = Timer(Duration(microseconds: rest == 0 ? second : rest), _update);
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }
}

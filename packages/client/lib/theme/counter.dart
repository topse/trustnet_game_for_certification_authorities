import 'package:material_ui/material_ui.dart';

import 'text_styles.dart';

/// Remaining time as `MM:SS`, in the colour of its surroundings.
class Counter extends StatelessWidget {
  const Counter(this.remaining, {super.key, this.large = false});

  final Duration remaining;

  /// For the remaining time at the projection.
  final bool large;

  /// Started seconds count as whole ones, so "00:00" means that the time is up.
  static int _seconds(Duration remaining) => remaining.isNegative
      ? 0
      : (remaining.inMilliseconds / Duration.millisecondsPerSecond).ceil();

  /// Never below `00:00`; minutes beyond 99 keep all their digits.
  static String format(Duration remaining) {
    final seconds = _seconds(remaining);
    String two(int part) => part.toString().padLeft(2, '0');
    return '${two(seconds ~/ 60)}:${two(seconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final seconds = _seconds(remaining);
    return Text(
      format(remaining),
      style: large ? text.largeNumber : text.number,
      semanticsLabel: '${seconds ~/ 60} Minuten ${seconds % 60} Sekunden',
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'edges.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A bar of 20 boxes with its number, for Netzvertrauen and progress.
class SegmentBar extends StatelessWidget {
  const SegmentBar({
    super.key,
    required this.label,
    required this.value,
    this.max = 100,
    this.large = false,
    this.compact = false,
    this.progress = false,
  }) : assert(max > 0);

  static const boxes = 20;

  final String label;

  /// Limited to 0 … [max].
  final int value;
  final int max;

  /// For the network's trust at the projection.
  final bool large;

  /// Sets the number as small as the label and both lines close, where many bars
  /// stand one below the other.
  final bool compact;

  /// Counts what has been done: a low value is no alarm, unlike low trust.
  final bool progress;

  static const _close = TextStyle(height: 1.1);

  int get _value => value.clamp(0, max);

  /// Rounded up, so that only an empty bar stands for nothing left.
  int get filled => (_value * boxes / max).ceil();

  /// Green; unless it is [progress], from 40 % downwards amber, from 20 %
  /// downwards red.
  Color get fill {
    if (progress) return Palette.green;
    if (_value * 100 <= max * 20) return Palette.red;
    if (_value * 100 <= max * 40) return Palette.amber;
    return Palette.green;
  }

  String get number => max == 100 ? '$_value' : '$_value/$max';

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$label: $_value von $max',
    excludeSemantics: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: compact ? _close : null),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Row(
                spacing: 2,
                children: [
                  for (var box = 0; box < boxes; box++)
                    Expanded(
                      child: Container(
                        height: large ? 56 : 20,
                        decoration: BoxDecoration(
                          color: box < filled ? fill : Palette.paper,
                          border: AppEdge.flat,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              number,
              style: large
                  ? AppText.of(context).largeNumber
                  : compact
                  ? AppText.of(context).data.merge(_close)
                  : AppText.of(context).number,
            ),
          ],
        ),
      ],
    ),
  );
}

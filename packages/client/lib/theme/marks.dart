import 'package:material_ui/material_ui.dart';

import 'edges.dart';
import 'palette.dart';
import 'text_styles.dart';

/// An arrow as drawn between the boxes of a chain: to the right, or downwards
/// if [vertical]. A [broken] one is red and crossed out; the words next to it
/// say the same.
class ChainArrow extends StatelessWidget {
  const ChainArrow({super.key, this.vertical = false, this.broken = false});

  final bool vertical;
  final bool broken;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: vertical ? 24 : double.infinity,
    height: vertical ? 32 : 24,
    child: CustomPaint(painter: _ArrowPainter(vertical, broken)),
  );
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.vertical, this.broken);

  final bool vertical;
  final bool broken;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = broken ? Palette.red : Palette.ink
      ..strokeWidth = 2 * AppEdge.width
      ..style = PaintingStyle.stroke;
    final length = vertical ? size.height : size.width;
    final middle = (vertical ? size.width : size.height) / 2;
    Offset at(double along, double across) =>
        vertical ? Offset(across, along) : Offset(along, across);
    const head = 8.0;
    canvas
      ..drawLine(at(0, middle), at(length, middle), paint)
      ..drawLine(at(length - head, middle - head), at(length, middle), paint)
      ..drawLine(at(length - head, middle + head), at(length, middle), paint);
    if (!broken) return;
    final centre = length / 2;
    canvas
      ..drawLine(
        at(centre - head, middle - head),
        at(centre + head, middle + head),
        paint,
      )
      ..drawLine(
        at(centre - head, middle + head),
        at(centre + head, middle - head),
        paint,
      );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) =>
      old.vertical != vertical || old.broken != broken;
}

/// Frames in amber what decides a case, with a sign and the word for it.
class Highlight extends StatelessWidget {
  const Highlight({
    super.key,
    required this.label,
    this.compact = false,
    required this.child,
  });

  final String label;

  /// Sets the label in the narrower body font, for a frame in which a long word
  /// would break otherwise.
  final bool compact;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: Palette.amber, width: 3 * AppEdge.width),
    ),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Row(
            spacing: 4,
            children: [
              const Icon(Icons.priority_high),
              Flexible(
                child: Text(
                  label,
                  style: compact
                      ? const TextStyle(fontWeight: FontWeight.w700)
                      : AppText.of(context).button,
                ),
              ),
            ],
          ),
          child,
        ],
      ),
    ),
  );
}

/// Frames in red what went wrong; a word or stamp inside says the same.
class WrongFrame extends StatelessWidget {
  const WrongFrame({super.key, required this.wrong, required this.child});

  final bool wrong;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      // The same size either way.
      border: Border.all(
        color: wrong ? Palette.red : Palette.surface,
        width: 2 * AppEdge.width,
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(2 * AppEdge.width),
      child: child,
    ),
  );
}

/// A screen that is all alarm, such as the outage of the network.
class AlarmScreen extends StatelessWidget {
  const AlarmScreen({super.key, required this.word, required this.text});

  final String word;
  final String text;

  @override
  Widget build(BuildContext context) {
    final styles = AppText.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: ColoredBox(
        color: Palette.red,
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Palette.edgeLight),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 24,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    word.toUpperCase(),
                    semanticsLabel: word,
                    style: styles.largeNumber.copyWith(
                      fontSize: styles.largeNumber.fontSize! * 2,
                      color: Palette.edgeLight,
                    ),
                  ),
                ),
                Text(text, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

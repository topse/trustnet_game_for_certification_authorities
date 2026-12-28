import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// The two pixel wide edges (Bildschirme.md §5.4).
abstract final class AppEdge {
  static const width = 2.0;

  static const _light = BorderSide(color: Palette.edgeLight, width: width);
  static const _dark = BorderSide(color: Palette.edgeDark, width: width);

  /// Windows and buttons: light top and left, dark bottom and right.
  static const raised = Border(
    top: _light,
    left: _light,
    right: _dark,
    bottom: _dark,
  );

  /// Pressed buttons and input fields: the edges swapped.
  static const sunken = Border(
    top: _dark,
    left: _dark,
    right: _light,
    bottom: _light,
  );

  /// Without depth: disabled buttons and empty boxes.
  static const flat = Border.fromBorderSide(_dark);
}

/// An area with an edge.
class Bevel extends StatelessWidget {
  const Bevel({
    super.key,
    this.edge = AppEdge.raised,
    this.color = Palette.surface,
    this.padding = EdgeInsets.zero,
    required this.child,
  });

  final Border edge;
  final Color color;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, border: edge),
    child: Padding(
      padding: const EdgeInsets.all(AppEdge.width).add(padding),
      child: child,
    ),
  );
}

/// Marks the element that has the keyboard focus. The two rings make sure that
/// one of them stands out on every background. They are drawn around [child]
/// and take no room, so that its edges line up with everything else; keep
/// [reach] free around it.
class FocusRing extends StatelessWidget {
  const FocusRing({super.key, required this.visible, required this.child});

  /// How far the rings stand out.
  static const reach = 2 * AppEdge.width;

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: visible ? const _RingPainter() : null,
    child: child,
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const width = AppEdge.width;
    // A stroke lies half inside and half outside of its rectangle.
    void ring(double inner, Color color) => canvas.drawRect(
      (Offset.zero & size).inflate(inner + width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
    ring(0, Palette.ink);
    ring(width, Palette.amber);
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => false;
}

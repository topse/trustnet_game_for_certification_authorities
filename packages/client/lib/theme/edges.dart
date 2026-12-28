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
/// one of them stands out on every background. Takes the same room whether
/// [visible] or not.
class FocusRing extends StatelessWidget {
  const FocusRing({super.key, required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: visible
          ? Border.all(color: Palette.amber, width: AppEdge.width)
          : null,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppEdge.width),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: visible
              ? Border.all(color: Palette.ink, width: AppEdge.width)
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppEdge.width),
          child: child,
        ),
      ),
    ),
  );
}

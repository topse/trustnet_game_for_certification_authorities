import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'pinned_header.dart';

/// Of a narrow view.
const pageWidth = 720.0;
const _margin = 24.0;
const _gap = 16.0;
const _overlayRoom = 72.0;

/// A view with one narrow element in its middle; scrolls when it doesn't fit.
class CenteredPage extends StatelessWidget {
  const CenteredPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(_margin),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: pageWidth),
          child: child,
        ),
      ),
    ),
  );
}

/// A narrow view that starts at the top, so that nothing moves when its content
/// changes. [header] stays visible while [child] scrolls.
class TopAlignedPage extends StatelessWidget {
  const TopAlignedPage({
    super.key,
    required this.header,
    required this.child,
    this.scrollKey,
    this.overlay,
    this.maxWidth = pageWidth,
  });

  /// Wider for what is read as a table.
  final double maxWidth;

  /// Lies over the bottom of the page without taking clicks and without moving
  /// anything; the page ends with room for it.
  final Widget? overlay;

  /// Tells views apart that are each scrolled on their own.
  final Key? scrollKey;

  final Widget header;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        CustomScrollView(
          key: scrollKey,
          slivers: [
            PinnedHeaderIfItFits(
              // Hides what scrolls underneath.
              child: ColoredBox(
                color: Palette.desk,
                child: _NarrowColumn(
                  maxWidth: maxWidth,
                  padding: const EdgeInsets.fromLTRB(
                    _margin,
                    _margin,
                    _margin,
                    // The rest of the gap is below, so that the header doesn't
                    // cover the focus ring of what follows.
                    _gap - FocusRing.reach,
                  ),
                  child: header,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _NarrowColumn(
                maxWidth: maxWidth,
                padding: EdgeInsets.fromLTRB(
                  _margin,
                  FocusRing.reach,
                  _margin,
                  overlay == null ? _margin : _overlayRoom,
                ),
                child: child,
              ),
            ),
          ],
        ),
        if (overlay case final overlay?)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: _NarrowColumn(
                maxWidth: maxWidth,
                padding: const EdgeInsets.fromLTRB(_margin, 0, _margin, 8),
                child: overlay,
              ),
            ),
          ),
      ],
    ),
  );
}

class _NarrowColumn extends StatelessWidget {
  const _NarrowColumn({
    required this.maxWidth,
    required this.padding,
    required this.child,
  });

  final double maxWidth;

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

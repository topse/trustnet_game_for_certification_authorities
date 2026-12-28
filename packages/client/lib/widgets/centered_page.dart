import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'pinned_header.dart';

const _maxWidth = 720.0;
const _margin = 24.0;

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
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: child,
        ),
      ),
    ),
  );
}

/// A narrow view that starts at the top, so that nothing moves when its content
/// changes. [header] stays visible while [child] scrolls.
class TopAlignedPage extends StatelessWidget {
  const TopAlignedPage({super.key, required this.header, required this.child});

  final Widget header;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        PinnedHeaderIfItFits(
          // Hides what scrolls underneath.
          child: ColoredBox(
            color: Palette.desk,
            child: _NarrowColumn(
              padding: const EdgeInsets.fromLTRB(_margin, _margin, _margin, 16),
              child: header,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _NarrowColumn(
            padding: const EdgeInsets.fromLTRB(_margin, 0, _margin, _margin),
            child: child,
          ),
        ),
      ],
    ),
  );
}

class _NarrowColumn extends StatelessWidget {
  const _NarrowColumn({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

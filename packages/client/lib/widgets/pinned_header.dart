import 'dart:math';
import 'dart:ui';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A sliver that stays at the top while the slivers after it scroll, as long as
/// it leaves them room. A taller one scrolls like any other, as pinning it would
/// put its end and everything after it out of reach.
class PinnedHeaderIfItFits extends SingleChildRenderObjectWidget {
  const PinnedHeaderIfItFits({super.key, required Widget super.child});

  @override
  RenderSliver createRenderObject(BuildContext context) =>
      _RenderPinnedHeaderIfItFits();
}

class _RenderPinnedHeaderIfItFits extends RenderSliverSingleBoxAdapter {
  /// What has to remain visible of the following slivers.
  static const _roomBelow = 120.0;

  bool _pinned = false;

  @override
  void performLayout() {
    final constraints = this.constraints;
    final child = this.child!;
    child.layout(constraints.asBoxConstraints(), parentUsesSize: true);
    final extent = child.size.height;
    _pinned = extent + _roomBelow <= constraints.viewportMainAxisExtent;
    final painted = _pinned
        ? min(extent, constraints.remainingPaintExtent - constraints.overlap)
        : calculatePaintOffset(constraints, from: 0, to: extent);
    geometry = SliverGeometry(
      scrollExtent: extent,
      paintOrigin: _pinned ? constraints.overlap : 0,
      paintExtent: painted,
      layoutExtent: _pinned
          ? clampDouble(extent - constraints.scrollOffset, 0, painted)
          : painted,
      maxPaintExtent: extent,
      // Keeps what gets the focus from being scrolled underneath.
      maxScrollObstructionExtent: _pinned ? extent : 0,
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: extent),
      hasVisualOverflow: true,
    );
    // Where the child is painted; a pinned one stays where it is.
    final data = child.parentData! as SliverPhysicalParentData;
    data.paintOffset = Offset(0, childMainAxisPosition(child));
  }

  @override
  double childMainAxisPosition(RenderBox child) =>
      _pinned ? 0 : -constraints.scrollOffset;
}

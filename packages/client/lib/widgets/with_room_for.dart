import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// [child] with [optional] below it, if both fit into [height]; otherwise
/// [optional] is left out: neither painted nor read aloud.
class WithRoomFor extends MultiChildRenderObjectWidget {
  WithRoomFor({
    super.key,
    required this.height,
    required Widget child,
    required Widget optional,
  }) : super(children: [child, optional]);

  final double height;

  @override
  RenderWithRoomFor createRenderObject(BuildContext context) =>
      RenderWithRoomFor(height);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderWithRoomFor renderObject,
  ) => renderObject.height = height;
}

class _Place extends ContainerBoxParentData<RenderBox> {}

class RenderWithRoomFor extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _Place> {
  RenderWithRoomFor(this._height);

  static const _gap = 12.0;

  double _height;

  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  /// Whether the optional child has no room.
  bool get leftOut => _leftOut;
  bool _leftOut = false;

  Iterable<RenderBox> get _shown => [firstChild!, if (!_leftOut) lastChild!];

  static Offset _offset(RenderBox child) =>
      (child.parentData! as _Place).offset;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Place) child.parentData = _Place();
  }

  @override
  void performLayout() {
    final width = BoxConstraints.tightFor(width: constraints.maxWidth);
    final main = firstChild!..layout(width, parentUsesSize: true);
    final extra = lastChild!..layout(width, parentUsesSize: true);
    final total = main.size.height + _gap + extra.size.height;
    final leftOut = total > _height;
    if (leftOut != _leftOut) markNeedsSemanticsUpdate();
    _leftOut = leftOut;
    (extra.parentData! as _Place).offset = Offset(0, main.size.height + _gap);
    size = constraints.constrain(
      Size(constraints.maxWidth, leftOut ? main.size.height : total),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in _shown) {
      context.paintChild(child, offset + _offset(child));
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _shown.any(
        (child) => result.addWithPaintOffset(
          offset: _offset(child),
          position: position,
          hitTest: (result, position) =>
              child.hitTest(result, position: position),
        ),
      );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final offset = _offset(child);
    transform.translateByDouble(offset.dx, offset.dy, 0, 1);
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      _shown.forEach(visitor);
}

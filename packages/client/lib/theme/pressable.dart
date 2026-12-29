import 'package:material_ui/material_ui.dart';

import 'edges.dart';

/// What can be clicked or activated with the keyboard. It draws the focus ring;
/// everything else is up to [builder].
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.focusNode,
    this.autofocus = false,
    this.selected,
  });

  /// Null disables it.
  final VoidCallback? onPressed;

  final FocusNode? focusNode;
  final bool autofocus;

  /// For what is one of several choices, as a tab is.
  final bool? selected;

  final Widget Function(
    BuildContext context, {
    required bool hovered,
    required bool pressed,
  })
  builder;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;
  bool _hasFocus = false;

  bool get _enabled => widget.onPressed != null;

  void _press(bool pressed) => setState(() => _pressed = pressed);

  void _activate(Intent _) => widget.onPressed?.call();

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      enabled: _enabled,
      selected: widget.selected,
      onTap: widget.onPressed,
      child: FocusableActionDetector(
        // What is disabled for a moment must not lose the focus.
        enabled: _enabled || _hasFocus,
        onFocusChange: (value) => setState(() => _hasFocus = value),
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        // Enter and space arrive as different intents in the browser.
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: _activate),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: _activate,
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.onPressed,
          onTapDown: _enabled ? (_) => _press(true) : null,
          onTapUp: _enabled ? (_) => _press(false) : null,
          onTapCancel: _enabled ? () => _press(false) : null,
          child: FocusRing(
            visible: _focused,
            child: widget.builder(
              context,
              hovered: _enabled && _hovered,
              pressed: _pressed,
            ),
          ),
        ),
      ),
    ),
  );
}

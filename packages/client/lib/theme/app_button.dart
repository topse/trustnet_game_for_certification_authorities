import 'package:material_ui/material_ui.dart';

import 'caps_text.dart';
import 'edges.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A raised button. Disabled it lies flat and carries a sign.
class AppButton extends StatefulWidget {
  /// The one main action of a view.
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.focusNode,
    this.autofocus = false,
  }) : primary = true;

  /// Every other action.
  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.focusNode,
    this.autofocus = false,
  }) : primary = false;

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;

  final IconData? icon;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool primary;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;
  bool _hasFocus = false;

  bool get _enabled => widget.onPressed != null;

  void _press(bool pressed) => setState(() => _pressed = pressed);

  void _activate(Intent _) => widget.onPressed?.call();

  @override
  Widget build(BuildContext context) {
    final hovered = _enabled && _hovered;
    final (background, foreground) = switch ((_enabled, widget.primary)) {
      (false, _) => (Palette.surface, Palette.ink),
      (true, true) => (
        hovered ? Palette.desk : Palette.blue,
        Palette.edgeLight,
      ),
      (true, false) => (hovered ? Palette.paper : Palette.surface, Palette.ink),
    };
    final icon = _enabled ? widget.icon : Icons.block;

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: _enabled,
        onTap: widget.onPressed,
        child: FocusableActionDetector(
          // A button that is disabled for a moment must not lose the focus.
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
              child: Bevel(
                edge: !_enabled
                    ? AppEdge.flat
                    : _pressed
                    ? AppEdge.sunken
                    : AppEdge.raised,
                color: background,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: foreground),
                  child: DefaultTextStyle.merge(
                    style: AppText.of(context).button
                        .copyWith(color: foreground),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        if (icon != null) Icon(icon),
                        Flexible(child: CapsText(widget.label)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

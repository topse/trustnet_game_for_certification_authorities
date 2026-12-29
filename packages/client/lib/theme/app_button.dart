import 'package:material_ui/material_ui.dart';

import 'caps_text.dart';
import 'edges.dart';
import 'palette.dart';
import 'pressable.dart';
import 'text_styles.dart';

/// A raised button. Disabled it lies flat and carries a sign.
class AppButton extends StatelessWidget {
  /// The one main action of a view.
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    this.semanticLabel,
  }) : primary = true;

  /// Every other action.
  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    this.selected,
    this.semanticLabel,
  }) : primary = false;

  final String label;

  /// Read aloud instead of [label], where that alone says too little.
  final String? semanticLabel;

  /// Null disables the button.
  final VoidCallback? onPressed;

  final IconData? icon;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool primary;

  /// For what is one of several choices, as a tab is.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Pressable(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      selected: selected,
      builder: (context, {required hovered, required pressed}) {
        final (background, foreground) = switch ((enabled, primary)) {
          (false, _) => (Palette.surface, Palette.ink),
          (true, true) => (
            hovered ? Palette.desk : Palette.blue,
            Palette.edgeLight,
          ),
          (true, false) => (
            hovered ? Palette.paper : Palette.surface,
            Palette.ink,
          ),
        };
        final shownIcon = enabled ? icon : Icons.block;
        return Bevel(
          edge: !enabled
              ? AppEdge.flat
              : pressed
              ? AppEdge.sunken
              : AppEdge.raised,
          color: background,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: IconTheme.merge(
            data: IconThemeData(color: foreground),
            child: DefaultTextStyle.merge(
              style: AppText.of(context).button.copyWith(color: foreground),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  if (shownIcon != null) Icon(shownIcon),
                  Flexible(
                    child: CapsText(label, semanticsLabel: semanticLabel),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'caps_text.dart';
import 'edges.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A window with a title bar. It is as tall as its content.
class AppWindow extends StatelessWidget {
  const AppWindow({
    super.key,
    required this.title,
    required this.child,
    this.titleColor = Palette.blue,
    this.fill = false,
  });

  /// Takes all the height there is and gives the rest below the title to
  /// [child].
  final bool fill;

  final String title;

  /// Behind light text: [Palette.blue] or [Palette.green].
  final Color titleColor;
  final Widget child;

  Widget get _content =>
      Padding(padding: const EdgeInsets.all(16), child: child);

  @override
  Widget build(BuildContext context) => Bevel(
    child: Column(
      mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: titleColor,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Semantics(
              header: true,
              child: DefaultSelectionStyle.merge(
                selectionColor: Palette.ink,
                child: CapsText(
                  title,
                  style: AppText.of(context).titleBar
                      .copyWith(color: Palette.edgeLight),
                ),
              ),
            ),
          ),
        ),
        if (fill) Expanded(child: _content) else _content,
      ],
    ),
  );
}

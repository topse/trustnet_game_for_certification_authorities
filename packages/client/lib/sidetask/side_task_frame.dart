import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'side_task_texts.dart';

/// What marks a side task (Bildschirme.md §5.5): an amber frame with its title
/// bar.
class SideTaskFrame extends StatelessWidget {
  const SideTaskFrame({super.key, required this.child, this.color});

  final Widget child;

  /// Of a sheet around [child]; without it the child brings its own.
  final Color? color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: Palette.amber, width: 3 * AppEdge.width),
    ),
    child: Padding(
      padding: const EdgeInsets.all(3 * AppEdge.width),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: Palette.amber,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              child: CapsText(
                SideTaskTexts.sideTask,
                style: AppText.of(context).titleBar
                    .copyWith(color: Palette.ink),
              ),
            ),
          ),
          if (color case final color?)
            ColoredBox(
              color: color,
              child: Padding(padding: const EdgeInsets.all(12), child: child),
            )
          else
            child,
        ],
      ),
    ),
  );
}

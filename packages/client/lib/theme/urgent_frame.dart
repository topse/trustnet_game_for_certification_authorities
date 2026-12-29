import 'package:material_ui/material_ui.dart';

import 'edges.dart';
import 'palette.dart';
import 'text_styles.dart';

/// Frames in amber what runs out of time. The word for it is [UrgentMark].
/// Nothing moves, so it is the same with reduced motion.
class UrgentFrame extends StatelessWidget {
  const UrgentFrame({super.key, required this.urgent, required this.child});

  final bool urgent;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      // Keeps the size when the frame appears.
      border: Border.all(
        color: urgent ? Palette.amber : Palette.surface,
        width: 2 * AppEdge.width,
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(2 * AppEdge.width),
      child: child,
    ),
  );
}

/// Says that time is running out, in the place of [otherwise]. It takes the room
/// of the larger one, so that nothing moves when they change.
class UrgentMark extends StatelessWidget {
  const UrgentMark({
    super.key,
    required this.urgent,
    required this.label,
    this.otherwise = const SizedBox.shrink(),
  });

  final bool urgent;
  final String label;
  final Widget otherwise;

  @override
  Widget build(BuildContext context) => IndexedStack(
    index: urgent ? 1 : 0,
    alignment: AlignmentDirectional.centerStart,
    children: [
      otherwise,
      ColoredBox(
        color: Palette.red,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(
            label,
            style: AppText.of(context).button
                .copyWith(color: Palette.edgeLight),
          ),
        ),
      ),
    ],
  );
}

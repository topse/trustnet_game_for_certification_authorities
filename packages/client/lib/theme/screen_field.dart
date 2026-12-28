import 'package:material_ui/material_ui.dart';

import 'edges.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A dark field with glowing values. Text in [child] without a colour of its
/// own glows, in the data font.
class ScreenField extends StatelessWidget {
  const ScreenField({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Bevel(
    edge: AppEdge.sunken,
    color: Palette.screen,
    padding: const EdgeInsets.all(12),
    child: DefaultSelectionStyle.merge(
      selectionColor: Palette.blue,
      child: IconTheme.merge(
        data: const IconThemeData(color: Palette.glow),
        child: DefaultTextStyle.merge(
          style: AppText.of(context).data.copyWith(color: Palette.glow),
          child: child,
        ),
      ),
    ),
  );
}

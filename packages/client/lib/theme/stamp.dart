import 'package:material_ui/material_ui.dart';

import 'caps_text.dart';
import 'edges.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A slanted frame with a word in upper case, as stamped on a case.
class Stamp extends StatelessWidget {
  const Stamp(this.word, {super.key});

  final String word;

  @override
  Widget build(BuildContext context) => Padding(
    // Room for the slant.
    padding: const EdgeInsets.all(8),
    child: Transform.rotate(
      angle: -0.07,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: Palette.ink, width: 2 * AppEdge.width),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: CapsText(word, style: AppText.of(context).number),
        ),
      ),
    ),
  );
}

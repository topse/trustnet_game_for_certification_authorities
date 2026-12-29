import 'package:material_ui/material_ui.dart';

import 'edges.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A narrow strip of paper with a short message ("Fernschreiben"), announced
/// when it appears.
class Telex extends StatelessWidget {
  const Telex(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: Bevel(
      color: Palette.paper,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        text,
        style: AppText.of(context).data.copyWith(color: Palette.ink),
      ),
    ),
  );
}

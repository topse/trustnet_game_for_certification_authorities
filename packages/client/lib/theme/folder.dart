import 'package:material_ui/material_ui.dart';

import 'caps_text.dart';
import 'edges.dart';
import 'palette.dart';
import 'paper_sheet.dart';
import 'text_styles.dart';

/// A file ("Akte"): a sheet of paper with a tab at the top left, which says
/// what it is about.
class Folder extends StatelessWidget {
  const Folder({super.key, required this.tab, required this.child});

  final String tab;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: Bevel(
          color: Palette.paper,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Semantics(
            header: true,
            child: CapsText(tab, style: AppText.of(context).button),
          ),
        ),
      ),
      PaperSheet(child: child),
    ],
  );
}

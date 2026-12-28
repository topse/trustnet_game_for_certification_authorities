import 'package:material_ui/material_ui.dart';

import 'edges.dart';
import 'palette.dart';

/// A sheet of paper for applications, files, directives and certificates.
class PaperSheet extends StatelessWidget {
  const PaperSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Bevel(
    color: Palette.paper,
    padding: const EdgeInsets.all(16),
    child: child,
  );
}

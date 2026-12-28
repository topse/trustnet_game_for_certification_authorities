import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../widgets/centered_page.dart';

/// Stands in for a view that doesn't exist yet.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => CenteredPage(
    child: AppWindow(
      title: title,
      child: const Text('Diese Ansicht entsteht noch.'),
    ),
  );
}

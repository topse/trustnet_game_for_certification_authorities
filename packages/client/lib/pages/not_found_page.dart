import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../widgets/centered_page.dart';

/// Shown for an address without a view.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) => CenteredPage(
    child: AppWindow(
      title: 'Seite nicht gefunden',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          const Text('Unter dieser Adresse gibt es nichts.'),
          AppButton(label: 'Zur Startseite', onPressed: () => context.go('/')),
        ],
      ),
    ),
  );
}

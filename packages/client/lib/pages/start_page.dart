import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../widgets/centered_page.dart';

/// Start page of the company view.
class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const CenteredPage(child: TitleLettering());
}

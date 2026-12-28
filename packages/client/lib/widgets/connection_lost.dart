import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Stands above a view's last data while the server doesn't answer.
class ConnectionLost extends StatelessWidget {
  const ConnectionLost({super.key});

  @override
  Widget build(BuildContext context) => const InlineMessage.error(
    'Keine Verbindung zum Server. Sobald er wieder erreichbar ist, geht es '
    'von selbst weiter.',
  );
}

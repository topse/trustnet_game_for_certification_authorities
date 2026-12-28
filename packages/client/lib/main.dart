import 'package:clock/clock.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'app.dart';
import 'platform/browser.dart';
import 'services.dart';
import 'theme/font_licences.dart';

void main() {
  // Addresses without "#", as the server delivers them.
  usePathUrlStrategy();
  setUpServices(
    httpClient: http.Client(),
    origin: Uri.parse(Uri.base.origin),
    openChannel: WebSocketChannel.connect,
    clock: const Clock(),
    preferences: SharedPreferencesAsync(),
    browser: browserActions,
  );
  registerFontLicences();
  runApp(const TrustNetApp());
}

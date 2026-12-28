import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:web/web.dart' as web;

import '../services.dart';

/// The only file that talks to the browser itself; tests can't load it.
final browserActions = BrowserActions(
  openProjection: () => web.window.open(
    '/projektion',
    'trustnet-projektion',
    'popup,width=1280,height=720',
  ),
  downloadXca: () {
    web.HTMLAnchorElement()
      ..href = ApiPaths.xcaDownload
      // Saves the file under the name the server gives it.
      ..download = ''
      ..click();
  },
);

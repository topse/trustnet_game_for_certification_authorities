import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';
import '../support/files.dart';

const open = 'VERZEICHNIS';
const pasteLabel = 'Oder füge den PEM-Text des Antrags ein (Strg+V)';

void main() {
  setUpAll(loadFonts);
  late FakeFilePicker picker;
  setUp(() => picker = FakeFilePicker());

  Future<void> founded(
    TestApp app, {
    GameState state = GameState.tutorial,
  }) async {
    setWindow(app.tester, const Size(1000, 2400));
    app.server.game = status(state);
    // Step 0.8 is then the first one open in the tutorial.
    app.server.tutorialDone['NordCert'] = TutorialStep.values.sublist(0, 7);
    await app.open('/');
    await app.enter('Firmenname', 'NordCert');
    await app.submit();
    await app.tap('WEITER');
  }

  testApp('is reachable from the tutorial on', (app) async {
    await founded(app, state: GameState.lobby);
    expect(find.text(open), findsNothing);

    for (final state in GameState.values.skip(1)) {
      await app.serverChanges(() => app.server.game = status(state));

      expect(find.text(open), findsOneWidget, reason: '$state');
    }
  });

  testApp('lists the root and the companies as the server sorts them', (
    app,
  ) async {
    app.server
      ..addToDirectory('Ärger & Öl')
      ..addToDirectory('NordCert', own: true);
    await founded(app);

    await app.tap(open);

    expect(find.text('TrustNet Root'), findsOneWidget);
    expect(find.text('FP:TrustNet Root'), findsOneWidget);
    expect(find.text('aergeroel.trustnet.game'), findsOneWidget);
    expect(find.text('FP:NordCert CA'), findsOneWidget);
    expect(find.text('Deine Firma'), findsOneWidget);
    expect(
      app.tester.getTopLeft(find.text('Ärger & Öl')).dy,
      lessThan(app.tester.getTopLeft(find.text('nordcert.trustnet.game')).dy),
    );
  });

  testApp('downloads and shows certificates', (app) async {
    app.server.addToDirectory('SüdCert');
    await founded(app);
    await app.tap(open);

    await app.tester.tap(find.text('HERUNTERLADEN').first);
    await app.tester.tap(find.text('HERUNTERLADEN').last);
    await app.tester.pumpAndSettle();

    expect(picker.saved.keys, ['TrustNet-Root.crt', 'suedcert-ca.crt']);

    await app.tester.tap(find.text('EINSEHEN').last);
    await app.tester.pumpAndSettle();
    expect(find.text('CN=SüdCert CA, O=SüdCert CA'), findsOneWidget);

    await app.tapInDialog('Schließen'.toUpperCase());
    expect(find.byType(AppDialog), findsNothing);
    expect(find.text('TrustNet Root'), findsOneWidget);
  });

  testApp('follows changes while open', (app) async {
    await founded(app);
    await app.tap(open);
    expect(find.text('Noch keine Firma im Verzeichnis.'), findsOneWidget);

    await app.serverChanges(() => app.server.addToDirectory('HanseSign'));

    expect(find.text('HanseSign'), findsOneWidget);
  });

  testApp('closing returns without losing input', (app) async {
    await founded(app);
    await app.enter(pasteLabel, 'angefangen');
    await app.tap(open);

    await app.tap('Schließen'.toUpperCase());

    expect(app.entered(pasteLabel), 'angefangen');
  });

  testApp('opens and closes with the keyboard', (app) async {
    await founded(app);
    await app.tap(open);

    await app.tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await app.tester.pumpAndSettle();

    expect(find.text('TrustNet Root'), findsNothing);
    expect(find.text('BETRIEBSAUFNAHME'), findsOneWidget);
  });

  testApp('shows that it is loading', (app) async {
    await founded(app);
    app.server.delay = const Duration(seconds: 1);

    await app.tester.tap(find.text(open));
    await app.tester.pump();
    await app.tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Wird geladen …'), findsOneWidget);
    await app.tester.pump(const Duration(seconds: 2));
    await app.tester.pumpAndSettle();
    expect(find.text('TrustNet Root'), findsOneWidget);
  });

  testApp('a lost connection keeps the list and says so', (app) async {
    await founded(app);
    await app.tap(open);

    app.server
      ..online = false
      ..channelsWork = false
      ..dropChannels();
    await app.tester.pumpAndSettle();

    expect(find.textContaining('Keine Verbindung zum Server'), findsOneWidget);
    expect(find.text('TrustNet Root'), findsOneWidget);
  });

  testApp('closes when the server no longer knows the browser', (app) async {
    await founded(app);
    await app.tap(open);

    await app.serverChanges(app.server.restart);

    expect(find.text('TrustNet Root'), findsNothing);
    expect(find.text('NEUE FIRMA GRÜNDEN'), findsOneWidget);
  });

  testApp('says from round 4 on when a list was published', (app) async {
    app.server
      ..addToDirectory('SüdCert', list: revocationList(['7C:10']))
      ..addToDirectory('WestCert');
    await founded(app);
    await app.tap(open);
    expect(find.textContaining('Sperrliste'), findsNothing);

    await app.serverChanges(() => app.server.canPublishRevocationList = true);

    expect(
      find.text('Sperrliste: Veröffentlicht am 29.12.2026, 10:15 Uhr'),
      findsOneWidget,
    );
    expect(
      find.text('Sperrliste: Keine Sperrliste veröffentlicht'),
      findsOneWidget,
    );
    expect(find.text('7C:10'), findsNothing);

    await app.tap('SPERRLISTE');

    expect(find.text('7C:10'), findsOneWidget);
  });

  testApp('fits half a screen with large text', (app) async {
    app.server.addToDirectory('W' * 24, own: true);
    await founded(app);
    setWindow(app.tester, const Size(800, 600), textScale: 2);
    await app.tester.pumpAndSettle();

    await app.tap(open);
    await app.tester.ensureVisible(find.text('EINSEHEN').last);
    await app.tester.pumpAndSettle();
    await app.tester.tap(find.text('EINSEHEN').last);
    await app.tester.pumpAndSettle();
    await app.tester.ensureVisible(find.text('PEM-TEXT ANZEIGEN'));
    await app.tester.pumpAndSettle();
    await app.tester.tap(find.text('PEM-TEXT ANZEIGEN'));
    await app.tester.pumpAndSettle();
    // A RenderFlex overflow would have failed the test.
  });
}

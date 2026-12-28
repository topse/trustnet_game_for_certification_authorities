import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> open(TestApp app, [Size size = const Size(1280, 720)]) async {
    setWindow(app.tester, size);
    await app.open('/projektion');
  }

  testApp('the lobby shows the address as text and as a QR code', (app) async {
    final semantics = app.tester.ensureSemantics();
    app.server.addCompany('NordCert');
    await open(app);

    expect(find.byType(TitleLettering), findsOneWidget);
    expect(find.text(addresses.first), findsOneWidget);
    expect(find.byType(PrettyQrView), findsOneWidget);
    expect(
      find.bySemanticsLabel('QR-Code für ${addresses.first}'),
      findsOneWidget,
    );
    expect(find.text('NordCert'), findsOneWidget);

    await app.serverChanges(() {
      app.server.selectedAddress = addresses.last;
      app.server.addCompany('HanseKey');
    });

    expect(find.text(addresses.last), findsOneWidget);
    expect(
      find.bySemanticsLabel('QR-Code für ${addresses.last}'),
      findsOneWidget,
    );
    expect(find.text('HanseKey'), findsOneWidget);
    semantics.dispose();
  });

  testApp('has nothing to operate', (app) async {
    for (final state in GameState.values) {
      app.server.game = status(state);
      await open(app);

      expect(find.byType(AppButton), findsNothing, reason: '$state');
      expect(find.byType(TextField), findsNothing, reason: '$state');
    }
  });

  testApp('before a round shows who is ready', (app) async {
    app.server
      ..game = status(GameState.ready)
      ..addCompany('NordCert', operational: true)
      ..addCompany('HanseKey');
    await open(app);

    expect(find.text('RUNDE 1: KETTE UND VERTRAUENSANKER'), findsOneWidget);
    expect(find.text('betriebsbereit'), findsOneWidget);
    expect(find.text('noch in der Betriebsaufnahme'), findsOneWidget);
  });

  testApp('a round shows number, topic and the counting time', (app) async {
    await open(app);
    await app.serverChanges(
      () => app.server.game = status(
        GameState.round,
        number: 2,
        remaining: const Duration(minutes: 3),
      ),
    );

    expect(find.text('RUNDE 2'), findsOneWidget);
    expect(find.text('Kette und Vertrauensanker'), findsOneWidget);
    expect(find.text('03:00'), findsOneWidget);
    expect(find.text('PAUSE'), findsNothing);

    await app.tester.pump(const Duration(seconds: 1));
    expect(find.text('02:59'), findsOneWidget);

    await app.serverChanges(
      () => app.server.game = status(
        GameState.round,
        number: 2,
        remaining: const Duration(minutes: 2),
        paused: true,
      ),
    );
    await app.tester.pump(const Duration(seconds: 10));

    expect(find.text('02:00'), findsOneWidget);
    expect(find.text('PAUSE'), findsOneWidget);
  });

  testApp('follows the other game states', (app) async {
    await open(app);
    final screens = {
      GameState.tutorial: 'TUTORIAL',
      GameState.settlement: 'ABRECHNUNG',
      GameState.ended: 'ENDSTAND',
    };

    for (final MapEntry(key: state, value: title) in screens.entries) {
      await app.serverChanges(() => app.server.game = status(state));

      expect(find.text(title), findsOneWidget, reason: '$state');
    }
  });

  testApp('a lost connection keeps the screen and says so', (app) async {
    await open(app);

    app.server
      ..online = false
      ..channelsWork = false
      ..dropChannels();
    await app.tester.pumpAndSettle();

    expect(find.textContaining('Keine Verbindung zum Server'), findsOneWidget);
    expect(find.text(addresses.first), findsOneWidget);
  });

  for (final size in const [Size(1280, 720), Size(1920, 1080)]) {
    for (final state in [GameState.lobby, GameState.ready]) {
      testApp('16 companies fit at $size in ${state.name}', (app) async {
        final names = [
          for (var i = 10; i < 26; i++) 'Zertifikate Müller AG $i',
        ];
        for (final name in names) {
          app.server.addCompany(name);
        }
        app.server.game = status(state);
        await open(app, size);

        final screen = Offset.zero & size;
        for (final name in names) {
          final rect = app.tester.getRect(find.text(name));
          expect(screen.contains(rect.topLeft), isTrue, reason: name);
          expect(screen.contains(rect.bottomRight), isTrue, reason: name);
          expect(rect.height, greaterThanOrEqualTo(28), reason: 'readable');
        }
        expect(find.byType(Scrollable), findsNothing);
      });
    }
  }
}

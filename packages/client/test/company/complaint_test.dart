import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';
import '../support/files.dart';

const card = 'Müller GmbH · abgewiesen von SüdCert';
const back = 'ZURÜCK ZUM PULT';
const pem = '-----BEGIN CERTIFICATE-----\nabc\n';

void main() {
  setUpAll(loadFonts);
  late FakeFilePicker picker;
  setUp(() => picker = FakeFilePicker());

  Future<void> atDesk(TestApp app) async {
    setWindow(app.tester, const Size(1000, 2400));
    await app.open('/');
    await app.enter('Firmenname', 'NordCert');
    await app.submit();
    await app.tap('WEITER');
    await app.serverChanges(() {
      app.server
        ..counter = [
          CounterSlot(request: requestCase('b', 'Bäckerei Schmidt')),
          const CounterSlot(),
        ]
        ..completeOnboarding('NordCert')
        ..game = status(GameState.round);
    });
    await app.tap('VERSTANDEN');
    await app.serverChanges(
      () => app.server.complaints = [complaintCase('a', 'Müller GmbH')],
    );
  }

  Future<void> choose(TestApp app) async {
    picker.choose('neu.crt', utf8.encode(pem));
    await app.tap('DATEI AUSWÄHLEN');
  }

  testApp('a complaint stands above the requests and is announced', (
    app,
  ) async {
    await atDesk(app);

    expect(find.text('Neue Reklamation: Müller GmbH'), findsOneWidget);
    expect(
      app.tester.getTopLeft(find.text(card)).dy,
      lessThan(
        app.tester.getTopLeft(find.text('Bäckerei Schmidt · TLS-Server')).dy,
      ),
    );
    // Only the request has a deadline.
    expect(find.text('06:00'), findsOneWidget);
  });

  testApp('a complaint shows what was wrong and what was asked', (app) async {
    await atDesk(app);

    await app.tap(card);

    expect(
      find.text(
        'Reklamation: SüdCert hat euer Zertifikat für '
        'www.a.nordcert.trustnet.game abgewiesen.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('· Das Zertifikat darf selbst Zertifikate ausstellen.'),
      findsOneWidget,
    );
    expect(find.text('Guten Tag, hier schreibt Müller GmbH.'), findsOneWidget);
    await app.tap('ZERTIFIKAT HERUNTERLADEN');
    expect(picker.saved, contains('www.a.nordcert.trustnet.game.crt'));
    await app.tap('CSR HERUNTERLADEN');
    expect(picker.saved, contains('a.csr'));
    expect(find.text('EINSEHEN'), findsOneWidget);
    expect(find.text('SO UNTERSCHREIBST DU IN XCA'), findsOneWidget);
  });

  testApp('the heading on the page background is light', (app) async {
    await atDesk(app);

    await app.tap(card);

    final drawn = app.tester.widget<RichText>(
      find.descendant(
        of: find.text('URSPRÜNGLICHER ANTRAG'),
        matching: find.byType(RichText),
      ),
    );
    expect(drawn.text.style!.color, Palette.edgeLight);
  });

  testApp('a flawed replacement is said at the upload, then a good one '
      'closes the complaint', (app) async {
    await atDesk(app);
    setWindow(app.tester, const Size(1024, 768));
    await app.tap(card);
    app.server.replacementDefects = const ['Der Name fehlt.'];

    await choose(app);

    final error = find.textContaining('wurde nicht angenommen');
    expect(error, findsOneWidget);
    expect(find.textContaining('Der Name fehlt.'), findsOneWidget);
    expect(app.tester.getBottomLeft(error).dy, lessThanOrEqualTo(768));
    expect(find.text(back), findsOneWidget);

    app.server.replacementDefects = const [];
    await choose(app);

    expect(find.text(back), findsNothing);
    expect(
      find.text('Erledigt: Müller GmbH: Reklamation behoben.'),
      findsOneWidget,
    );
    expect(find.text(card), findsNothing);
  });

  testApp('the end of the round is said at an open complaint', (app) async {
    await atDesk(app);
    await app.tap(card);

    await app.serverChanges(
      () => app.server.game = status(GameState.settlement),
    );

    expect(find.textContaining('Die Runde ist vorbei'), findsOneWidget);
    expect(find.text('Guten Tag, hier schreibt Müller GmbH.'), findsOneWidget);
  });
}

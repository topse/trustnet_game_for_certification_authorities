import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/company/desk/case_view.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';
import '../support/files.dart';

const pasteLabel = 'Oder füge den PEM-Text des Zertifikats ein (Strg+V)';
const copyLabel = 'Kopiere den markierten Text mit Strg+C';
const pem = '-----BEGIN CERTIFICATE-----\nabc\n';
const mueller = 'Müller GmbH · TLS-Server';
const schmidt = 'Bäckerei Schmidt · TLS-Client';
const back = 'ZURÜCK ZUM PULT';

void main() {
  setUpAll(loadFonts);
  late FakeFilePicker picker;
  setUp(() => picker = FakeFilePicker());

  List<CounterSlot> twoCases({
    Duration remaining = const Duration(minutes: 6),
  }) => [
    CounterSlot(request: requestCase('a', 'Müller GmbH', remaining: remaining)),
    CounterSlot(
      request: requestCase(
        'b',
        'Bäckerei Schmidt',
        purpose: CertificatePurpose.tlsClient,
      ),
    ),
  ];

  /// An operational company at its desk in a running round.
  Future<void> atDesk(TestApp app, {List<CounterSlot>? counter}) async {
    setWindow(app.tester, const Size(1000, 2400));
    await app.open('/');
    await app.enter('Firmenname', 'NordCert');
    await app.submit();
    await app.tap('WEITER');
    await app.serverChanges(() {
      app.server
        ..counter = counter ?? twoCases()
        ..completeOnboarding('NordCert')
        ..game = status(GameState.round);
    });
    await app.tap('VERSTANDEN');
  }

  int sent(TestApp app) => app.server.requests
      .where((r) => r == 'POST ${ApiPaths.issueCertificate}')
      .length;

  Future<void> choose(TestApp app, [String content = pem]) async {
    picker.choose('kunde.crt', utf8.encode(content));
    await app.tap('DATEI AUSWÄHLEN');
  }

  testApp('the desk shows both stations and a card per request', (app) async {
    await atDesk(app);

    expect(find.text('SCHALTER'), findsOneWidget);
    expect(find.text('PFORTE'), findsOneWidget);
    expect(find.text(mueller), findsOneWidget);
    expect(find.text(schmidt), findsOneWidget);
    expect(find.text('06:00'), findsNWidgets(2));

    await app.tester.pump(const Duration(seconds: 3));

    expect(find.text('05:57'), findsNWidgets(2));
  });

  testApp('the last minute of a deadline is marked in words', (app) async {
    await atDesk(
      app,
      counter: twoCases(remaining: const Duration(seconds: 62)),
    );
    final mark = find.text('Letzte Minute').hitTestable();
    final card = find.ancestor(
      of: find.text(mueller),
      matching: find.byType(UrgentFrame),
    );
    expect(mark, findsNothing);
    final size = app.tester.getSize(card);

    await app.tester.pump(const Duration(seconds: 3));

    expect(mark, findsOneWidget);
    expect(app.tester.getSize(card), size);
    final announced = find.bySemanticsLabel('Letzte Minute: Müller GmbH');
    expect(announced, findsOneWidget);

    await app.tap(mueller);
    await app.tap(back);
    expect(announced, findsOneWidget);
  });

  testApp('a pause stops the deadlines and takes nothing', (app) async {
    await atDesk(app);
    await app.serverChanges(
      () => app.server.game = status(GameState.round, paused: true),
    );

    await app.tester.pump(const Duration(seconds: 30));
    expect(find.text('06:00'), findsNWidgets(2));

    await app.tap(mueller);
    expect(find.textContaining('Die Runde ist pausiert.'), findsOneWidget);
    expect(find.text('Guten Tag, hier schreibt Müller GmbH.'), findsOneWidget);
    await dropFile(app.tester, 'kunde.crt', utf8.encode(pem));
    expect(sent(app), 0);
    expect(
      find.textContaining('pausiert, deshalb wurde nichts eingereicht'),
      findsOneWidget,
    );

    await dropFile(
      app.tester,
      'key.pem',
      utf8.encode('-----BEGIN PRIVATE KEY-----\n'),
    );
    expect(find.textContaining('einen privaten Schlüssel'), findsOneWidget);
    await dropFile(app.tester, 'kunde.crt', utf8.encode(pem));

    await app.serverChanges(() => app.server.game = status(GameState.round));
    expect(find.textContaining('nichts eingereicht'), findsNothing);
    await choose(app);
    expect(sent(app), 1);
  });

  testApp('a free place says what became of its last case', (app) async {
    await atDesk(app);

    await app.serverChanges(() {
      app.server
        ..close('a', CaseOutcome.issued)
        ..close('b', CaseOutcome.expired);
    });

    expect(find.text('AUSGESTELLT'), findsOneWidget);
    expect(find.text('Müller GmbH'), findsOneWidget);
    expect(find.text('Frist abgelaufen'), findsOneWidget);
    expect(find.text('Bäckerei Schmidt'), findsOneWidget);
    // Both places of the counter and both of the gate.
    expect(find.text('Nächster Vorgang kommt gleich'), findsNWidgets(4));
  });

  testApp('a card opens the request with its CSR', (app) async {
    await atDesk(app);

    await app.tap(mueller);

    expect(find.text('Guten Tag, hier schreibt Müller GmbH.'), findsOneWidget);
    expect(find.text('KUNDENAKTE NR. 12345'), findsOneWidget);
    expect(find.text('Kunde: Müller GmbH'), findsOneWidget);
    expect(
      find.text(
        'Registrierte Namen: a.nordcert.trustnet.game und alle Namen darunter',
      ),
      findsOneWidget,
    );

    await app.tap('CSR HERUNTERLADEN');
    expect(
      utf8.decode(picker.saved['a.csr']!),
      '-----BEGIN CERTIFICATE REQUEST-----\na\n',
    );
    await app.tap('PEM-TEXT ANZEIGEN');
    expect(app.entered(copyLabel), '-----BEGIN CERTIFICATE REQUEST-----\na\n');

    await app.tap(back);
    expect(find.text(schmidt), findsOneWidget);
  });

  testApp('the keyboard opens a request and Escape leads back', (app) async {
    await atDesk(app);

    Focus.of(app.tester.element(find.text(mueller))).requestFocus();
    await app.tester.pumpAndSettle();
    await app.tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await app.tester.pumpAndSettle();
    expect(find.text(back), findsOneWidget);

    await app.tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await app.tester.pumpAndSettle();
    expect(find.text(schmidt), findsOneWidget);
  });

  testApp('the signed certificate goes to the customer', (app) async {
    await atDesk(app);
    await app.tap(mueller);

    await choose(app);

    expect(app.server.issued.single.caseId, 'a');
    expect(app.server.issued.single.content, base64Encode(utf8.encode(pem)));
    expect(find.textContaining('Zertifikat ist beim Kunden.'), findsOneWidget);
    expect(find.text('AUSGESTELLT'), findsOneWidget);
    expect(find.text(back), findsNothing);
  });

  testApp('a refused file leaves the case open and says why', (app) async {
    await atDesk(app);
    await app.tap(mueller);
    const texts = {
      ApiErrorCode.notACertificate:
          'Fehler: Das ist nicht genau ein Zertifikat. Exportiere in XCA nur '
          'das Kundenzertifikat als PEM (*.crt).',
      ApiErrorCode.certificateKeyMismatch:
          'Fehler: Dieses Zertifikat passt nicht zum Antrag: Der öffentliche '
          'Schlüssel ist ein anderer.',
      ApiErrorCode.containsPrivateKey:
          'Fehler: Diese Datei enthält einen privaten Schlüssel. Der private '
          'Schlüssel verlässt deine Firma nie. Exportiere nur das Zertifikat.',
    };
    for (final MapEntry(key: code, value: text) in texts.entries) {
      app.server.refuseNext = code;

      await choose(app);

      expect(find.text(text), findsOneWidget, reason: '$code');
      expect(find.text(back), findsOneWidget);
    }
  });

  testApp('a private key never leaves the browser', (app) async {
    await atDesk(app);
    await app.tap(mueller);

    await choose(app, '-----BEGIN PRIVATE KEY-----\nabc\n');

    expect(find.textContaining('einen privaten Schlüssel'), findsOneWidget);
    expect(sent(app), 0);

    await choose(app, 'a' * 65537);
    expect(find.textContaining('größer als 64 KB'), findsOneWidget);
    expect(sent(app), 0);
  });

  testApp('each case keeps its text and its error', (app) async {
    await atDesk(app);
    await app.tap(mueller);
    await app.enter(pasteLabel, 'für Müller');
    app.server.refuseNext = ApiErrorCode.certificateKeyMismatch;
    await app.tap('TEXT EINREICHEN');
    await app.tap(back);

    await app.tap(schmidt);
    expect(app.entered(pasteLabel), '');
    expect(find.textContaining('passt nicht zum Antrag'), findsNothing);
    await app.tap(back);

    await app.tap(mueller);
    expect(app.entered(pasteLabel), 'für Müller');
    expect(find.textContaining('passt nicht zum Antrag'), findsOneWidget);
  });

  group('a case that closes while it is open says so', () {
    Future<void> entered(TestApp app) async {
      await atDesk(app);
      await app.tap(mueller);
      await app.enter(pasteLabel, pem);
    }

    Future<void> expectGone(TestApp app, String why) async {
      expect(find.textContaining(why), findsOneWidget);
      expect(find.textContaining('nicht eingereicht'), findsOneWidget);
      expect(app.entered(pasteLabel), pem);
      await dropFile(app.tester, 'kunde.crt', utf8.encode(pem));
      expect(sent(app), 0);
      expect(
        find.textContaining('nicht mehr offen, deshalb wurde nichts'),
        findsOneWidget,
      );
      await app.tap(back);
      expect(find.text(back), findsNothing);
    }

    testApp('when its deadline passes', (app) async {
      await entered(app);
      await app.serverChanges(() => app.server.close('a', CaseOutcome.expired));
      await expectGone(app, 'Die Frist ist abgelaufen');
    });

    testApp('when the partner was faster', (app) async {
      await entered(app);
      await app.serverChanges(() => app.server.close('a', CaseOutcome.issued));
      await expectGone(app, 'schon ein Zertifikat eingereicht');
    });
  });

  testApp('the end of the round closes the open case and says what was lost', (
    app,
  ) async {
    await atDesk(app);
    await app.tap(mueller);
    await app.enter(pasteLabel, pem);

    await app.serverChanges(
      () => app.server.game = status(GameState.settlement),
    );

    expect(find.text(back), findsNothing);
    expect(find.textContaining('Die Runde ist vorbei'), findsOneWidget);
    expect(find.textContaining('nicht eingereicht'), findsOneWidget);
    expect(sent(app), 0);
  });

  testApp('a text that was sent is not called not handed in', (app) async {
    await atDesk(app);
    await app.tap(mueller);
    await app.enter(pasteLabel, pem);
    app.server.refuseNext = ApiErrorCode.certificateKeyMismatch;
    await app.tap('TEXT EINREICHEN');
    // Nor after another file has been sent since.
    app.server.refuseNext = ApiErrorCode.certificateKeyMismatch;
    await choose(app, 'etwas anderes');

    await app.serverChanges(() => app.server.close('a', CaseOutcome.expired));

    expect(find.textContaining('Die Frist ist abgelaufen'), findsOneWidget);
    expect(find.textContaining('nicht eingereicht'), findsNothing);
  });

  testApp('a new request is announced, but not after a reload', (app) async {
    await atDesk(app, counter: const [CounterSlot(), CounterSlot()]);
    expect(find.textContaining('Neuer Antrag'), findsNothing);

    await app.serverChanges(() => app.server.counter = twoCases());
    expect(find.text('Neuer Antrag: Müller GmbH'), findsOneWidget);

    await app.tester.pump(const Duration(seconds: 10));
    expect(find.textContaining('Neuer Antrag'), findsNothing);

    await app.open('/');
    expect(find.text(mueller), findsOneWidget);
    expect(find.textContaining('Neuer Antrag'), findsNothing);
  });

  testApp('the XCA steps use the language chosen anywhere', (app) async {
    setWindow(app.tester, const Size(1000, 2400));
    app.server.game = status(GameState.tutorial);
    await app.open('/');
    await app.enter('Firmenname', 'NordCert');
    await app.submit();
    await app.tap('WEITER');
    await app.tap('Englisch');
    await app.serverChanges(() {
      app.server
        ..counter = twoCases()
        ..completeOnboarding('NordCert')
        ..game = status(GameState.round);
    });
    await app.tap(mueller);

    await app.tap('SO UNTERSCHREIBST DU IN XCA');

    expect(find.textContaining('„NordCert CA“'), findsOneWidget);
    expect(find.textContaining('[default] TLS_server'), findsOneWidget);
    expect(find.textContaining('„Apply all“'), findsOneWidget);
    await app.tap('Deutsch');
    expect(find.textContaining('„Alles übernehmen“'), findsOneWidget);
  });

  testApp('the guide names the template of the requested purpose', (app) async {
    await atDesk(app);
    await app.tap(schmidt);

    await app.tap('SO UNTERSCHREIBST DU IN XCA');

    expect(find.textContaining('[default] TLS_client'), findsOneWidget);
    expect(find.textContaining('[default] TLS_server'), findsNothing);
  });

  testApp('the open request shows no more of the customer file', (app) async {
    await atDesk(app);
    await app.tap(mueller);

    expect(find.textContaining('Zweck:'), findsNothing);
  });

  testApp('the deadline stays in sight on a readable surface', (app) async {
    await atDesk(app);
    setWindow(app.tester, const Size(1024, 768));
    await app.tap(mueller);
    final deadline = find.byType(CaseDeadline);
    expect(
      find.descendant(of: deadline, matching: find.byType(Bevel)),
      findsOneWidget,
    );
    final at = app.tester.getTopLeft(deadline);

    await app.tester.ensureVisible(find.text('TEXT EINREICHEN'));
    await app.tester.pumpAndSettle();

    expect(app.tester.getTopLeft(deadline), at);
  });

  testApp('the header does not cover the focus ring below it', (app) async {
    await atDesk(app);
    await app.tap(mueller);

    final header = find
        .ancestor(
          of: find.byType(CaseDeadline),
          matching: find.byType(ColoredBox),
        )
        .last;
    final button = find.widgetWithText(AppButton, back);

    expect(
      app.tester.getTopLeft(button).dy - app.tester.getBottomLeft(header).dy,
      greaterThanOrEqualTo(FocusRing.reach),
    );
  });

  testApp('a refusal below the window is scrolled to', (app) async {
    await atDesk(app);
    setWindow(app.tester, const Size(1024, 768));
    await app.tap(mueller);
    await app.enter(pasteLabel, 'falsch');
    app.server.refuseNext = ApiErrorCode.notACertificate;

    await app.tap('TEXT EINREICHEN');

    final error = find.textContaining('nicht genau ein Zertifikat');
    expect(app.tester.getBottomLeft(error).dy, lessThanOrEqualTo(768));
  });

  testApp('a lost answer is not called not handed in', (app) async {
    await atDesk(app);
    await app.tap(mueller);
    await app.enter(pasteLabel, pem);
    app.server.loseAnswer = true;

    await app.tap('TEXT EINREICHEN');
    expect(find.textContaining('Keine Verbindung'), findsOneWidget);
    await app.serverChanges(() {});

    expect(find.textContaining('Zertifikat angekommen'), findsOneWidget);
    expect(find.textContaining('nicht eingereicht'), findsNothing);
    expect(find.textContaining('Keine Verbindung'), findsNothing);
  });

  testApp('an unreachable server is forgotten once it answers', (app) async {
    await atDesk(app);
    await app.tap(mueller);
    app.server.online = false;

    await choose(app);
    expect(find.textContaining('Keine Verbindung'), findsOneWidget);

    app.server.online = true;
    await app.serverChanges(() {});
    expect(find.textContaining('Keine Verbindung'), findsNothing);
    expect(find.text(back), findsOneWidget);
  });

  /// Hands in Müller's certificate and leaves the case before the answer.
  Future<void> leftWhileSending(TestApp app) async {
    await atDesk(app);
    await app.tap(mueller);
    app.server.hold = Completer<void>();
    await choose(app);
    await app.tap(back);
  }

  Future<void> answer(TestApp app) async {
    app.server.hold!.complete();
    app.server.hold = null;
    await app.tester.pumpAndSettle();
  }

  testApp('success after leaving names the customer', (app) async {
    await leftWhileSending(app);

    await answer(app);

    expect(
      find.text('Erledigt: Müller GmbH: Zertifikat ist beim Kunden.'),
      findsOneWidget,
    );
  });

  testApp('a refusal after leaving shows on the card', (app) async {
    await atDesk(app);
    await app.tap(mueller);
    app.server.refuseNext = ApiErrorCode.certificateKeyMismatch;
    app.server.hold = Completer<void>();
    await choose(app);
    await app.tap(back);
    expect(find.text('Nicht angenommen'), findsNothing);

    await answer(app);

    expect(find.text('Nicht angenommen'), findsOneWidget);
    await app.tap(mueller);
    expect(find.textContaining('passt nicht zum Antrag'), findsOneWidget);
  });

  testApp('a file dropped while another is on its way is told so', (app) async {
    await leftWhileSending(app);
    await app.tap(schmidt);

    await dropFile(app.tester, 'kunde.crt', utf8.encode(pem));

    expect(find.textContaining('wird noch etwas übertragen'), findsOneWidget);
    await answer(app);
    expect(find.textContaining('wird noch etwas übertragen'), findsNothing);
    expect(sent(app), 1);
  });

  testApp('a new request elsewhere keeps the text of the open one', (
    app,
  ) async {
    await atDesk(app);
    await app.tap(mueller);
    await app.enter(pasteLabel, 'angefangen');

    await app.serverChanges(() {
      app.server.counter = [
        app.server.counter.first,
        CounterSlot(request: requestCase('c', 'Hotel Seeblick')),
      ];
    });

    expect(app.entered(pasteLabel), 'angefangen');
    expect(find.text('Neuer Antrag: Hotel Seeblick'), findsOneWidget);
  });

  testApp('the notice lies over the page and moves nothing', (app) async {
    await atDesk(app, counter: const [CounterSlot(), CounterSlot()]);
    setWindow(app.tester, const Size(800, 600));
    await app.tester.pumpAndSettle();
    await app.tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await app.tester.pumpAndSettle();
    final station = app.tester.getTopLeft(find.text('PFORTE'));

    await app.serverChanges(
      () => app.server.counter = [
        CounterSlot(request: requestCase('a', 'Müller GmbH')),
        const CounterSlot(),
      ],
    );
    await app.serverChanges(() => app.server.counter = twoCases());

    for (final name in ['Müller GmbH', 'Bäckerei Schmidt']) {
      final notice = find.text('Neuer Antrag: $name');
      expect(app.tester.getBottomLeft(notice).dy, lessThanOrEqualTo(600));
    }
    expect(app.tester.getTopLeft(find.text('PFORTE')), station);
  });

  /// Whether the focus is on [finder] or around it.
  bool focused(TestApp app, Finder finder) =>
      Focus.of(app.tester.element(finder)).hasPrimaryFocus;

  testApp('Escape works from the header and returns to the card', (app) async {
    await atDesk(app);
    await app.tap(schmidt);
    Focus.of(app.tester.element(find.text('VERZEICHNIS'))).requestFocus();
    await app.tester.pumpAndSettle();

    await app.tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await app.tester.pumpAndSettle();

    expect(find.text(back), findsNothing);
    expect(focused(app, find.text(schmidt)), isTrue);
  });

  testApp('after issuing the focus is on the success message', (app) async {
    await atDesk(app);
    await app.tap(mueller);

    await choose(app);

    expect(
      focused(app, find.textContaining('Zertifikat ist beim Kunden.')),
      isTrue,
    );
  });

  testApp('a tab says that it is selected', (app) async {
    await atDesk(app);
    setWindow(app.tester, const Size(800, 600), textScale: 2);
    await app.tester.pumpAndSettle();

    expect(
      app.tester.getSemantics(find.text('SCHALTER (2)')),
      isSemantics(isButton: true, isSelected: true),
    );
    expect(
      app.tester.getSemantics(find.text('PFORTE (0)')),
      isSemantics(isButton: true, isSelected: false),
    );
  });

  testApp('half a screen shows the stations side by side', (app) async {
    await atDesk(app);

    setWindow(app.tester, const Size(800, 900));
    await app.tester.pumpAndSettle();

    expect(find.text('SCHALTER'), findsOneWidget);
    expect(find.text('PFORTE'), findsOneWidget);
  });

  testApp('with large text the stations become tabs', (app) async {
    await atDesk(app);
    setWindow(app.tester, const Size(800, 600), textScale: 2);
    await app.tester.pumpAndSettle();
    expect(find.text('SCHALTER (2)'), findsOneWidget);

    await app.tap('PFORTE (0)');
    expect(find.text(mueller), findsNothing);

    await app.tap('SCHALTER (2)');
    await app.tap(mueller);
    // A RenderFlex overflow would have failed the test.
    expect(find.byType(Folder), findsOneWidget);
  });
}

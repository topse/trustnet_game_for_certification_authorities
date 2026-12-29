import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';

const reset = 'BETRIEBSAUFNAHME ZURÜCKSETZEN';

void main() {
  setUpAll(loadFonts);

  Future<void> signedIn(TestApp app) async {
    setWindow(app.tester, const Size(1000, 1400));
    await app.open('/leitstand');
    await app.enter('Kennwort', password);
    await app.submit();
  }

  /// A company with two devices that can be reset, its details open.
  Future<void> opened(TestApp app) async {
    app.server
      ..found('NordCert')
      ..companyTokens['a'] = 'NordCert'
      ..companyTokens['b'] = 'NordCert';
    app.server.companies = const [
      CompanySummary(name: 'NordCert', operational: true, tutorialPassed: 0),
    ];
    await signedIn(app);
    await app.tap('NORDCERT');
  }

  /// The button of the topmost dialog.
  Future<void> press(TestApp app, String label) async {
    await app.tester.tap(find.widgetWithText(AppButton, label).last);
    await app.tester.pumpAndSettle();
  }

  AppButton button(TestApp app, String label) =>
      app.tester.widget(find.widgetWithText(AppButton, label));

  testApp('a click on a company shows its details', (app) async {
    await opened(app);

    expect(find.text('Angemeldete Geräte: 2'), findsOneWidget);
    expect(find.text('Zustand: betriebsbereit'), findsOneWidget);
    expect(find.textContaining('482913'), findsNothing);

    await press(app, 'BEITRITTSCODE ANZEIGEN');
    expect(find.text('Beitrittscode: 482913'), findsOneWidget);
  });

  testApp('says how the urgent notice stands', (app) async {
    app.server.consoleStats['NordCert'] = const ConsoleStats(
      notice: NoticeRecord(
        round: 4,
        hostName: 'www.a.nordcert.trustnet.game',
        sinceReceived: Duration(minutes: 4),
        revokedAfter: Duration(minutes: 2, seconds: 30),
        uses: 1,
      ),
    );
    await opened(app);

    // In the overview and in the dialog.
    expect(find.text('Eilmeldung: gesperrt nach 02:30'), findsNWidgets(2));
    expect(find.text('Runde 4 · www.a.nordcert.trustnet.game'), findsOneWidget);
    expect(
      find.text('Vor der Sperrung als echt angenommen: 1-mal'),
      findsOneWidget,
    );
  });

  testApp('counts the time of an open urgent notice', (app) async {
    app.server
      ..game = status(GameState.round, number: 4)
      ..consoleStats['NordCert'] = const ConsoleStats(
        notice: NoticeRecord(
          round: 4,
          hostName: 'www.a.nordcert.trustnet.game',
          sinceReceived: Duration(minutes: 1),
          revokedAfter: null,
          uses: 0,
        ),
      );
    await opened(app);

    await app.tester.pump(const Duration(seconds: 5));

    expect(find.text('Eilmeldung: offen seit 01:05'), findsNWidgets(2));
  });

  testApp('Enter opens the company that has the focus', (app) async {
    app.server.addCompany('SüdCert');
    await signedIn(app);

    Focus.of(app.tester.element(find.text('SÜDCERT'))).requestFocus();
    await app.tester.pumpAndSettle();
    await app.tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await app.tester.pumpAndSettle();

    expect(find.byType(AppDialog), findsOneWidget);
  });

  const record = CounterRecord(
    open: 2,
    expired: 1,
    issued: [
      IssuedRecord(
        round: 2,
        customerName: 'Bäckerei Schmidt',
        hostName: 'shop.schmidt.nordcert.trustnet.game',
        defects: [
          DefectNote(text: 'Name außerhalb', effectiveFromRound: 3),
          DefectNote(text: 'Kette fehlt', effectiveFromRound: 1),
        ],
        complaint: ComplaintState.open,
        attack: 'Fremder Name',
      ),
      IssuedRecord(
        round: 1,
        customerName: 'Müller GmbH',
        hostName: 'www.mueller.nordcert.trustnet.game',
        defects: [],
        complaint: null,
        attack: null,
      ),
    ],
    refused: [
      RefusedRecord(
        round: 2,
        customerName: 'Hotel Seeblick',
        hostName: 'ca.seeblick.nordcert.trustnet.game',
        reason: RefusalReason.rights,
        attack: 'Antrag auf CA-Recht',
        reasonRight: true,
      ),
      RefusedRecord(
        round: 2,
        customerName: 'Autohaus Kern',
        hostName: 'www.kern.nordcert.trustnet.game',
        reason: RefusalReason.notOwner,
        attack: null,
        reasonRight: null,
      ),
    ],
  );

  testApp('the details sum up the requests', (app) async {
    app.server.counterRecords['NordCert'] = record;
    await opened(app);

    expect(
      find.text(
        'Anträge: 2 offen · 2 ausgestellt, davon 1 mit Mangel · 2 abgelehnt · '
        '1 abgelaufen',
      ),
      findsOneWidget,
    );
  });

  testApp('the details list what was issued, with its defects', (app) async {
    app.server.counterRecords['NordCert'] = record;
    await opened(app);

    final newer = find.textContaining('Runde 2 · Bäckerei Schmidt');
    final older = find.textContaining('Runde 1 · Müller GmbH');
    expect(
      app.tester.getTopLeft(newer).dy,
      lessThan(app.tester.getTopLeft(older).dy),
    );
    expect(find.text('shop.schmidt.nordcert.trustnet.game'), findsOneWidget);
    expect(
      find.text('Mangel: Name außerhalb (zählt erst ab Runde 3)'),
      findsOneWidget,
    );
    expect(find.text('Mangel: Kette fehlt'), findsOneWidget);
    expect(find.text('ohne Mangel'), findsOneWidget);
  });

  testApp('the details say how each complaint stands', (app) async {
    app.server.counterRecords['NordCert'] = CounterRecord(
      open: 0,
      expired: 0,
      refused: [],
      issued: [
        for (final state in ComplaintState.values)
          IssuedRecord(
            round: 1,
            customerName: 'Müller GmbH',
            hostName: 'www.mueller.nordcert.trustnet.game',
            defects: const [],
            complaint: state,
            attack: null,
          ),
      ],
    );
    await opened(app);

    for (final state in ['offen', 'behoben', 'verworfen']) {
      expect(find.text('Reklamation: $state'), findsOneWidget);
    }
  });

  testApp('the details list what was refused', (app) async {
    app.server.counterRecords['NordCert'] = record;
    await opened(app);

    expect(find.text('Runde 2 · Hotel Seeblick'), findsOneWidget);
    expect(find.text('Grund: unzulässige Rechte beantragt'), findsOneWidget);
    expect(
      find.text('Antrag war ein Angriff: Antrag auf CA-Recht'),
      findsOneWidget,
    );
    expect(find.text('Grund richtig'), findsOneWidget);
    expect(find.text('Antrag war zulässig'), findsOneWidget);
  });

  testApp('the details say which certificate answered an attacker', (
    app,
  ) async {
    app.server.counterRecords['NordCert'] = record;
    await opened(app);

    expect(find.text('Antrag war ein Angriff: Fremder Name'), findsOneWidget);
  });

  const gate = GateRecord(
    open: 1,
    expired: 3,
    verdicts: [
      GateVerdictRecord(
        round: 1,
        target: 'shop.a.trustnet.game',
        source: 'Falsche Signatur',
        decision: Decision.reject,
        decisionRight: true,
        reasonRight: false,
      ),
      GateVerdictRecord(
        round: 1,
        target: 'shop.b.trustnet.game',
        source: 'Einwandfrei',
        decision: Decision.trust,
        decisionRight: false,
        reasonRight: null,
      ),
    ],
  );

  testApp('the details list the verdicts at the gate', (app) async {
    app.server.gateRecords['NordCert'] = gate;
    await opened(app);

    expect(find.text('Offen: 1 · Abgelaufen: 3'), findsOneWidget);
    expect(find.text('Runde 1 · shop.a.trustnet.game'), findsOneWidget);
    expect(find.text('Falsche Signatur'), findsOneWidget);
    expect(find.text('abgewiesen: richtig'), findsOneWidget);
    expect(find.text('Grund falsch'), findsOneWidget);
    expect(find.text('vertraut: falsch'), findsOneWidget);
  });

  testApp('says why a reset is not possible', (app) async {
    app.server.addCompany('NordCert');
    await signedIn(app);
    await app.tap('NORDCERT');
    const notOperational = 'Die Firma ist nicht betriebsbereit';

    for (final state in GameState.values) {
      await app.serverChanges(() => app.server.game = status(state));

      expect(button(app, reset).onPressed, isNull, reason: '$state');
      expect(
        find.textContaining(switch (state) {
          GameState.round =>
            'Während einer Runde lässt sich die Betriebsaufnahme',
          GameState.ended => 'Das Spiel ist zu Ende',
          _ => notOperational,
        }),
        findsOneWidget,
        reason: '$state',
      );
    }
  });

  testApp('a reset is asked for first, naming the consequence', (app) async {
    await opened(app);

    await press(app, reset);
    expect(find.textContaining('nicht mehr betriebsbereit'), findsOneWidget);
    await press(app, 'ABBRECHEN');
    expect(app.server.resets, isEmpty);

    await press(app, reset);
    await press(app, reset);

    expect(app.server.resets, ['nordcert']);
    expect(find.text('Zustand: noch in der Betriebsaufnahme'), findsOneWidget);
  });

  testApp('a double click resets once', (app) async {
    await opened(app);
    await press(app, reset);
    app.server.hold = Completer<void>();

    await press(app, reset);
    expect(button(app, reset).onPressed, isNull);
    app.server.hold!.complete();
    app.server.hold = null;
    await app.tester.pumpAndSettle();

    expect(app.server.resets, hasLength(1));
  });

  testApp('the question goes away when a reset is no longer possible', (
    app,
  ) async {
    await opened(app);
    await press(app, reset);

    await app.serverChanges(() => app.server.game = status(GameState.round));

    expect(find.byType(AppDialog), findsOneWidget);
    expect(app.server.resets, isEmpty);
  });

  testApp('dialog and question go away with the company', (app) async {
    await opened(app);
    await press(app, reset);

    await app.serverChanges(() => app.server.companies = []);

    expect(find.byType(AppDialog), findsNothing);
    expect(find.text('Zustand: Lobby'), findsOneWidget);
  });

  testApp('news while the dialog closes does not close the page', (app) async {
    await opened(app);

    app.server.companies = [];
    app.server.change();
    await app.tester.pump();
    await app.tester.pump();
    app.server.change();
    await app.tester.pumpAndSettle();

    expect(find.byType(AppDialog), findsNothing);
    expect(find.text('Zustand: Lobby'), findsOneWidget);
  });

  testApp('a refused reset is explained', (app) async {
    const texts = {
      ApiErrorCode.notDuringRound: 'Während einer Runde lässt sich',
      ApiErrorCode.unknownCompany: 'Diese Firma gibt es nicht mehr.',
    };
    await opened(app);
    for (final MapEntry(key: code, value: text) in texts.entries) {
      await press(app, reset);
      app.server.refuseNext = code;
      await press(app, reset);

      expect(find.textContaining(text), findsOneWidget, reason: '$code');
    }
  });

  testApp('fits a narrow window with large text', (app) async {
    app.server.addCompany('W' * 24);
    await signedIn(app);
    setWindow(app.tester, const Size(800, 600), textScale: 2);
    await app.tester.pumpAndSettle();

    await app.tap('W' * 24);
  });
}

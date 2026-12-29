import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';
import '../support/files.dart';

const card = 'Müller GmbH · TLS-Server';
const refuse = 'ABLEHNEN';
const send = 'ABLEHNUNG ABSENDEN';
const rights = 'UNZULÄSSIGE RECHTE BEANTRAGT';
const showCsr = 'CSR EINSEHEN';
const readInXca = 'Was im CSR steht, liest du in XCA.';

void main() {
  setUpAll(loadFonts);

  /// An operational company at its desk with one request.
  Future<void> atDesk(
    TestApp app, {
    RequestCase? request,
    List<RefusalReason> reasons = const [
      RefusalReason.rights,
      RefusalReason.notOwner,
    ],
    Size size = const Size(1000, 2400),
  }) async {
    setWindow(app.tester, const Size(1000, 2400));
    await app.open('/');
    await app.enter('Firmenname', 'NordCert');
    await app.submit();
    await app.tap('WEITER');
    await app.serverChanges(() {
      app.server
        ..counter = [
          CounterSlot(request: request ?? requestCase('a', 'Müller GmbH')),
          const CounterSlot(),
        ]
        ..refusalReasons = reasons
        ..completeOnboarding('NordCert')
        ..game = status(GameState.round);
    });
    await app.tap('VERSTANDEN');
    setWindow(app.tester, size);
    await app.tester.pumpAndSettle();
  }

  AppButton button(TestApp app, String label) =>
      app.tester.widget(find.widgetWithText(AppButton, label));

  testApp('a request is refused with a reason of the round', (app) async {
    await atDesk(app);
    await app.tap(card);

    await app.tap(refuse);
    expect(find.text('WARUM LEHNT IHR AB?'), findsOneWidget);
    expect(button(app, send).onPressed, isNull);
    expect(find.text('Wähle zuerst einen Grund.'), findsOneWidget);
    expect(
      find.text('NAME LIEGT AUSSERHALB UNSERES NAMENSRAUMS'),
      findsNothing,
    );

    await app.tap(rights);
    await app.tap(send);

    expect(app.server.refusals.single.caseId, 'a');
    expect(app.server.refusals.single.reason, RefusalReason.rights);
    // Neutral: nothing says whether that was right.
    expect(
      find.text('Hinweis: Müller GmbH: Ihr habt abgelehnt.'),
      findsOneWidget,
    );
    expect(find.text('ABGELEHNT'), findsOneWidget);
    expect(find.textContaining('richtig'), findsNothing);
  });

  testApp('a request is refused by keyboard alone', (app) async {
    await atDesk(app);
    await app.tap(card);

    bool focused(String label) =>
        Focus.of(app.tester.element(find.text(label))).hasPrimaryFocus;
    Future<void> press(LogicalKeyboardKey key) async {
      await app.tester.sendKeyEvent(key);
      await app.tester.pumpAndSettle();
    }

    expect(focused('ZURÜCK ZUM PULT'), isTrue);
    for (final label in [refuse, rights, send]) {
      for (var i = 0; i < 40 && !focused(label); i++) {
        await press(LogicalKeyboardKey.tab);
      }
      expect(focused(label), isTrue, reason: label);
      await press(LogicalKeyboardKey.enter);
    }

    expect(app.server.refusals, hasLength(1));
  });

  testApp('a double click refuses once', (app) async {
    await atDesk(app);
    await app.tap(card);
    await app.tap(refuse);
    await app.tap(rights);
    await app.tester.ensureVisible(find.text(send));
    await app.tester.pumpAndSettle();
    app.server.hold = Completer<void>();

    // Twice before the button is built again, and once after that.
    await app.tester.tap(find.text(send));
    await app.tester.tap(find.text(send));
    await app.tester.pumpAndSettle();
    await app.tester.tap(find.text(send));
    await app.tester.pumpAndSettle();
    expect(button(app, send).onPressed, isNull);
    app.server.hold!.complete();
    app.server.hold = null;
    await app.tester.pumpAndSettle();

    expect(app.server.refusals, hasLength(1));
  });

  testApp('a refusal of a closed case brings the reason into view', (
    app,
  ) async {
    await atDesk(app, size: const Size(1000, 500));
    await app.tap(card);
    await app.tap(refuse);
    await app.tap(rights);
    // The browser has not heard of it yet.
    app.server.close('a', CaseOutcome.expired);

    await app.tap(send);

    final notice = app.tester.getRect(
      find.text(
        'Hinweis: Die Frist ist abgelaufen, der Vorgang ist geschlossen.',
      ),
    );
    expect(notice.top, greaterThanOrEqualTo(0));
    expect(notice.bottom, lessThanOrEqualTo(500));
  });

  testApp('a refusal without an answer says that the text was not sent', (
    app,
  ) async {
    await atDesk(app);
    await app.tap(card);
    await app.enter(
      'Oder füge den PEM-Text des Zertifikats ein (Strg+V)',
      'angefangen',
    );
    await app.tap(refuse);
    await app.tap(rights);
    app.server.loseAnswer = true;
    await app.tap(send);

    await app.serverChanges(() {});

    expect(
      find.text(
        'Hinweis: Für diesen Antrag ist ein Urteil angekommen: abgelehnt. Dein '
        'eingefügter Text wurde nicht eingereicht.',
      ),
      findsOneWidget,
    );
  });

  testApp('a failed refusal does not show up at the upload', (app) async {
    await atDesk(app);
    await app.tap(card);
    await app.tap(refuse);
    await app.tap(rights);
    app.server.refuseNext = ApiErrorCode.invalidRequest;
    await app.tap(send);
    expect(find.byType(InlineMessage), findsOneWidget);
    await app.serverChanges(
      () => app.server.game = status(GameState.round, paused: true),
    );

    await dropFile(
      app.tester,
      'kunde.crt',
      utf8.encode('-----BEGIN CERTIFICATE-----\nabc\n'),
    );
    await app.tester.pumpAndSettle();
    await app.serverChanges(() => app.server.game = status(GameState.round));

    expect(find.byType(InlineMessage), findsNothing);
  });

  testApp('a refusal the server does not take is explained once', (app) async {
    await atDesk(app);
    await app.tap(card);
    await app.tap(refuse);
    await app.tap(rights);
    app.server.refuseNext = ApiErrorCode.actionNotPossible;

    await app.tap(send);

    expect(find.byType(InlineMessage), findsOneWidget);
    expect(find.textContaining('Das geht gerade nicht'), findsOneWidget);
  });

  testApp('a request refused on the other device is said so', (app) async {
    await atDesk(app);
    await app.tap(card);

    await app.serverChanges(() => app.server.close('a', CaseOutcome.refused));

    expect(
      find.text(
        'Hinweis: Für diesen Antrag ist ein Urteil angekommen: abgelehnt.',
      ),
      findsOneWidget,
    );
    expect(button(app, refuse).onPressed, isNull);
  });

  testApp('nothing is refused as long as the round has no reasons', (
    app,
  ) async {
    await atDesk(app, reasons: const []);

    await app.tap(card);

    expect(find.text(refuse), findsNothing);
    expect(find.text('AUSSTELLEN'), findsOneWidget);
  });

  testApp('a complaint cannot be refused', (app) async {
    await atDesk(app);
    await app.serverChanges(
      () => app.server.complaints = [complaintCase('c', 'Hotel Seeblick')],
    );

    await app.tap('Hotel Seeblick · abgewiesen von SüdCert');

    expect(find.text(refuse), findsNothing);
  });

  testApp('a CSR is read in XCA until the round offers its content', (
    app,
  ) async {
    await atDesk(app);
    await app.tap(card);

    expect(find.text(readInXca), findsOneWidget);
    expect(find.text(showCsr), findsNothing);
  });

  testApp('the content of a CSR is shown like a certificate', (app) async {
    await atDesk(app, request: requestCase('a', 'Müller GmbH', csr: caRequest));
    await app.tap(card);
    expect(find.text(readInXca), findsNothing);

    await app.tap(showCsr);

    expect(find.text(caRequest.subject), findsOneWidget);
    expect(find.text('www.a.nordcert.trustnet.game'), findsWidgets);
    expect(find.text('CA: Ja'), findsOneWidget);
    expect(find.text('digitalSignature, keyCertSign'), findsOneWidget);
    expect(find.text('nicht beantragt'), findsOneWidget);
    expect(find.text('Darauf kommt es an'), findsNothing);
  });

  testApp('the original request of a complaint shows its CSR too', (app) async {
    await atDesk(app);
    await app.serverChanges(() {
      app.server.complaints = [
        complaintCase('c', 'Hotel Seeblick').copyWith(
          request: customerRequest('c', 'Hotel Seeblick', csr: caRequest),
        ),
      ];
    });
    await app.tap('Hotel Seeblick · abgewiesen von SüdCert');

    await app.tap(showCsr);

    // The chain picture below names CA rights too.
    expect(
      find.descendant(
        of: find.byType(AppDialog),
        matching: find.text('CA: Ja'),
      ),
      findsOneWidget,
    );
  });

  testApp('the CSR fits a narrow window with large text', (app) async {
    await atDesk(app, request: requestCase('a', 'Müller GmbH', csr: caRequest));
    setWindow(app.tester, const Size(480, 800), textScale: 2);
    await app.tester.pumpAndSettle();
    await app.tap(card);

    await app.tap(showCsr);

    // A RenderFlex overflow would have failed the test.
    expect(app.tester.takeException(), isNull);
    expect(find.text('CA: Ja'), findsOneWidget);
  });

  testApp('the reasons fit a narrow window with large text', (app) async {
    await atDesk(app, reasons: RefusalReason.values);
    setWindow(app.tester, const Size(480, 800), textScale: 2);
    await app.tester.pumpAndSettle();
    await app.tap(card);

    await app.tap(refuse);

    expect(app.tester.takeException(), isNull);
  });

  testApp('a refused briefing case is resolved with its CSR', (app) async {
    app.server.judgements['a'] = const JudgedBriefing(
      id: 'a',
      subject: 'www.a.nordcert.trustnet.game',
      verdict: Verdict.refused,
      reason: null,
      refusalReason: RefusalReason.rights,
      right: true,
      resolution: refusedResolution,
      checklist: [],
    );
    await atDesk(
      app,
      request: requestCase('a', 'Müller GmbH', briefing: true),
      size: const Size(1000, 768),
    );
    await app.tap('EINWEISUNG · ANTRAG');
    await app.tap(refuse);
    await app.tap(rights);

    await app.tap(send);

    final stamp = app.tester.getRect(find.text('RICHTIG'));
    expect(stamp.top, greaterThan(0));
    expect(stamp.bottom, lessThanOrEqualTo(768));
    expect(
      find.text('Ihr habt abgelehnt: unzulässige Rechte beantragt.'),
      findsOneWidget,
    );
    expect(find.text('CA: Ja'), findsOneWidget);
    expect(find.text('Darauf kommt es an'), findsOneWidget);
    expect(find.text('KETTENBILD'), findsNothing);
    expect(find.text('PRÜFLISTE FÜR EUER ZERTIFIKAT'), findsNothing);
  });
}

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';
import '../support/files.dart';

const publish = 'SPERRLISTE VERÖFFENTLICHEN';
const submitText = 'TEXT EINREICHEN';
const pasteLabel = 'Oder füge den PEM-Text der Sperrliste ein (Strg+V)';
const published =
    'Erledigt: Sperrliste veröffentlicht. Alle Firmen können sie jetzt abrufen.';
const pem = '-----BEGIN X509 CRL-----\nabc\n';
const noticeCard = 'Müller GmbH: privater Schlüssel gestohlen';
const alert =
    '+++ EILMELDUNG +++ Müller GmbH: privater Schlüssel gestohlen. '
    'Anklicken zum Öffnen.';
const fetch = 'SPERRLISTE ABRUFEN';
const onCard = 'shop.\u200Ba.\u200Btrustnet.\u200Bgame';

void main() {
  setUpAll(loadFonts);
  late FakeFilePicker picker;
  setUp(() => picker = FakeFilePicker());

  /// An operational company in round 4.
  Future<void> inRound4(
    TestApp app, {
    Size size = const Size(1000, 2400),
    double textScale = 1,
    void Function()? desk,
  }) async {
    setWindow(app.tester, size, textScale: textScale);
    await app.open('/');
    await app.enter('Firmenname', 'NordCert');
    await app.submit();
    await app.tap('WEITER');
    await app.serverChanges(() {
      app.server
        ..canPublishRevocationList = true
        ..completeOnboarding('NordCert')
        ..game = status(GameState.round, number: 4);
      desk?.call();
    });
    await app.tap('VERSTANDEN');
  }

  Future<void> submitFile(TestApp app, [String content = pem]) async {
    picker.choose('liste.pem', utf8.encode(content));
    await app.tap('DATEI AUSWÄHLEN');
  }

  group('publishing', () {
    testApp('is offered only once the server says so', (app) async {
      setWindow(app.tester, const Size(1000, 2400));
      await app.open('/');
      await app.enter('Firmenname', 'NordCert');
      await app.submit();
      await app.tap('WEITER');
      expect(find.text(publish), findsNothing);

      // Also between the rounds.
      await app.serverChanges(() {
        app.server
          ..canPublishRevocationList = true
          ..completeOnboarding('NordCert')
          ..game = status(GameState.settlement, number: 4);
      });

      expect(find.text(publish), findsOneWidget);
    });

    testApp('shows the guide in both languages of XCA', (app) async {
      await inRound4(app);
      await app.tap(publish);

      expect(find.textContaining('„CRL erstellen“'), findsOneWidget);
      expect(
        find.text('Ihr habt noch keine Sperrliste veröffentlicht.'),
        findsOneWidget,
      );

      await app.tap('Englisch');

      expect(find.textContaining('„Generate CRL“'), findsOneWidget);
    });

    testApp('sends the file and shows the list with time and numbers', (
      app,
    ) async {
      app.server.nextSerialNumbers = const ['1B:22', '4A:01'];
      await inRound4(app);
      await app.tap(publish);

      await submitFile(app);

      expect(app.server.publishedLists, [base64Encode(utf8.encode(pem))]);
      expect(find.text(published), findsOneWidget);
      expect(
        find.text('Veröffentlicht am 29.12.2026, 10:15 Uhr'),
        findsOneWidget,
      );
      expect(find.text('1B:22'), findsOneWidget);
      expect(find.text('4A:01'), findsOneWidget);
    });

    testApp('takes pasted text and a dropped file', (app) async {
      await inRound4(app);
      await app.tap(publish);

      await app.enter(pasteLabel, pem);
      await app.tap(submitText);
      await dropFile(app.tester, 'liste.pem', utf8.encode(pem));

      expect(app.server.publishedLists, hasLength(2));
    });

    const errors = {
      ApiErrorCode.notARevocationList: 'nicht genau eine lesbare Sperrliste',
      ApiErrorCode.revocationListSignatureInvalid:
          'nicht von eurer Firmen-CA unterschrieben',
      ApiErrorCode.actionNotPossible: 'Das geht gerade nicht',
    };
    for (final MapEntry(key: code, value: message) in errors.entries) {
      testApp('says at once why ${code.name}', (app) async {
        await inRound4(app);
        await app.tap(publish);
        app.server.refuseNext = code;

        await submitFile(app);

        expect(find.textContaining(message), findsOneWidget);
        expect(find.text(published), findsNothing);
      });
    }

    testApp('never sends a private key', (app) async {
      await inRound4(app);
      await app.tap(publish);

      await submitFile(app, '-----BEGIN PRIVATE KEY-----\nabc\n');

      expect(app.server.publishedLists, isEmpty);
      expect(
        find.textContaining('Exportiere nur die Sperrliste'),
        findsOneWidget,
      );
    });

    testApp('forgets what it said when the page is opened again', (app) async {
      await inRound4(app);
      await app.tap(publish);
      await submitFile(app);
      await app.tap('SCHLIEßEN');

      await app.tap(publish);

      expect(find.text(published), findsNothing);
    });

    testApp('forgets what it said when the partner publishes', (app) async {
      await inRound4(app);
      await app.tap(publish);
      await submitFile(app);

      await app.serverChanges(
        () =>
            app.server.revocationLists['NordCert'] = revocationList(['7C:10']),
      );

      expect(find.text(published), findsNothing);
    });

    testApp('works in a pause and forgets what it said after it', (app) async {
      await inRound4(app);
      await app.serverChanges(
        () =>
            app.server.game = status(GameState.round, number: 4, paused: true),
      );
      await app.tap(publish);
      await submitFile(app);
      expect(find.text(published), findsOneWidget);

      await app.serverChanges(
        () => app.server.game = status(GameState.round, number: 4),
      );

      expect(find.text(published), findsNothing);
    });

    testApp('keeps what was entered when closed with Escape', (app) async {
      await inRound4(app);
      await app.tap(publish);
      await app.enter(pasteLabel, 'angefangen');

      await app.tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await app.tester.pumpAndSettle();
      expect(find.text(pasteLabel), findsNothing);
      await app.tap(publish);

      expect(app.entered(pasteLabel), 'angefangen');
    });

    testApp('fits 480 pixels with large text and many numbers', (app) async {
      app.server.revocationLists['NordCert'] = revocationList([
        for (var i = 10; i < 70; i++) '5F:3C:99:0A:12:$i',
      ]);
      await inRound4(app, size: const Size(480, 768), textScale: 2);

      await app.tap(publish);
      await app.tester.ensureVisible(find.text('5F:3C:99:0A:12:10'));
      await app.tester.pumpAndSettle();
      // A RenderFlex overflow would have failed the test.
    });
  });

  group('urgent notice', () {
    Future<void> withNotice(TestApp app, {Duration? revokedAfter}) async {
      await inRound4(app, size: const Size(1000, 768));
      await app.serverChanges(
        () => app.server.notice = urgentNotice(
          'a',
          'Müller GmbH',
          sinceReceived: const Duration(seconds: 30),
          revokedAfter: revokedAfter,
        ),
      );
    }

    testApp('stays announced until it is clicked', (app) async {
      await withNotice(app);

      await app.tester.pump(const Duration(minutes: 1));
      expect(find.text(alert), findsOneWidget);

      await app.tap(alert);

      expect(find.text(alert), findsNothing);
      expect(find.textContaining('Seriennummer 4A:01.'), findsOneWidget);
      await app.tap('ZURÜCK ZUM PULT');
      expect(find.text(alert), findsNothing);
      expect(find.text(noticeCard), findsOneWidget);
    });

    testApp('lies on top of the counter', (app) async {
      await inRound4(
        app,
        desk: () => app.server.complaints = [complaintCase('b', 'Bäcker')],
      );
      await app.serverChanges(
        () => app.server.notice = urgentNotice('a', 'Müller GmbH'),
      );

      expect(
        app.tester.getTopLeft(find.text(noticeCard)).dy,
        lessThan(
          app.tester
              .getTopLeft(find.text('Bäcker · abgewiesen von SüdCert'))
              .dy,
        ),
      );
    });

    testApp('counts its time, which stands still in a pause', (app) async {
      await withNotice(app);
      await app.tap(noticeCard);
      expect(find.text('00:30'), findsOneWidget);

      await app.tester.pump(const Duration(seconds: 5));
      expect(find.text('00:35'), findsOneWidget);

      await app.serverChanges(() {
        app.server
          ..notice = urgentNotice(
            'a',
            'Müller GmbH',
            sinceReceived: const Duration(seconds: 40),
          )
          ..game = status(GameState.round, number: 4, paused: true);
      });
      await app.tester.pump(const Duration(seconds: 20));

      expect(find.text('00:40'), findsOneWidget);
    });

    testApp('is done once the list with its number is published', (app) async {
      await withNotice(app);
      await app.tap(noticeCard);
      expect(find.textContaining('steht noch nicht auf eurer'), findsOneWidget);

      await app.tester.ensureVisible(find.text(publish).last);
      await app.tester.pumpAndSettle();
      await app.tester.tap(find.text(publish).last);
      await app.tester.pumpAndSettle();
      await submitFile(app);
      await app.tap('SCHLIEßEN');

      expect(find.text('Erledigt: Gesperrt nach 02:30'), findsOneWidget);
      expect(find.textContaining('steht noch nicht'), findsNothing);
    });

    testApp('can be opened by keyboard', (app) async {
      await withNotice(app);

      for (var i = 0; i < 20; i++) {
        await app.tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await app.tester.pump();
        final focused = find.descendant(
          of: find.byElementPredicate(
            (element) => element == FocusManager.instance.primaryFocus?.context,
          ),
          matching: find.text(alert),
        );
        if (focused.evaluate().isNotEmpty) break;
      }
      await app.tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await app.tester.pumpAndSettle();

      expect(find.textContaining('Seriennummer 4A:01.'), findsOneWidget);
    });

    testApp('fits 480 pixels with large text', (app) async {
      await inRound4(app, size: const Size(480, 768), textScale: 2);
      await app.serverChanges(
        () => app.server.notice = urgentNotice('a', 'W' * 24),
      );

      await app.tap(
        '+++ EILMELDUNG +++ ${'W' * 24}: privater Schlüssel gestohlen. '
        'Anklicken zum Öffnen.',
      );
      await app.tester.ensureVisible(find.text(publish).last);
      await app.tester.pumpAndSettle();
    });
  });

  group('notice at its end', () {
    Future<void> opened(TestApp app) async {
      await inRound4(app);
      await app.serverChanges(
        () => app.server.notice = urgentNotice('a', 'Müller GmbH'),
      );
      await app.tap(noticeCard);
    }

    testApp('that leaves the desk while open is done, not wrong', (app) async {
      await opened(app);

      await app.serverChanges(() => app.server.notice = null);

      expect(find.text('Erledigt: Die Eilmeldung ist erledigt.'), findsOne);
      expect(find.textContaining('steht noch nicht'), findsNothing);
      expect(
        app.tester
            .widgetList<WrongFrame>(find.byType(WrongFrame))
            .any((frame) => frame.wrong),
        isFalse,
      );
    });

    testApp('warns and is announced again when the number is lost', (
      app,
    ) async {
      const warning =
          'Achtung: Auf eurer neuesten Sperrliste fehlt die Seriennummer '
          'wieder.';
      await opened(app);
      await app.serverChanges(
        () => app.server.notice = urgentNotice(
          'a',
          'Müller GmbH',
          revokedAfter: const Duration(minutes: 2),
        ),
      );
      expect(find.text(alert), findsNothing);

      await app.serverChanges(
        () => app.server.notice = urgentNotice(
          'a',
          'Müller GmbH',
          revokedAfter: const Duration(minutes: 2),
          revoked: false,
        ),
      );

      expect(find.text(warning), findsOneWidget);
      expect(find.textContaining('Gesperrt nach'), findsNothing);
      expect(find.text(publish), findsNWidgets(2));
      await app.tap(alert);
      expect(find.text(alert), findsNothing);
      await app.tap('ZURÜCK ZUM PULT');
      expect(find.text(warning), findsOneWidget);
    });

    testApp('outlives the round and is listed until revoked', (app) async {
      await opened(app);

      await app.serverChanges(
        () => app.server.game = status(GameState.settlement, number: 4),
      );

      expect(
        find.textContaining('Die Eilmeldung bleibt offen'),
        findsOneWidget,
      );
      expect(find.textContaining('Noch offene Eilmeldung'), findsOneWidget);

      await app.serverChanges(
        () =>
            app.server.revocationLists['NordCert'] = revocationList(['4A:01']),
      );

      expect(find.textContaining('Noch offene Eilmeldung'), findsNothing);
    });
  });

  group('complaint', () {
    Future<void> opened(TestApp app, ComplaintCase complaint) async {
      await inRound4(app, desk: () => app.server.complaints = [complaint]);
      await app.tap('Müller GmbH · abgewiesen von SüdCert');
    }

    testApp('asks to revoke first and says what is missing', (app) async {
      await opened(app, complaintCase('a', 'Müller GmbH', revoked: false));

      expect(find.textContaining('(Seriennummer 4A:01)'), findsOneWidget);
      expect(
        find.textContaining('noch nicht auf eurer veröffentlichten'),
        findsOneWidget,
      );
      expect(
        find.text('Hinweis: Das neue Zertifikat fehlt noch.'),
        findsOneWidget,
      );
      expect(find.text('DATEI AUSWÄHLEN'), findsOneWidget);
    });

    testApp('with an accepted replacement waits for the list only', (
      app,
    ) async {
      await opened(
        app,
        complaintCase('a', 'Müller GmbH', revoked: false, replaced: true),
      );

      expect(find.text('Es fehlt nur noch die Sperrliste.'), findsOneWidget);
      expect(find.text('DATEI AUSWÄHLEN'), findsNothing);
    });

    /// As the server does once the list has the number and there is a
    /// replacement.
    void closedByList(TestApp app) {
      app.server
        ..complaints = const []
        ..revocationLists['NordCert'] = revocationList(['4A:01']);
    }

    void expectDone() {
      expect(find.textContaining('noch nicht auf eurer'), findsNothing);
      expect(find.text('Es fehlt nur noch die Sperrliste.'), findsNothing);
      expect(find.text(publish), findsOneWidget, reason: 'the header');
      expect(
        find.text('Erledigt: Das neue Zertifikat ist angenommen.'),
        findsOneWidget,
      );
    }

    testApp('is shown as done once publishing has closed it', (app) async {
      await opened(
        app,
        complaintCase('a', 'Müller GmbH', revoked: false, replaced: true),
      );
      app.server.nextSerialNumbers = const ['4A:01'];
      await app.tester.ensureVisible(find.text(publish).last);
      await app.tester.pumpAndSettle();
      await app.tester.tap(find.text(publish).last);
      await app.tester.pumpAndSettle();
      // The fake server leaves closing the complaint to the test.
      app.server.complaints = const [];
      await submitFile(app);
      await app.tap('SCHLIEßEN');

      expectDone();
    });

    testApp('is shown as done when the partner publishes', (app) async {
      await opened(app, complaintCase('a', 'Müller GmbH', revoked: false));

      await app.serverChanges(() => closedByList(app));

      expectDone();
    });

    testApp('brings what is missing into view once replaced', (app) async {
      await inRound4(
        app,
        size: const Size(480, 768),
        textScale: 2,
        desk: () => app.server.complaints = [
          complaintCase('a', 'Müller GmbH', revoked: false),
        ],
      );
      await app.tap('Müller GmbH · abgewiesen von SüdCert');
      await app.tester.ensureVisible(find.text('DATEI AUSWÄHLEN'));
      await app.tester.pumpAndSettle();

      await app.serverChanges(
        () => app.server.complaints = [
          complaintCase('a', 'Müller GmbH', revoked: false, replaced: true),
        ],
      );

      final missing = find.text('Es fehlt nur noch die Sperrliste.');
      expect(missing, findsOneWidget);
      expect(app.tester.getTopLeft(missing).dy, inInclusiveRange(0, 768));
    });

    testApp('says nothing about lists before round 4', (app) async {
      await opened(app, complaintCase('a', 'Müller GmbH'));

      expect(find.textContaining('Sperre zuerst'), findsNothing);
    });
  });

  group('gate', () {
    Future<void> atGate(
      TestApp app, {
      Size size = const Size(1000, 2400),
    }) async {
      await inRound4(
        app,
        size: size,
        desk: () => app.server.gate = [
          GateSlot(connection: connectionCase('a')),
          const GateSlot(),
        ],
      );
      await app.tap(onCard);
    }

    Future<void> choose(TestApp app, String company) async {
      await app.tap(fetch);
      await app.tapInDialog(company);
    }

    testApp('states the list of any company, without marking', (app) async {
      app.server
        ..addToDirectory('SüdCert', list: revocationList(['4A:01', '7C:10']))
        ..addToDirectory('WestCert');
      await atGate(app);

      await choose(app, 'SÜDCERT');

      expect(find.text('SPERRLISTE ABRUFEN'), findsOneWidget);
      expect(find.text('Sperrliste von SüdCert'), findsOneWidget);
      // The presented certificate has this number.
      expect(find.text('4A:01'), findsOneWidget);
      expect(find.byType(Highlight), findsNothing);

      await choose(app, 'WESTCERT');

      expect(find.text('Keine Sperrliste veröffentlicht'), findsOneWidget);
      expect(find.text('4A:01'), findsNothing);
    });

    testApp('fetches anew each time', (app) async {
      app.server.addToDirectory('SüdCert');
      await atGate(app);
      await choose(app, 'SÜDCERT');

      app.server.directory = [];
      app.server.addToDirectory('SüdCert', list: revocationList(['7C:10']));
      await choose(app, 'SÜDCERT');

      expect(find.text('7C:10'), findsOneWidget);
    });

    testApp('keeps the verdict in reach of a long list', (app) async {
      app.server.addToDirectory(
        'SüdCert',
        list: revocationList([for (var i = 100; i < 400; i++) '5F:$i']),
      );
      await atGate(app, size: const Size(1000, 768));

      // Both move together when the page scrolls.
      double gap() =>
          app.tester.getTopLeft(find.text('VERTRAUEN')).dy -
          app.tester.getTopLeft(find.text(fetch)).dy;
      final before = gap();
      await choose(app, 'SÜDCERT');

      expect(gap() - before, lessThan(400));
    });

    testApp('says when it was fetched and fetches again', (app) async {
      app.server.addToDirectory('SüdCert');
      await atGate(app);
      await choose(app, 'SÜDCERT');
      expect(find.textContaining('Abgerufen um '), findsOneWidget);

      app.server.directory = [];
      app.server.addToDirectory('SüdCert', list: revocationList(['7C:10']));
      await app.tap('ERNEUT ABRUFEN');

      expect(find.text('7C:10'), findsOneWidget);
    });

    testApp('keeps the result while the case is open', (app) async {
      app.server.addToDirectory('SüdCert');
      await atGate(app);
      await choose(app, 'SÜDCERT');

      await app.tap('ZURÜCK ZUM PULT');
      await app.tap(onCard);

      expect(find.text('Sperrliste von SüdCert'), findsOneWidget);
    });

    testApp('offers no choice once the case has closed', (app) async {
      app.server.addToDirectory('SüdCert');
      await atGate(app);
      await app.tap(fetch);

      await app.serverChanges(
        () => app.server.closeConnection('a', GateOutcome.expired),
      );

      expect(
        app.tester
            .widget<AppButton>(find.widgetWithText(AppButton, 'SÜDCERT'))
            .onPressed,
        isNull,
      );
    });

    testApp('fits its result into 480 pixels with large text', (app) async {
      app.server.addToDirectory('W' * 24, list: revocationList(['4A:01']));
      await inRound4(
        app,
        size: const Size(480, 768),
        textScale: 2,
        desk: () => app.server.gate = [
          GateSlot(connection: connectionCase('a')),
          const GateSlot(),
        ],
      );
      await app.tap('PFORTE (1)');
      await app.tap(onCard);

      // At this size the header fills the window; the case starts below it.
      await app.tester.scrollUntilVisible(
        find.text(fetch),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      await choose(app, 'W' * 24);
      await app.tester.ensureVisible(find.text('ERNEUT ABRUFEN'));
      await app.tester.pumpAndSettle();
      // A RenderFlex overflow would have failed the test.
    });

    testApp('says why the directory could not be fetched', (app) async {
      app.server.addToDirectory('SüdCert');
      await atGate(app);
      app.server.refuseNext = ApiErrorCode.actionNotPossible;

      await app.tap(fetch);
      expect(find.textContaining('Das geht gerade nicht'), findsOneWidget);
      await app.tapInDialog('NOCH EINMAL VERSUCHEN');

      expect(find.widgetWithText(AppButton, 'SÜDCERT'), findsOneWidget);
    });
  });
}

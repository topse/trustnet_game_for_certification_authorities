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

const card = 'shop.a.trustnet.game';

/// The name as the gate shows it, free to wrap after each dot.
const onCard = 'shop.\u200Ba.\u200Btrustnet.\u200Bgame';
const back = 'ZURÜCK ZUM PULT';
const check = 'SIGNATUR PRÜFEN';
const compute = 'PRÜFSUMME BERECHNEN';
const openSignature = 'SIGNATUR ÖFFNEN';
const close = 'SCHLIEßEN';
const trust = 'VERTRAUEN';
const reject = 'ABWEISEN';
const send = 'ABWEISUNG ABSENDEN';
const badSignature = 'SIGNATUR PASST NICHT ZUM ANGEGEBENEN AUSSTELLER';
const fits =
    'Die Signatur von shop.a.trustnet.game passt zum Schlüssel von '
    'SüdCert CA (mitgeschickt).';

void main() {
  setUpAll(loadFonts);
  late FakeFilePicker picker;
  setUp(() => picker = FakeFilePicker());

  /// An operational company at its desk with one connection request.
  Future<void> atGate(
    TestApp app, {
    ConnectionCase? connection,
    bool byHand = true,
  }) async {
    setWindow(app.tester, const Size(1000, 2400));
    await app.open('/');
    await app.enter('Firmenname', 'NordCert');
    await app.submit();
    await app.tap('WEITER');
    await app.serverChanges(() {
      app.server
        ..gate = [
          GateSlot(connection: connection ?? connectionCase('a')),
          const GateSlot(),
        ]
        ..checksByHand = byHand
        ..completeOnboarding('NordCert')
        ..game = status(GameState.round);
    });
    await app.tap('VERSTANDEN');
  }

  /// The button on the first certificate of the chain.
  Future<void> onLeaf(TestApp app, String label) async {
    final finder = find.text(label).first;
    await app.tester.ensureVisible(finder);
    await app.tester.pumpAndSettle();
    await app.tester.tap(finder);
    await app.tester.pumpAndSettle();
  }

  /// Checks the first certificate against the one sent along.
  Future<void> checkAgainstSent(TestApp app) async {
    await onLeaf(app, check);
    await app.tester.tap(
      find.descendant(
        of: find.byType(AppDialog),
        matching: find.text('SÜDCERT CA'),
      ),
    );
    await app.tester.pumpAndSettle();
  }

  List<bool> completed(TestApp app) => [
    for (final request in app.server.checksAsked) request.completed,
  ];

  AppButton button(TestApp app, String label) =>
      app.tester.widget(find.widgetWithText(AppButton, label).first);

  testApp('the gate shows a card with target and countdown', (app) async {
    await atGate(
      app,
      connection: connectionCase('a', remaining: const Duration(seconds: 62)),
    );

    expect(find.text('VERBINDUNGSANFRAGE'), findsOneWidget);
    expect(find.text(onCard), findsOneWidget);
    expect(find.text('01:02'), findsOneWidget);

    await app.tester.pump(const Duration(seconds: 3));

    expect(find.text('Letzte Minute').hitTestable(), findsOneWidget);
    expect(find.bySemanticsLabel('Letzte Minute: $card'), findsOneWidget);
  });

  testApp('a free place says what became of its last case', (app) async {
    await atGate(app);
    const stamps = {
      GateOutcome.trusted: 'VERTRAUT',
      GateOutcome.rejected: 'ABGEWIESEN',
      GateOutcome.expired: 'Frist abgelaufen',
    };

    for (final MapEntry(key: outcome, value: stamp) in stamps.entries) {
      await app.serverChanges(() {
        app.server
          ..gate = [GateSlot(connection: connectionCase('a')), const GateSlot()]
          ..closeConnection('a', outcome);
      });

      expect(find.text(stamp), findsOneWidget);
      expect(find.text(onCard), findsOneWidget);
    }
  });

  testApp('a new connection request is announced', (app) async {
    await atGate(app);

    await app.serverChanges(() {
      app.server.gate = [
        app.server.gate.first,
        GateSlot(connection: connectionCase('b')),
      ];
    });

    expect(
      find.text('Neue Verbindungsanfrage: shop.b.trustnet.game'),
      findsOneWidget,
    );
  });

  testApp('a host name wraps after a dot and is read as it is', (app) async {
    await atGate(app);
    final spoken = app.tester.getSemantics(find.text(onCard)).label;
    expect(spoken, contains(card));
    expect(spoken, isNot(contains('\u200B')));
    await app.serverChanges(
      () => app.server.closeConnection('a', GateOutcome.trusted),
    );
    expect(find.bySemanticsLabel(card), findsOneWidget);
  });

  test('the place to break a host name takes no room', () {
    double width(String text) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(fontFamily: 'Roboto', fontSize: 16),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      return painter.width;
    }

    expect(width(onCard), width(card));
  });

  testApp('a card opens the chain with holders and issuers', (app) async {
    await atGate(app);

    await app.tap(onCard);

    expect(
      find.text(
        'Dein Kunde will sich mit $card verbinden. Die Gegenseite legt vor:',
      ),
      findsOneWidget,
    );
    expect(find.text('Inhaber: $card'), findsOneWidget);
    expect(find.text('Aussteller: SüdCert CA'), findsOneWidget);
    expect(find.text('Inhaber: SüdCert CA'), findsOneWidget);
    expect(find.text('Aussteller: TrustNet Root'), findsOneWidget);

    await onLeaf(app, 'HERUNTERLADEN');
    expect(utf8.decode(picker.saved['$card.crt']!), contains(card));

    await onLeaf(app, 'EINSEHEN');
    expect(find.byType(AppDialog), findsOneWidget);
    await app.tap(close);
    expect(find.text(back), findsOneWidget);
  });

  testApp('the key is chosen from three groups', (app) async {
    app.server.addToDirectory('WestCert');
    await atGate(app);
    await app.tap(onCard);

    await onLeaf(app, check);

    expect(find.text('GEGEN WELCHES ZERTIFIKAT PRÜFEN?'), findsOneWidget);
    for (final group in [
      'AUS DEM VERZEICHNIS',
      'MITGESCHICKT',
      'DIESES ZERTIFIKAT SELBST',
    ]) {
      expect(find.text(group), findsOneWidget);
    }
    expect(find.text('TRUSTNET ROOT'), findsOneWidget);
    expect(find.text('WESTCERT CA'), findsOneWidget);
    expect(find.text('SÜDCERT CA'), findsOneWidget);
    expect(find.text('SHOP.A.TRUSTNET.GAME'), findsOneWidget);

    await app.tap('WESTCERT CA');
    expect(app.server.checksAsked.single.keyOrigin, KeyOrigin.directory);
  });

  for (final (first, second) in [
    (compute, openSignature),
    (openSignature, compute),
  ]) {
    testApp('by hand: $first before $second', (app) async {
      await atGate(app);
      await app.tap(onCard);

      await checkAgainstSent(app);
      expect(completed(app), [false]);
      expect(find.text(fits), findsNothing);

      await app.tap(first);
      expect(completed(app), [false]);
      expect(find.text('GLEICH'), findsNothing);

      await app.tap(second);
      expect(completed(app), [false, true]);
      expect(find.text('GLEICH'), findsOneWidget);

      await app.tap(close);
      expect(find.text(fits), findsOneWidget);
    });
  }

  testApp('closing the workbench early leaves no result', (app) async {
    await atGate(app);
    await app.tap(onCard);
    await checkAgainstSent(app);
    await app.tap(compute);

    await app.tap(close);

    expect(completed(app), [false]);
    expect(find.text('Noch nichts geprüft.'), findsOneWidget);
  });

  testApp('the focus stays in the workbench when a step is done', (app) async {
    await atGate(app);
    await app.tap(onCard);
    await checkAgainstSent(app);

    Future<void> press(LogicalKeyboardKey key) async {
      await app.tester.sendKeyEvent(key);
      await app.tester.pumpAndSettle();
    }

    bool focused(String label) =>
        Focus.of(app.tester.element(find.text(label))).hasPrimaryFocus;
    for (var i = 0; i < 10 && !focused(compute); i++) {
      await press(LogicalKeyboardKey.tab);
    }
    await press(LogicalKeyboardKey.enter);

    expect(find.text(compute), findsNothing);
    expect(focused(openSignature), isTrue);
    await press(LogicalKeyboardKey.enter);
    expect(focused(close), isTrue);
  });

  testApp('a value is shortened until clicked', (app) async {
    await atGate(app);
    await app.tap(onCard);
    await checkAgainstSent(app);
    await app.tap(compute);

    expect(find.text(digest), findsNothing);
    await app.tap('${digest.substring(0, 16)}…');
    expect(find.text(digest), findsOneWidget);
  });

  testApp('differences are marked below the characters', (app) async {
    app.server.steps = matchingSteps.copyWith(
      digestFromSignature: 'x${digest.substring(1)}',
      matches: false,
    );
    await atGate(app);
    await app.tap(onCard);
    await checkAgainstSent(app);
    await app.tap(compute);
    await app.tap(openSignature);

    expect(find.text('^   '), findsOneWidget);
    expect(find.text('VERSCHIEDEN'), findsOneWidget);
    // The list behind the workbench holds the same sentence.
    expect(
      find.descendant(
        of: find.byType(AppDialog),
        matching: find.textContaining(
          'passt nicht zum Schlüssel von SüdCert CA',
        ),
      ),
      findsOneWidget,
    );
  });

  testApp('a key that does not open the signature', (app) async {
    app.server.steps = const SignatureSteps(
      available: true,
      signature: 'aaaa',
      digestOfContent: digest,
      digestFromSignature: null,
      rawOpened: '0123456789abcdef0123456789abcdef',
      matches: false,
    );
    await atGate(app);
    await app.tap(onCard);
    await checkAgainstSent(app);

    await app.tap(openSignature);

    expect(find.text('0123456789abcdef…'), findsOneWidget);
    expect(find.text('kein lesbares Ergebnis'), findsOneWidget);
  });

  testApp('another method shows only the result', (app) async {
    app.server.steps = matchingSteps.copyWith(available: false);
    await atGate(app);
    await app.tap(onCard);

    await checkAgainstSent(app);

    expect(
      find.text('Für dieses Signaturverfahren gibt es keine Einzelschritte.'),
      findsOneWidget,
    );
    expect(find.text(compute), findsNothing);
    await app.tap(close);
    expect(find.text(fits), findsOneWidget);
  });

  testApp('a quick check puts the sentence into the list', (app) async {
    await atGate(app, byHand: false);
    await app.tap(onCard);

    await checkAgainstSent(app);

    expect(completed(app), [true]);
    expect(find.byType(AppDialog), findsNothing);
    expect(find.text(fits), findsOneWidget);

    await app.tap('SCHRITTE ZEIGEN');
    expect(completed(app), [true, false]);
    expect(find.text(compute), findsNothing);
    expect(find.text('GLEICH'), findsOneWidget);
  });

  testApp('the results of the partner are shown', (app) async {
    await atGate(app);
    await app.tap(onCard);

    await app.serverChanges(() {
      final connection = connectionCase('a');
      app.server.gate = [
        GateSlot(
          connection: connectionCase(
            'a',
            checks: [signatureCheck(connection, matches: false)],
          ),
        ),
        const GateSlot(),
      ];
    });

    expect(
      find.text(
        'Die Signatur von $card passt nicht zum Schlüssel von SüdCert CA '
        '(mitgeschickt).',
      ),
      findsOneWidget,
    );
  });

  testApp('trust is a verdict at once', (app) async {
    await atGate(app);
    await app.tap(onCard);
    expect(
      Focus.of(app.tester.element(find.text(trust))).hasPrimaryFocus,
      isFalse,
    );

    await app.tap(trust);

    expect(app.server.verdicts.single.decision, Decision.trust);
    expect(app.server.verdicts.single.reason, isNull);
    expect(find.text(back), findsNothing);
    expect(find.text('Hinweis: $card: Ihr habt vertraut.'), findsOneWidget);
    expect(find.text('VERTRAUT'), findsOneWidget);
  });

  testApp('a rejection needs a reason', (app) async {
    await atGate(app);
    await app.tap(onCard);

    await app.tap(reject);
    expect(button(app, send).onPressed, isNull);
    expect(find.text('Wähle zuerst einen Grund.'), findsOneWidget);
    expect(app.server.verdicts, isEmpty);

    await app.tap(badSignature);
    await app.tap(send);

    expect(app.server.verdicts.single.decision, Decision.reject);
    expect(app.server.verdicts.single.reason, RejectionReason.signature);
    expect(find.text('ABGEWIESEN'), findsOneWidget);
  });

  testApp('a chosen reason is kept when leaving the case', (app) async {
    await atGate(app);
    await app.tap(onCard);
    await app.tap(reject);
    await app.tap(badSignature);
    await app.tap(back);

    await app.tap(onCard);

    expect(button(app, send).onPressed, isNotNull);
  });

  testApp('a pause disables checks and verdicts and says why', (app) async {
    await atGate(app);
    await app.tap(onCard);

    await app.serverChanges(
      () => app.server.game = status(GameState.round, paused: true),
    );

    expect(find.textContaining('Die Runde ist pausiert.'), findsWidgets);
    for (final label in [check, trust, reject]) {
      expect(button(app, label).onPressed, isNull, reason: label);
    }
    // They only show what is already here.
    for (final label in ['EINSEHEN', 'HERUNTERLADEN']) {
      expect(button(app, label).onPressed, isNotNull, reason: label);
    }
  });

  group('a connection that closes while it is open says so', () {
    Future<void> closes(TestApp app, GateOutcome outcome, String why) async {
      await atGate(app);
      await app.tap(onCard);

      await app.serverChanges(() => app.server.closeConnection('a', outcome));

      expect(find.textContaining(why), findsOneWidget);
      expect(find.text('Inhaber: $card'), findsOneWidget);
      expect(button(app, trust).onPressed, isNull);
      expect(button(app, check).onPressed, isNull);
      await app.tap(back);
      expect(find.text(back), findsNothing);
    }

    testApp('when the partner trusted', (app) async {
      await closes(app, GateOutcome.trusted, 'Urteil angekommen: vertraut');
    });

    testApp('when the partner rejected', (app) async {
      await closes(app, GateOutcome.rejected, 'Urteil angekommen: abgewiesen');
    });

    testApp('when its deadline passes', (app) async {
      await closes(app, GateOutcome.expired, 'Die Frist ist abgelaufen');
    });
  });

  testApp('a refused verdict after leaving shows on the card', (app) async {
    await atGate(app);
    await app.tap(onCard);
    app.server.refuseNext = ApiErrorCode.actionNotPossible;
    app.server.hold = Completer<void>();
    await app.tap(trust);
    await app.tap(back);

    app.server.hold!.complete();
    app.server.hold = null;
    await app.tester.pumpAndSettle();

    expect(find.text('Nicht angenommen'), findsOneWidget);
  });

  testApp('the workbench reads downwards in a narrow window', (app) async {
    await atGate(app);
    setWindow(app.tester, const Size(800, 600), textScale: 2);
    await app.tester.pumpAndSettle();
    await app.tap('PFORTE (1)');
    await app.tap(onCard);

    await checkAgainstSent(app);
    await app.tap(compute);
    await app.tap(openSignature);

    // A RenderFlex overflow would have failed the test.
    expect(find.text('GLEICH'), findsOneWidget);
    expect(
      app.tester.getTopLeft(find.text('PRÜFSUMME DES INHALTS')).dy,
      lessThan(
        app.tester.getTopLeft(find.text('PRÜFSUMME AUS DER SIGNATUR')).dy,
      ),
    );
  });

  Finder inDialog(Finder finder) =>
      find.descendant(of: find.byType(AppDialog), matching: finder);
  final notOpen = find.textContaining('nicht mehr offen');
  const again = 'NOCH EINMAL VERSUCHEN';

  /// The server has closed the case and not told the browser yet.
  void closeQuietly(TestApp app) =>
      app.server.closeConnection('a', GateOutcome.expired);

  testApp('a check refused for a closed case says so', (app) async {
    await atGate(app, byHand: false);
    await app.tap(onCard);
    await onLeaf(app, check);
    app.server.refuseNext = ApiErrorCode.caseClosed;

    await app.tap('SÜDCERT CA');

    expect(notOpen, findsOneWidget);
    expect(find.textContaining('Lade die Seite neu'), findsNothing);
  });

  testApp('a case that closes before the workbench has its values', (
    app,
  ) async {
    await atGate(app);
    await app.tap(onCard);
    await onLeaf(app, check);
    closeQuietly(app);

    await app.tap('SÜDCERT CA');

    expect(inDialog(notOpen), findsOneWidget);
    expect(find.textContaining('Lade die Seite neu'), findsNothing);
    expect(find.text(again), findsNothing);
  });

  testApp('a result refused for a closed case offers no retry', (app) async {
    await atGate(app);
    await app.tap(onCard);
    await checkAgainstSent(app);
    await app.tap(compute);
    closeQuietly(app);

    await app.tap(openSignature);

    expect(inDialog(notOpen), findsOneWidget);
    expect(find.textContaining('Lade die Seite neu'), findsNothing);
    expect(find.text(again), findsNothing);
  });

  for (final (what, happens, said) in [
    ('the case closes', closeQuietly, 'nicht mehr offen'),
    (
      'the round pauses',
      (TestApp app) => app.server.game = status(GameState.round, paused: true),
      'Die Runde ist pausiert.',
    ),
  ]) {
    testApp('the key chooser says when $what', (app) async {
      await atGate(app);
      await app.tap(onCard);
      await onLeaf(app, check);

      await app.serverChanges(() => happens(app));

      expect(inDialog(find.textContaining(said)), findsOneWidget);
      expect(button(app, 'SÜDCERT CA').onPressed, isNull);
      expect(button(app, 'TRUSTNET ROOT').onPressed, isNull);
    });
  }

  testApp('a lost connection is forgotten once the server answers', (
    app,
  ) async {
    await atGate(app, byHand: false);
    await app.tap(onCard);
    await onLeaf(app, check);
    app.server.online = false;
    await app.tap('SÜDCERT CA');
    expect(find.textContaining('Keine Verbindung'), findsWidgets);

    app.server.online = true;
    await app.serverChanges(() {});

    expect(find.textContaining('Keine Verbindung'), findsNothing);
  });

  testApp('a refusal for a pause is forgotten when it ends', (app) async {
    await atGate(app, byHand: false);
    await app.tap(onCard);
    await onLeaf(app, check);
    app.server.refuseNext = ApiErrorCode.actionNotPossible;
    await app.tap('SÜDCERT CA');
    expect(find.textContaining('Fehler:'), findsOneWidget);

    await app.serverChanges(
      () => app.server.game = status(GameState.round, paused: true),
    );
    await app.serverChanges(() => app.server.game = status(GameState.round));

    expect(find.textContaining('Fehler:'), findsNothing);
  });

  for (final byHand in [true, false]) {
    testApp('a result is announced, by hand $byHand', (app) async {
      await atGate(app, byHand: byHand);
      await app.tap(onCard);
      await checkAgainstSent(app);
      if (byHand) {
        await app.tap(compute);
        await app.tap(openSignature);
        expect(
          app.tester.getSemantics(inDialog(find.text(fits))),
          isSemantics(isLiveRegion: true, label: fits),
        );
        await app.tap(close);
      }

      expect(
        app.tester.getSemantics(find.text(fits)),
        isSemantics(isLiveRegion: true, label: fits, isButton: false),
      );
    });
  }

  testApp('after the workbench the result is brought into view', (app) async {
    await atGate(app);
    setWindow(app.tester, const Size(1000, 500));
    await app.tester.pumpAndSettle();
    await app.tap(onCard);
    await checkAgainstSent(app);
    await app.tap(compute);
    await app.tap(openSignature);

    await app.tap(close);

    expect(
      app.tester.getBottomLeft(find.text(fits)).dy,
      lessThanOrEqualTo(500),
    );
  });

  testApp('the comparison comes into view after the second step', (app) async {
    await atGate(app);
    setWindow(app.tester, const Size(1000, 500));
    await app.tester.pumpAndSettle();
    await app.tap(onCard);
    await checkAgainstSent(app);
    await app.tap(compute);

    await app.tap(openSignature);

    for (final shown in [find.text('GLEICH'), inDialog(find.text(fits))]) {
      expect(app.tester.getBottomLeft(shown).dy, lessThanOrEqualTo(500));
      expect(app.tester.getTopLeft(shown).dy, greaterThanOrEqualTo(0));
    }
  });

  testApp('each key to choose is named with its origin', (app) async {
    await atGate(app);
    await app.tap(onCard);

    await onLeaf(app, check);

    for (final name in [
      'TrustNet Root (aus dem Verzeichnis)',
      'SüdCert CA (mitgeschickt)',
      '$card (das Zertifikat selbst)',
    ]) {
      expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
    }
  });

  testApp('one connection request by keyboard only', (app) async {
    await atGate(app);

    bool focused(Finder finder) =>
        Focus.of(app.tester.element(finder)).hasPrimaryFocus;
    Future<void> press(LogicalKeyboardKey key) async {
      await app.tester.sendKeyEvent(key);
      await app.tester.pumpAndSettle();
    }

    /// Tabs to the first match and activates it.
    Future<void> activate(String label) async {
      final finder = find.text(label).first;
      for (var i = 0; i < 40 && !focused(finder); i++) {
        await press(LogicalKeyboardKey.tab);
      }
      expect(focused(finder), isTrue, reason: label);
      await press(LogicalKeyboardKey.enter);
    }

    await activate(onCard);
    await activate(check);
    await activate('SÜDCERT CA');
    await activate(compute);
    await activate(openSignature);
    await activate(close);
    expect(find.text(fits), findsOneWidget);
    await activate(reject);
    await activate(badSignature);
    await activate(send);

    expect(app.server.verdicts.single.reason, RejectionReason.signature);
  });
}

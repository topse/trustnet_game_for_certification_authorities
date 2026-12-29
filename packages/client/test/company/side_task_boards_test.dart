import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';

const _card = 'Sonderauftrag: Schlüsselwahl · +10 Punkte';

void main() {
  setUpAll(loadFonts);

  /// A founded, operational company at its desk in a running round.
  Future<void> atDesk(
    TestApp app, {
    SideTaskView? task,
    Size size = const Size(1024, 768),
  }) async {
    setWindow(app.tester, size);
    app.server.sideTask = task;
    await app.open('/');
    await app.enter('Firmenname', 'NordCert');
    await app.submit();
    await app.tap('WEITER');
    await app.serverChanges(() {
      app.server
        ..completeOnboarding('NordCert')
        ..game = status(GameState.round);
    });
  }

  Future<void> choose(TestApp app, int row, String option) async {
    final control = find.byKey(ValueKey('choice $row'));
    await app.tester.ensureVisible(control);
    await app.tester.pumpAndSettle();
    await app.tester.tap(control);
    await app.tester.pumpAndSettle();
    await app.tester.tap(find.widgetWithText(MenuItemButton, option));
    await app.tester.pumpAndSettle();
  }

  Finder chosen(int row, String option) => find.descendant(
    of: find.byKey(ValueKey('choice $row')),
    matching: find.text(option),
  );

  Future<void> press(TestApp app, LogicalKeyboardKey key) async {
    await app.tester.sendKeyEvent(key);
    await app.tester.pumpAndSettle();
  }

  const private = 'privater Schlüssel';
  const public = 'öffentlicher Schlüssel';
  const options = [
    private,
    public,
    'privater Schlüssel von Müller GmbH',
    'öffentlicher Schlüssel von Müller GmbH',
    'öffentlicher Schlüssel der TrustNet Root',
  ];

  /// The key match as the server draws it: more keys than fit side by side.
  SideTaskView keys({List<int?> answer = const [null, null]}) => sideTaskView(
    board: const ChoiceBoard(
      rows: ['ein Zertifikat signieren', 'eine Signatur prüfen'],
      options: options,
    ),
    answer: answer,
  );

  testApp('a choice is shown while it is on its way', (app) async {
    await atDesk(app, task: keys());
    await app.tap(_card);
    app.server.hold = Completer<void>();

    await choose(app, 0, public);

    expect(chosen(0, public), findsOneWidget);
    app.server.hold!.complete();
    app.server.hold = null;
    await app.tester.pumpAndSettle();
    expect(chosen(0, public), findsOneWidget);
  });

  testApp('a choice that fails is taken back and explained until it can be '
      'sent again', (app) async {
    await atDesk(app, task: keys());
    await app.tap(_card);
    app.server.online = false;

    await choose(app, 0, public);

    expect(chosen(0, public), findsNothing);
    expect(find.textContaining('Keine Verbindung'), findsWidgets);
    await app.serverChanges(() => app.server.online = true);
    expect(find.textContaining('Keine Verbindung'), findsNothing);
  });

  testApp('a partner\'s choice appears beside the own one', (app) async {
    await atDesk(app, task: keys());
    await app.tap(_card);
    await choose(app, 0, public);

    await app.serverChanges(
      () => app.server.sideTask = app.server.sideTask!.copyWith(answer: [1, 0]),
    );

    expect(chosen(0, public), findsOneWidget);
    expect(chosen(1, private), findsOneWidget);
  });

  testApp('says so when the answer changed before it arrived', (app) async {
    await atDesk(app, task: keys(answer: const [0, 1]));
    await app.tap(_card);
    // The partner changes a row; this device has not heard of it yet.
    app.server.sideTask = app.server.sideTask!.copyWith(answer: [1, 1]);

    await app.tap('ABGEBEN');

    expect(find.textContaining('Der Stand hat sich geändert'), findsOneWidget);
    expect(chosen(0, public), findsOneWidget);
  });

  testApp('a menu is used by keyboard, and Escape only closes it', (app) async {
    await atDesk(app, task: keys());
    await app.tap(_card);
    await app.tester.tap(find.byKey(const ValueKey('choice 0')));
    await app.tester.pumpAndSettle();

    await press(app, LogicalKeyboardKey.escape);

    expect(find.byType(MenuItemButton), findsNothing);
    expect(find.byKey(const ValueKey('choice 0')), findsOneWidget);
    await press(app, LogicalKeyboardKey.enter);
    await press(app, LogicalKeyboardKey.arrowDown);
    await press(app, LogicalKeyboardKey.enter);
    expect(app.server.sideTaskChoices.single.choice, 1);
  });

  testApp('five keys and handing in fit the window, with the time left', (
    app,
  ) async {
    const size = Size(1024, 768);
    await atDesk(
      app,
      task: sideTaskView(
        board: const ChoiceBoard(
          rows: [
            'ein Kundenzertifikat signieren',
            'die Signatur eines Kundenzertifikats prüfen',
            'die Sperrliste der Firma signieren',
            'einen Antrag (CSR) signieren',
            'die Signatur eines Antrags prüfen',
          ],
          options: options,
        ),
        answer: const [null, null, null, null, null],
      ),
      size: size,
    );
    await app.tap(_card);

    await app.tester.ensureVisible(find.text('ABGEBEN'));
    await app.tester.pumpAndSettle();

    expect(
      app.tester.getRect(find.byKey(const ValueKey('choice 0'))).top,
      greaterThanOrEqualTo(0),
    );
    // In the head of the task and next to the button.
    expect(find.text('04:00'), findsNWidgets(2));
  });

  testApp('leaving a window never gives a later task the focus', (app) async {
    await atDesk(app, task: keys());
    await app.tap(_card);
    await app.serverChanges(() => app.server.sideTask = null);
    await app.tap('ZURÜCK ZUM PULT');

    await app.serverChanges(() => app.server.sideTask = sideTaskView());
    await press(app, LogicalKeyboardKey.enter);

    expect(find.text('ABGEBEN'), findsNothing);
  });

  SideTaskView assembly({List<int?> answer = const [null, null, null]}) =>
      sideTaskView(
        kind: SideTaskKind.certAssembly,
        board: const ChoiceBoard(
          rows: ['Seriennummer', 'Gültigkeit', 'Name'],
          options: ['aus dem Antrag', 'vom Aussteller'],
        ),
        answer: answer,
      );

  testApp(
    'cards are assembled by click, and the keyboard goes on to the next',
    (app) async {
      await atDesk(app, task: assembly());
      await app.tap(_card);

      await app.tap('SERIENNUMMER');
      await app.tap('HIERHER: VOM AUSSTELLER');
      // The next card has the focus.
      await press(app, LogicalKeyboardKey.enter);
      await app.tap('HIERHER: AUS DEM ANTRAG');

      expect(app.server.sideTaskChoices.map((c) => (c.row, c.choice)), [
        (0, 1),
        (1, 0),
      ]);
    },
  );

  SideTaskView chain() => sideTaskView(
    kind: SideTaskKind.chainPuzzle,
    board: ChainBoard(
      certificate: certificate('shop.x', isCa: false, issuer: 'SüdCert CA'),
      cards: [certificate('SüdCert CA'), certificate('TrustNet Root')],
    ),
  );

  testApp('a chain is laid by click and a signature checked', (app) async {
    await atDesk(app, task: chain(), size: const Size(1024, 1600));
    await app.tap(_card);

    await app.tester.tap(find.text('WÄHLEN').first);
    await app.tester.pumpAndSettle();
    await app.tester.tap(find.text('KARTE HIER ABLEGEN').first);
    await app.tester.pumpAndSettle();
    // The other card has the focus.
    await press(app, LogicalKeyboardKey.enter);
    await app.tester.tap(find.text('KARTE HIER ABLEGEN').last);
    await app.tester.pumpAndSettle();

    expect(app.server.sideTaskChoices.map((c) => (c.row, c.choice)), [
      (0, 0),
      (1, 1),
    ]);

    await app.serverChanges(
      () => app.server.game = status(GameState.round, paused: true),
    );
    await app.tester.tap(find.text('SIGNATUR PRÜFEN').first);
    await app.tester.pumpAndSettle();
    await app.tapInDialog('SÜDCERT CA (FP:SÜDCE)');

    expect(app.server.sideTaskChecks, hasLength(1));
    expect(find.textContaining('passt zum Schlüssel'), findsOneWidget);
  });

  testApp('the settlement shows the side task with its points once', (
    app,
  ) async {
    await atDesk(app);
    await app.serverChanges(() {
      app.server
        ..game = status(GameState.settlement)
        ..settlements = [
          roundSettlement(1).copyWith(
            sideTask: sideTaskView(
              state: SideTaskState.notSolved,
              answer: const [0, 0],
              resolution: keyResolution,
            ),
          ),
        ];
    });

    expect(
      find.text('Sonderauftrag „Schlüsselwahl“: nicht gelöst · Punkte: 0'),
      findsOneWidget,
    );
    await app.tap('AUFLÖSUNG ZEIGEN');

    expect(find.text('Eure Antwort: $private'), findsNWidgets(2));
    expect(find.text('Richtig ist: $public'), findsOneWidget);
    expect(find.text('FALSCH'), findsOneWidget);
  });

  testApp('a held company may still publish its revocation list', (app) async {
    app.server.canPublishRevocationList = true;
    await atDesk(app);

    await app.serverChanges(() => app.server.held.add('NordCert'));

    expect(
      find.textContaining('Die Sperrliste könnt ihr weiterhin'),
      findsOneWidget,
    );
    await app.tap('SPERRLISTE VERÖFFENTLICHEN');
    expect(find.textContaining('angehalten'), findsNothing);
  });

  testApp('the next hint can be bought only after a moment', (app) async {
    app.server.counter = [
      CounterSlot(
        request: requestCase(
          'a',
          'Müller GmbH',
          hints: const Hints(texts: [], nextPrice: 2),
        ),
      ),
      const CounterSlot(),
    ];
    await atDesk(app, size: const Size(1024, 1600));
    await app.tap('Müller GmbH · TLS-Server');
    await app.tap('HINWEIS (KOSTET 2 PUNKTE)');

    await app.tap('HINWEIS (KOSTET 2 PUNKTE)');
    expect(app.server.boughtHints, hasLength(1));
    await app.tester.pump(const Duration(milliseconds: 500));
    await app.tap('HINWEIS (KOSTET 2 PUNKTE)');

    expect(app.server.boughtHints, hasLength(2));
  });
}

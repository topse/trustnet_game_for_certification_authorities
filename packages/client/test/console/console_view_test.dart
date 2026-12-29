import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';

const passwordField = 'Kennwort';
const searchAgain = 'ADRESSEN NEU SUCHEN';

void main() {
  setUpAll(loadFonts);

  Future<void> signedIn(TestApp app) async {
    setWindow(app.tester, const Size(1000, 1400));
    await app.open('/leitstand');
    await app.enter(passwordField, password);
    await app.submit();
  }

  void inState(
    TestApp app,
    GameState state,
    List<GameAction> actions, {
    int number = 1,
    bool paused = false,
  }) {
    app.server
      ..game = status(state, number: number, paused: paused)
      ..possibleActions = actions;
  }

  AppButton button(TestApp app, String caption) => app.tester.widget(
    find.ancestor(of: find.text(caption), matching: find.byType(AppButton)),
  );

  List<String> buttons(TestApp app) => [
    for (final button in app.tester.widgetList<AppButton>(
      find.descendant(
        of: find.byKey(const ValueKey('actions')),
        matching: find.byType(AppButton),
      ),
    ))
      button.label,
  ];

  testApp('the facilitator chooses the difficulty', (app) async {
    await signedIn(app);
    expect(button(app, 'NORMAL').selected, isTrue);
    expect(find.textContaining('Die Stufe bestimmt'), findsOneWidget);

    await app.tap('SCHWER');

    expect(app.server.settings.difficulty, Difficulty.hard);
    expect(button(app, 'SCHWER').selected, isTrue);
  });

  testApp('the difficulty is fixed during a round', (app) async {
    app.server.game = status(GameState.round);
    await signedIn(app);

    for (final level in ['LEICHT', 'NORMAL', 'SCHWER']) {
      expect(button(app, level).onPressed, isNull, reason: level);
    }
    expect(
      find.text(
        'Während einer Runde lassen sich die Einstellungen nicht ändern.',
      ),
      findsOneWidget,
    );
  });

  testApp('a refused difficulty is explained next to it', (app) async {
    await signedIn(app);
    app.server.refuseNext = ApiErrorCode.actionNotPossible;

    await app.tap('SCHWER');

    expect(find.textContaining('Das geht gerade nicht mehr'), findsOneWidget);
  });

  testApp('a wrong password is explained and kept', (app) async {
    await app.open('/leitstand');

    await app.enter(passwordField, 'falsch');
    await app.submit();

    expect(find.textContaining('Das Kennwort stimmt nicht'), findsOneWidget);
    expect(app.entered(passwordField), 'falsch');
    expect(find.text('LOBBY'), findsNothing);
  });

  testApp('the password opens the console, with the keyboard alone', (
    app,
  ) async {
    await app.open('/leitstand');

    app.tester.testTextInput.enterText(password);
    await app.submit();

    expect(find.text('Zustand: Lobby'), findsOneWidget);
  });

  testApp('stays signed in after a restart of the app', (app) async {
    await signedIn(app);

    await app.open('/leitstand');

    expect(find.text('Zustand: Lobby'), findsOneWidget);
  });

  testApp('a restarted server asks for the password again', (app) async {
    await signedIn(app);

    await app.serverChanges(app.server.restart);

    expect(app.field(passwordField), findsOneWidget);
    expect(find.textContaining('Melde dich neu an'), findsOneWidget);
  });

  testApp('offers the actions of each state in the server\'s order', (
    app,
  ) async {
    await signedIn(app);
    // What the settlement proposes.
    app.server.consoleSettlement = const ConsoleSettlement(
      step: SettlementStep.damage,
      outage: false,
      trustAfterOutage: 30,
      attacks: [],
      selectedAttack: null,
      nextRounds: [],
      proposedRound: 2,
    );
    final cases = [
      (
        GameState.lobby,
        [GameAction.openTutorial, GameAction.skipTutorial],
        ['Tutorial freigeben', 'Tutorial überspringen'],
      ),
      (
        GameState.tutorial,
        [GameAction.prepareRounds],
        ['Spielphase vorbereiten'],
      ),
      (GameState.ready, [GameAction.startRound], ['Runde 1 starten']),
      (
        GameState.round,
        [GameAction.pauseRound, GameAction.extendRound, GameAction.endRound],
        ['Pausieren', '+2 Minuten', 'Runde beenden'],
      ),
      (
        GameState.settlement,
        [GameAction.startNextRound, GameAction.repeatRound, GameAction.endGame],
        ['Nächste Runde: 2', 'Runde wiederholen', 'Spiel beenden'],
      ),
      (GameState.ended, <GameAction>[], <String>[]),
    ];

    for (final (state, actions, captions) in cases) {
      await app.serverChanges(() => inState(app, state, actions));

      expect(buttons(app), captions, reason: '$state');
    }
  });

  testApp('an action is sent and the answer shown', (app) async {
    await signedIn(app);

    inState(app, GameState.tutorial, [GameAction.prepareRounds]);
    await app.tap('TUTORIAL FREIGEBEN');

    expect(app.server.actions, [GameAction.openTutorial]);
    expect(find.text('Zustand: Tutorial'), findsOneWidget);
  });

  testApp('shows the remaining time of a round', (app) async {
    await signedIn(app);
    await app.serverChanges(
      () => inState(app, GameState.round, [GameAction.pauseRound]),
    );

    await app.tester.pump(const Duration(seconds: 2));

    expect(find.text('11:58'), findsOneWidget);
    expect(find.text('Runde 1: Kette und Vertrauensanker'), findsOneWidget);
  });

  final confirmed = {
    GameAction.endRound: (
      'RUNDE BEENDEN',
      'Die laufende Runde endet sofort und geht in die Abrechnung. Die '
          'Restzeit verfällt.',
    ),
    GameAction.repeatRound: (
      'RUNDE WIEDERHOLEN',
      'Runde 1 startet sofort noch einmal von vorn. Punkte und Schaden aus dem '
          'ersten Durchlauf bleiben bestehen.',
    ),
    GameAction.endGame: (
      'SPIEL BEENDEN',
      'Das Spiel endet mit dem Endstand. Danach lässt sich keine Runde mehr '
          'starten.',
    ),
  };
  for (final MapEntry(key: action, value: (caption, consequence))
      in confirmed.entries) {
    testApp('${action.name} needs a confirmation', (app) async {
      await signedIn(app);
      await app.serverChanges(
        () => inState(app, GameState.settlement, [action]),
      );

      await app.tap(caption);
      expect(find.text(consequence), findsOneWidget);
      await app.tap('ABBRECHEN');
      expect(app.server.actions, isEmpty);
      expect(find.text(consequence), findsNothing);

      await app.tap(caption);
      // The dialog's button carries the same caption and lies on top.
      await app.tester.tap(find.text(caption).last);
      await app.tester.pumpAndSettle();
      expect(app.server.actions, [action]);
    });
  }

  testApp('a refused action says why and shows the current state', (app) async {
    await signedIn(app);

    inState(app, GameState.tutorial, [GameAction.prepareRounds]);
    app.server.refuseNext = ApiErrorCode.actionNotPossible;
    await app.tap('TUTORIAL ÜBERSPRINGEN');

    expect(find.textContaining('geht gerade nicht mehr'), findsOneWidget);
    expect(find.text('Zustand: Tutorial'), findsOneWidget);
  });

  testApp('opens the projection in its own window', (app) async {
    await signedIn(app);

    await app.tap('PROJEKTION ÖFFNEN');

    expect(app.browser.projectionWindows, 1);
    expect(find.text(addresses.first), findsOneWidget);
    expect(find.text('Welche Adresse zeigt die Projektion?'), findsNothing);
  });

  testApp('lets choose among several addresses', (app) async {
    app.server.gameAddresses = addresses;
    await signedIn(app);

    await app.tap(addresses.last.toUpperCase());

    expect(app.server.selectedAddress, addresses.last);
    final chosen = app.tester.widget<AppButton>(
      find.ancestor(
        of: find.text(addresses.last.toUpperCase()),
        matching: find.byType(AppButton),
      ),
    );
    expect(chosen.icon, Icons.check);
  });

  testApp('lists the companies', (app) async {
    app.server
      ..addCompany('NordCert', operational: true)
      ..addCompany('HanseKey');
    await signedIn(app);

    expect(find.text('NORDCERT'), findsOneWidget);
    expect(find.text('betriebsbereit'), findsOneWidget);
    expect(find.text('HANSEKEY'), findsOneWidget);
    expect(find.text('noch in der Betriebsaufnahme'), findsOneWidget);
  });

  testApp('says at which step of the tutorial a company is', (app) async {
    app.server
      ..addCompany('NordCert', operational: true)
      ..addCompany('HanseKey')
      ..consoleSteps['HanseKey'] = TutorialStep.subCaRequest;
    await signedIn(app);

    expect(find.text('Schritt 0.4'), findsOneWidget);
    expect(find.text('betriebsbereit'), findsOneWidget);
    expect(find.text('noch in der Betriebsaufnahme'), findsNothing);
  });

  testApp('a lost connection keeps the page and says so', (app) async {
    await signedIn(app);

    app.server
      ..online = false
      ..channelsWork = false
      ..dropChannels();
    await app.tester.pumpAndSettle();

    expect(find.textContaining('Keine Verbindung zum Server'), findsOneWidget);
    expect(find.text('Zustand: Lobby'), findsOneWidget);
  });

  testApp('names the version and the licences', (app) async {
    PackageInfo.setMockInitialValues(
      appName: 'TrustNet',
      packageName: 'trustnet_client',
      version: '1.2.3',
      buildNumber: '1',
      buildSignature: '',
    );
    await signedIn(app);

    await app.tap('INFO');
    expect(find.text('TrustNet, Version 1.2.3'), findsOneWidget);

    await app.tap('LIZENZEN');
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testApp('fits a narrow window with large text', (app) async {
    setWindow(app.tester, const Size(800, 600), textScale: 2);
    app.server
      ..gameAddresses = addresses
      ..addCompany('W' * 24);
    await app.open('/leitstand');
    await app.enter(passwordField, password);
    await app.submit();
    await app.serverChanges(
      () => inState(app, GameState.round, [
        GameAction.pauseRound,
        GameAction.extendRound,
        GameAction.endRound,
      ]),
    );
    await app.tap('RUNDE BEENDEN');
    await app.tap('ABBRECHEN');
    await app.tap('INFO');
  });

  testApp('a second click right after a step does nothing', (app) async {
    await signedIn(app);
    inState(app, GameState.tutorial, [GameAction.prepareRounds]);
    await app.tap('TUTORIAL FREIGEBEN');

    await app.tap('SPIELPHASE VORBEREITEN');
    expect(app.server.actions, [GameAction.openTutorial]);

    await app.tester.pump(const Duration(milliseconds: 500));
    await app.tap('SPIELPHASE VORBEREITEN');
    expect(app.server.actions, [
      GameAction.openTutorial,
      GameAction.prepareRounds,
    ]);
  });

  testApp('a step keeps the keyboard focus while it is disabled', (app) async {
    await signedIn(app);
    await app.serverChanges(
      () => inState(app, GameState.round, [GameAction.extendRound]),
    );
    Future<void> press(LogicalKeyboardKey key) async {
      await app.tester.sendKeyEvent(key);
      await app.tester.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.tab);
    await press(LogicalKeyboardKey.enter);
    await press(LogicalKeyboardKey.enter);
    expect(app.server.actions, [GameAction.extendRound]);

    await app.tester.pump(const Duration(milliseconds: 500));
    await press(LogicalKeyboardKey.enter);
    expect(app.server.actions, hasLength(2));
  });

  testApp('the controls stay at the top while the rest scrolls', (app) async {
    await signedIn(app);
    setWindow(app.tester, const Size(800, 600));
    await app.serverChanges(() {
      inState(app, GameState.round, [GameAction.pauseRound]);
      for (var i = 0; i < 20; i++) {
        app.server.addCompany('Firma $i');
      }
    });
    final state = app.tester.getTopLeft(find.text('Zustand: Runde'));

    await app.tester.ensureVisible(find.text('INFO'));
    await app.tester.pumpAndSettle();

    expect(find.text('INFO').hitTestable(), findsOneWidget);
    expect(app.tester.getTopLeft(find.text('Zustand: Runde')), state);
    expect(find.text('PAUSIEREN').hitTestable(), findsOneWidget);
    expect(find.text('12:00').hitTestable(), findsOneWidget);
  });

  testApp('everything is reachable when the controls alone don\'t fit', (
    app,
  ) async {
    await signedIn(app);
    setWindow(app.tester, const Size(800, 600), textScale: 2);
    await app.serverChanges(() {
      inState(app, GameState.round, [
        GameAction.pauseRound,
        GameAction.extendRound,
        GameAction.endRound,
      ]);
      app.server.addCompany('NordCert');
    });
    app.server
      ..online = false
      ..channelsWork = false
      ..dropChannels();
    await app.tester.pumpAndSettle();

    for (final text in ['RUNDE BEENDEN', 'PROJEKTION ÖFFNEN', 'INFO']) {
      await app.tester.ensureVisible(find.text(text));
      await app.tester.pumpAndSettle();
      expect(find.text(text).hitTestable(), findsOneWidget, reason: text);
    }
  });

  testApp('the dialogs are windows of the game', (app) async {
    await signedIn(app);
    await app.serverChanges(
      () => inState(app, GameState.round, [GameAction.endRound]),
    );
    Finder titled(String title) => find.byWidgetPredicate(
      (widget) => widget is AppWindow && widget.title == title,
    );

    await app.tap('RUNDE BEENDEN');
    expect(titled('Runde beenden'), findsOneWidget);
    await app.tap('ABBRECHEN');

    await app.tap('INFO');
    expect(titled('Info'), findsOneWidget);
  });

  testApp('an open confirmation closes when the session ends', (app) async {
    await signedIn(app);
    await app.serverChanges(
      () => inState(app, GameState.round, [GameAction.endRound]),
    );
    await app.tap('RUNDE BEENDEN');

    await app.serverChanges(app.server.restart);

    expect(find.text('ABBRECHEN'), findsNothing);
    expect(app.field(passwordField), findsOneWidget);
  });

  testApp('uses the sign-in another tab has stored meanwhile', (app) async {
    await signedIn(app);

    app.server
      ..restart()
      ..consoleTokens.add('other-tab');
    await SharedPreferencesAsync().setString('consoleToken', 'other-tab');
    await app.serverChanges(() {});

    expect(find.text('Zustand: Lobby'), findsOneWidget);
    expect(
      await SharedPreferencesAsync().getString('consoleToken'),
      'other-tab',
    );
  });

  testApp('a connection failure disappears once the server answers', (
    app,
  ) async {
    await signedIn(app);
    app.server.online = false;
    await app.tap('TUTORIAL FREIGEBEN');
    expect(find.textContaining('Keine Verbindung'), findsOneWidget);

    await app.serverChanges(() => app.server.online = true);

    expect(find.textContaining('Keine Verbindung'), findsNothing);
  });

  testApp('a refused address is explained next to the addresses', (app) async {
    app.server.gameAddresses = addresses;
    await signedIn(app);

    app.server.refuseNext = ApiErrorCode.unknownAddress;
    await app.tap(addresses.last.toUpperCase());

    expect(
      find.descendant(
        of: find.byWidgetPredicate(
          (widget) => widget is AppWindow && widget.title == 'Projektion',
        ),
        matching: find.textContaining('nicht erreichbar'),
      ),
      findsOneWidget,
    );
  });

  testApp('the addresses are disabled while a request is on its way', (
    app,
  ) async {
    app.server.gameAddresses = addresses;
    await signedIn(app);
    final answer = app.server.hold = Completer<void>();

    await app.tap(addresses.last.toUpperCase());

    for (final caption in [addresses.first.toUpperCase(), searchAgain]) {
      expect(button(app, caption).onPressed, isNull, reason: caption);
    }
    answer.complete();
    await app.tester.pumpAndSettle();
  });

  testApp('looks for the addresses again', (app) async {
    await signedIn(app);
    app.server.addressesInNetwork = addresses;

    await app.tap(searchAgain);

    expect(find.text(addresses.last.toUpperCase()), findsOneWidget);
    expect(find.textContaining('kein Netzwerk'), findsNothing);
  });

  testApp('says that pupils can\'t join without a network', (app) async {
    app.server
      ..gameAddresses = ['http://localhost:4211']
      ..selectedAddress = 'http://localhost:4211';
    await signedIn(app);

    expect(
      find.textContaining(
        'Es wurde kein Netzwerk gefunden, die Lernenden können deshalb nicht '
        'beitreten.',
      ),
      findsOneWidget,
    );
  });

  testApp('works with the keyboard', (app) async {
    await signedIn(app);

    await app.tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await app.tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await app.tester.pumpAndSettle();

    expect(app.server.actions, [GameAction.openTutorial]);
  });

  group('settlement', () {
    const choices = [
      AttackChoice(id: 'k2', name: 'Fremde Root', wrong: 3, verdicts: 5),
      AttackChoice(id: 'z4', name: 'Falscher Zweck', wrong: 1, verdicts: 4),
    ];

    Future<void> inSettlement(TestApp app, {bool outage = false}) async {
      await signedIn(app);
      await app.serverChanges(() {
        inState(app, GameState.settlement, [
          GameAction.showNextStep,
          if (outage) GameAction.continueAfterOutage,
          GameAction.repeatRound,
          GameAction.endGame,
        ]);
        app.server
          ..trust = outage ? 0 : 64
          ..consoleSettlement = ConsoleSettlement(
            step: SettlementStep.damage,
            outage: outage,
            trustAfterOutage: 30,
            attacks: choices,
            selectedAttack: 'k2',
            nextRounds: const [
              RoundChoice(number: 1, topic: 'Kette', played: true),
              RoundChoice(number: 2, topic: 'Namen', played: false),
            ],
            proposedRound: 2,
          );
      });
    }

    testApp('the facilitator switches the projection', (app) async {
      await inSettlement(app);

      await app.tap('PROJEKTION: NÄCHSTER SCHRITT');

      expect(app.server.actions, [GameAction.showNextStep]);
      expect(app.server.shownSteps, [SettlementStep.damage]);
      expect(find.text('Netzvertrauen: 64'), findsOneWidget);
    });

    testApp('a step another console has taken already is no error', (
      app,
    ) async {
      await inSettlement(app);
      app.server
        ..consoleSettlement = app.server.consoleSettlement!.copyWith(
          step: SettlementStep.ranking,
        )
        ..refuseNext = ApiErrorCode.actionNotPossible;

      await app.tap('PROJEKTION: NÄCHSTER SCHRITT');

      expect(find.text('Die Projektion zeigt: die Rangliste'), findsOneWidget);
      expect(find.textContaining('Das geht gerade nicht'), findsNothing);
    });

    testApp('the attack of the round can be chosen', (app) async {
      await inSettlement(app);

      await app.tap('FALSCHER ZWECK: 1 VON 4 FALSCH');

      expect(app.server.selectedAttacks, ['z4']);
      expect(button(app, 'FALSCHER ZWECK: 1 VON 4 FALSCH').selected, isTrue);
    });

    testApp('an outage is explained and can be gone past', (app) async {
      await inSettlement(app, outage: true);

      expect(find.textContaining('Netzausfall:'), findsOneWidget);
      await app.tap('RUNDE WIEDERHOLEN');
      expect(find.textContaining('wie vor dieser Runde'), findsNWidgets(1));
      await app.tapInDialog('ABBRECHEN');
      await app.tap('FORTSETZEN MIT 30');

      expect(app.server.actions, [GameAction.continueAfterOutage]);
    });
  });

  group('overview', () {
    Future<void> running(TestApp app, {Size? size}) async {
      app.server
        ..addCompany('NordCert', operational: true)
        ..consoleStats['NordCert'] = const ConsoleStats(
          counter: DeskTally(right: 3, wrong: 1, expired: 0, open: 2),
          gate: DeskTally(right: 2, wrong: 0, expired: 1, open: 1),
          points: 37,
          since: Duration(minutes: 2, seconds: 50),
        );
      await signedIn(app);
      if (size != null) setWindow(app.tester, size);
      await app.serverChanges(() {
        inState(app, GameState.round, [GameAction.pauseRound]);
        app.server
          ..trust = 90
          ..runningDamage = 12;
      });
    }

    const idle = 'Lange ohne Urteil';

    testApp('shows each company\'s round', (app) async {
      await running(app);

      expect(
        find.text('richtig 3 · falsch 1 · abgelaufen 0 · offen 2'),
        findsOneWidget,
      );
      expect(find.text('37'), findsOneWidget);
      expect(
        find.text('In dieser Runde aufgelaufener Schaden: 12'),
        findsOneWidget,
      );
    });

    testApp('highlights a company after three minutes without a verdict', (
      app,
    ) async {
      await running(app);
      expect(find.text('vor 02:50'), findsOneWidget);
      expect(find.text(idle), findsNothing);

      await app.tester.pump(const Duration(seconds: 10));

      expect(find.text('vor 03:00'), findsOneWidget);
      expect(find.text(idle), findsOneWidget);
    });

    testApp('lists the companies one below the other when narrow', (app) async {
      await running(app, size: const Size(480, 800));

      expect(find.byType(Table), findsNothing);
      expect(find.text('Zuletzt aktiv'), findsOneWidget);
      expect(app.tester.takeException(), isNull);
    });
  });
}

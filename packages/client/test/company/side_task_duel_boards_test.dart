import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/sidetask/boards/board_parts.dart';
import 'package:trustnet_client/theme/theme.dart';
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
    Size size = const Size(1024, 1600),
    double textScale = 1,
  }) async {
    setWindow(app.tester, size, textScale: textScale);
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

  Future<void> press(TestApp app, Finder finder) async {
    await app.tester.ensureVisible(finder);
    await app.tester.pumpAndSettle();
    await app.tester.tap(finder);
    await app.tester.pumpAndSettle();
  }

  const signed = '9f3a41c708de55b29f3a41c708de55b2';
  const other = '11112222333344445555666677778888';
  const signedShown = '9f3a 41c7 08de 55b2\n9f3a 41c7 08de 55b2';

  SideTaskView original() => sideTaskView(
    kind: SideTaskKind.findOriginal,
    board: const OriginalBoard(
      issuer: 'SüdCert CA',
      signature: '6b02e19c7f4a11226b02e19c7f4a1122',
      contents: [
        SignedContent(
          fields: [ContentField(label: 'CA', value: 'Nein')],
        ),
        SignedContent(
          fields: [ContentField(label: 'CA', value: 'Ja')],
        ),
        SignedContent(
          fields: [ContentField(label: 'CA', value: 'Nein')],
        ),
      ],
    ),
    answer: const [null],
  );

  testApp('checksums are computed, stay, and the signed content is chosen', (
    app,
  ) async {
    app.server
      ..checksums = {null: signed, 0: signed, 1: other}
      ..sideTaskResolution = const SideTaskResolution(
        points: 10,
        solution: [0],
        notes: [null],
        explanation: 'Nur der erste Inhalt passt.',
      );
    await atDesk(app, task: original());
    await app.tap(_card);

    await app.tap('SIGNATUR ÖFFNEN');
    await press(app, find.text('PRÜFSUMME BERECHNEN').first);
    await app.tap('ZURÜCK ZUM PULT');
    await app.tap(_card);

    expect(app.server.sideTaskChecksums.map((c) => c.content), [null, 0]);
    expect(find.text(signedShown), findsNWidgets(2));

    await press(app, find.text('DIESER INHALT WURDE SIGNIERT').first);
    await app.tap('ABGEBEN');
    expect(app.server.sideTaskChoices.single.choice, 0);
  });

  testApp('the three contents stand side by side at 1024 pixels', (app) async {
    app.server.checksums = {null: signed, 0: signed};
    await atDesk(app, task: original(), size: const Size(1024, 768));
    await app.tap(_card);
    await app.tap('SIGNATUR ÖFFNEN');
    await press(app, find.text('PRÜFSUMME BERECHNEN').first);

    final contents = [
      for (final name in ['INHALT A', 'INHALT B', 'INHALT C'])
        app.tester.getTopLeft(find.text(name)),
    ];
    expect(contents.map((position) => position.dy).toSet(), hasLength(1));
    // Wide enough for four groups in a line.
    expect(find.text(signedShown), findsNWidgets(2));
    expect(app.tester.takeException(), isNull);
  });

  testApp('the three contents fit a narrow window with large text', (
    app,
  ) async {
    await atDesk(
      app,
      task: original(),
      size: const Size(512, 3000),
      textScale: 2,
    );

    await app.tap(_card);

    expect(app.tester.takeException(), isNull);
  });

  const tree = TreeBoard(
    incident: 'Der private Schlüssel von SüdCert CA wurde gestohlen.',
    nodes: [
      TreeNode(name: 'TrustNet Root', parent: null),
      TreeNode(name: 'SüdCert CA', parent: 0),
      TreeNode(name: 'NordCert CA', parent: 0),
      TreeNode(name: 'shop.a.trustnet.game', parent: 1),
      TreeNode(name: 'shop.b.trustnet.game', parent: 2),
    ],
  );

  SideTaskView blast() => sideTaskView(
    kind: SideTaskKind.blastRadius,
    board: tree,
    answer: const [0, 0, 0, 0, 0],
  );

  testApp('a node of the tree is marked and unmarked by click and keyboard', (
    app,
  ) async {
    await atDesk(app, task: blast());
    await app.tap(_card);

    await press(app, find.byKey(const ValueKey('node 1')));
    expect(find.text('Nicht mehr vertrauen'), findsOneWidget);
    Focus.of(
      app.tester.element(
        find.descendant(
          of: find.byKey(const ValueKey('node 2')),
          matching: find.byType(Icon),
        ),
      ),
    ).requestFocus();
    await app.tester.pumpAndSettle();
    await app.tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await app.tester.pumpAndSettle();

    expect(app.server.sideTaskChoices.map((c) => (c.row, c.choice)), [
      (1, 1),
      (2, 1),
    ]);
  });

  testApp('the tree fits a narrow window with large text', (app) async {
    await atDesk(app, task: blast(), size: const Size(512, 3000), textScale: 2);

    await app.tap(_card);

    expect(app.tester.takeException(), isNull);
  });

  Duel duel({bool finished = false, DuelOutcome? outcome, String? winner}) =>
      Duel(
        opponents: [DuelOpponent(name: 'SüdCert', finished: finished)],
        bonus: 5,
        outcome: outcome,
        winner: winner,
      );

  testApp('a duel shows the other side and how it went', (app) async {
    await atDesk(app, task: sideTaskView(duel: duel()));
    expect(find.text('Duell gegen SüdCert'), findsOneWidget);
    await app.tap(_card);
    expect(find.text('SüdCert arbeitet noch'), findsOneWidget);

    await app.serverChanges(
      () => app.server.sideTask = sideTaskView(
        state: SideTaskState.notSolved,
        answer: const [0, 0],
        resolution: keyResolution,
        duel: duel(
          finished: true,
          outcome: DuelOutcome.lost,
          winner: 'SüdCert',
        ),
      ),
    );

    expect(find.text('SüdCert ist fertig'), findsOneWidget);
    expect(find.text('SÜDCERT WAR SCHNELLER'), findsOneWidget);
  });

  SideTaskView attack() => sideTaskView(
    id: 'attack',
    kind: SideTaskKind.breakIn,
    board: const AttackBoard(
      target: 'SüdCert',
      attacks: [
        BreakInAttack(name: 'Selbstsigniert', appearance: 'Kein Aussteller.'),
        BreakInAttack(name: 'Fremde Root', appearance: 'Eine andere Root.'),
      ],
      positions: 3,
    ),
    duel: duel(),
  );

  SideTaskView defence({List<int?> answer = const [null, null]}) =>
      sideTaskView(
        id: 'defence',
        kind: SideTaskKind.breakIn,
        board: DefenceBoard(
          attacker: 'SüdCert',
          connections: [
            for (final name in ['a', 'b', 'c'])
              DefenceConnection(
                target: 'shop.$name.trustnet.game',
                chain: [
                  certificate(
                    'shop.$name.trustnet.game',
                    isCa: false,
                    issuer: 'SüdCert CA',
                  ),
                  certificate('SüdCert CA'),
                ],
              ),
          ],
          reasons: const [RejectionReason.chain, RejectionReason.signature],
        ),
        answer: answer,
        duel: duel(finished: true),
      );

  Future<void> launch(TestApp app) async {
    await app.tap(_card);
    await press(app, find.text('Fremde Root'));
    await press(app, find.text('2. Anfrage'));
    await app.tap('ANGRIFF STARTEN');
  }

  testApp('a started attack waits and is not shown as solved', (app) async {
    await atDesk(app, task: attack());

    await launch(app);

    expect(app.server.sideTaskChoices.map((c) => (c.row, c.choice)), [
      (0, 1),
      (1, 1),
    ]);
    expect(find.textContaining('Dein Angriff steht'), findsOneWidget);
    expect(find.textContaining('GELÖST'), findsNothing);
    expect(find.text('ANGRIFF STARTEN'), findsNothing);
  });

  testApp('the open window goes on from the attack to the defence', (
    app,
  ) async {
    await atDesk(app, task: attack());
    await launch(app);

    await app.serverChanges(() => app.server.sideTask = defence());

    expect(find.textContaining('Jetzt wird abgewehrt'), findsOneWidget);
    expect(find.text('ABGEBEN'), findsOneWidget);
    expect(find.textContaining('Dein Angriff steht'), findsNothing);
    expect(
      Focus.of(app.tester.element(find.textContaining('Jetzt wird abgewehrt')))
          .hasFocus,
      isTrue,
    );
  });

  testApp('a window without a task in between waits for the defence', (
    app,
  ) async {
    await atDesk(app, task: attack());
    await app.tap(_card);

    await app.serverChanges(() => app.server.sideTask = null);
    expect(find.textContaining('Die Wahl ist vorbei'), findsOneWidget);
    await app.serverChanges(() => app.server.sideTask = defence());

    expect(find.textContaining('Jetzt wird abgewehrt'), findsOneWidget);
  });

  testApp('a defence is announced until it is opened', (app) async {
    await atDesk(app, task: attack());

    await app.serverChanges(() => app.server.sideTask = defence());
    await app.tester.pump(const Duration(seconds: 20));

    expect(find.textContaining('Jetzt abwehren!'), findsWidgets);
    expect(find.text('JETZT ABWEHREN!'), findsOneWidget);
  });

  testApp('a connection is marked as forged and a signature checked', (
    app,
  ) async {
    await atDesk(app, task: defence());
    await app.tap(_card);

    await app.tap('ANFRAGE 2');
    await app.tap('Diese Anfrage ist gefälscht');
    await press(app, find.text('SIGNATUR PRÜFEN').first);
    await press(
      app,
      find
          .descendant(
            of: find.byType(AppDialog),
            matching: find.widgetWithText(AppButton, 'SÜDCERT CA'),
          )
          .last,
    );

    expect(app.server.sideTaskChoices.single.choice, 1);
    expect(app.server.sideTaskChecks, hasLength(1));
    expect(
      find.text('Gefälscht: Anfrage 2 (shop.b.trustnet.game)'),
      findsOneWidget,
    );
    expect(find.textContaining('Die Signatur von'), findsOneWidget);
  });

  SideTaskResolution report({bool? repelled, bool? gotThrough}) =>
      SideTaskResolution(
        points: repelled == true ? 10 : 0,
        solution: const [1, 0],
        notes: const [null, null],
        explanation: 'Die Kette endet nicht bei der Root.',
        breakIn: BreakInReport(
          ownAttack: OwnAttack(
            target: 'SüdCert',
            attack: 'Fremde Root',
            gotThrough: gotThrough,
          ),
          attack: 'Selbstsigniert',
          repelled: repelled,
          chain: chainPicture('shop.b.trustnet.game'),
        ),
      );

  testApp('the resolution shows both sides and follows the other one', (
    app,
  ) async {
    SideTaskView resolved(bool? gotThrough) => defence().copyWith(
      state: SideTaskState.solved,
      answer: [1, 0],
      resolution: report(repelled: true, gotThrough: gotThrough),
    );
    await atDesk(app, task: resolved(null));
    await app.tap('Sonderauftrag „Schlüsselwahl“: Gelöst – +10 Punkte');
    expect(find.text('LÄUFT NOCH'), findsOneWidget);
    expect(find.text('ABGEWEHRT'), findsOneWidget);

    await app.serverChanges(() => app.server.sideTask = resolved(true));

    expect(find.text('DURCHGEKOMMEN'), findsOneWidget);
  });

  testApp('the settlement says when the round ended first', (app) async {
    await atDesk(app);
    await app.serverChanges(() {
      app.server
        ..game = status(GameState.settlement)
        ..settlements = [
          roundSettlement(1).copyWith(
            sideTask: defence().copyWith(
              state: SideTaskState.notWorked,
              remaining: null,
              resolution: report(),
            ),
          ),
        ];
    });

    await app.tap('AUFLÖSUNG ZEIGEN');

    expect(find.text('Die Runde endete vorher.'), findsNWidgets(2));
    expect(find.text('LÄUFT NOCH'), findsNothing);
    expect(find.text('ABGEWEHRT'), findsNothing);
    expect(find.text('EINGEDRUNGEN'), findsNothing);
  });

  testApp('the bonus of a won duel has its own line', (app) async {
    await atDesk(
      app,
      task: sideTaskView(
        state: SideTaskState.solved,
        answer: const [0, 1],
        resolution: const SideTaskResolution(
          points: 15,
          solution: [0, 1],
          notes: [null, null],
          explanation: 'Richtig.',
        ),
        duel: duel(finished: true, outcome: DuelOutcome.won),
      ),
    );

    await app.tap('Sonderauftrag „Schlüsselwahl“: Gelöst – +10 Punkte');

    expect(find.text('GELÖST – +10 PUNKTE'), findsOneWidget);
    expect(find.text('DUELL GEWONNEN: +5 PUNKTE FÜR DEN SIEG'), findsOneWidget);
  });

  testApp('an attack that got through does not make the defence solved', (
    app,
  ) async {
    await atDesk(app);
    await app.serverChanges(() {
      app.server
        ..game = status(GameState.settlement)
        ..settlements = [
          roundSettlement(1).copyWith(
            sideTask: defence().copyWith(
              state: SideTaskState.notSolved,
              remaining: null,
              resolution: report(
                repelled: false,
                gotThrough: true,
              ).copyWith(points: 5),
            ),
          ),
        ];
    });

    expect(
      find.text('Sonderauftrag „Schlüsselwahl“: nicht gelöst · Punkte: 0'),
      findsOneWidget,
    );
    expect(find.text('Duell gewonnen: +5 Punkte für den Sieg'), findsOneWidget);
    await app.tap('AUFLÖSUNG ZEIGEN');
    expect(find.textContaining('Duell gewonnen'), findsOneWidget);
  });

  testApp('a late refusal of the attack is not shown on the defence', (
    app,
  ) async {
    await atDesk(app, task: attack());
    await app.tap(_card);
    await press(app, find.text('Fremde Root'));
    await press(app, find.text('2. Anfrage'));
    // The defence has begun; this device has not heard of it yet.
    app.server.sideTask = defence();

    await app.tap('ANGRIFF STARTEN');

    expect(find.text('ABGEBEN'), findsOneWidget);
    expect(find.textContaining('Fehler'), findsNothing);
    expect(find.textContaining('Der Stand hat sich geändert'), findsNothing);
  });

  testApp('leaving the choice alone as the last one goes on to the defence', (
    app,
  ) async {
    app.server.afterDismissal = defence();
    await atDesk(app, task: attack());
    await app.tap(_card);

    await app.tap('LIEGEN LASSEN');
    await app.tapInDialog('LIEGEN LASSEN');

    expect(find.textContaining('Jetzt wird abgewehrt'), findsOneWidget);
    expect(find.text('ABGEBEN'), findsOneWidget);
  });

  testApp('the defence is no longer announced above its resolution', (
    app,
  ) async {
    await atDesk(app, task: attack());
    await app.tap(_card);
    await app.serverChanges(() => app.server.sideTask = defence());

    await app.serverChanges(
      () => app.server.sideTask = defence().copyWith(
        state: SideTaskState.solved,
        answer: [1, 0],
        remaining: null,
        resolution: report(repelled: true),
      ),
    );

    expect(find.textContaining('Jetzt wird abgewehrt'), findsNothing);
  });

  testApp('the time to choose an attack runs on for a held company', (
    app,
  ) async {
    await atDesk(app, task: attack());
    await app.tap(_card);
    await app.serverChanges(() => app.server.held.add('NordCert'));

    await app.tester.pump(const Duration(seconds: 5));

    expect(find.text('03:55'), findsWidgets);
    expect(find.text('04:00'), findsNothing);
  });

  testApp('the chosen place stays marked once the attack is started', (
    app,
  ) async {
    await atDesk(app, task: attack());

    await launch(app);

    Finder mark(String position) => find.descendant(
      of: find.ancestor(
        of: find.text(position),
        matching: find.byType(SelectableCard),
      ),
      matching: find.byIcon(Icons.check),
    );
    expect(mark('2. Anfrage'), findsOneWidget);
    expect(mark('1. Anfrage'), findsNothing);
  });

  for (final (name, task) in [
    ('attack board', attack),
    ('defence board', defence),
    (
      'break-in report',
      () => defence().copyWith(
        state: SideTaskState.solved,
        answer: [1, 0],
        remaining: null,
        resolution: report(repelled: true, gotThrough: true),
      ),
    ),
  ]) {
    testApp('the $name fits a narrow window with large text', (app) async {
      final view = task();
      await atDesk(app, size: const Size(512, 4000), textScale: 2);
      await app.serverChanges(() => app.server.sideTask = view);

      await press(app, find.textContaining('Schlüsselwahl').first);

      expect(find.text('ZURÜCK ZUM PULT'), findsOneWidget);
      expect(app.tester.takeException(), isNull);
    });
  }
}

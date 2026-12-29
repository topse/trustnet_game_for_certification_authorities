import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import 'support.dart';
import 'table.dart';

const _minute = Duration(minutes: 1);
const _chain = SideTaskKind.chainPuzzle;
const _key = SideTaskKind.keyMatch;
const _assembly = SideTaskKind.certAssembly;
const _template = SideTaskKind.templateBuild;
const _names = SideTaskKind.nameBlitz;

/// When side tasks come and what becomes of them (Spielregeln §14).
void main() {
  late GameTable table;
  late Company nord;
  late Company sued;

  /// By default it comes two minutes after the start.
  void open({
    List<TestTask> types = const [TestTask(_key), TestTask(_chain)],
    TestDraws? draws,
    SideTaskRules rules = const SideTaskRules(
      earliest: Duration(minutes: 2),
      latest: Duration(minutes: 2),
    ),
    int seed = 1,
  }) {
    table = GameTable(
      config: GameConfig(shares: neighboursAtGate, sideTasks: rules),
      sideTaskTypes: types,
      sideTaskDraws: draws,
      seed: seed,
    );
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    table.start();
  }

  Matcher refused(ApiErrorCode code) =>
      throwsA(isA<Refusal>().having((r) => r.code, 'code', code));

  SideTask? on(Company company) => table.game.sideTaskOf(company)?.task;
  SideTaskState? stateOf(Company company, [int round = 0]) =>
      table.game.scores.rounds[round].sideTasks[company]?.state;
  int points(Company company) => table.game.scores.pointsOf(company);

  /// Fills in the solution, if [right], and hands it in.
  void answer(Company company, {bool right = true}) {
    final task = on(company)!;
    final solution = task.instance.solution;
    for (final (row, choice) in solution.indexed) {
      final chosen = choice == null
          ? 3
          : right || row > 0
          ? choice
          : (choice + 1) % 4;
      table.game.chooseInSideTask(company, task.id, row, chosen);
    }
    table.game.submitSideTask(company, task.id, on(company)!.answer);
  }

  group('drawing:', () {
    /// The kinds of the [rounds], played one after the other.
    List<String?> drawn(
      List<TestTask> types,
      List<int> rounds, {
      TestDraws? draws,
      int seed = 1,
    }) {
      open(types: types, draws: draws, seed: seed);
      final titles = [table.game.sideTaskTitle];
      for (final round in rounds.skip(1)) {
        table.game
          ..apply(GameAction.endRound)
          ..apply(GameAction.startNextRound, round: round);
        titles.add(table.game.sideTaskTitle);
      }
      return titles;
    }

    test('those of the round come first and none comes twice', () {
      for (var seed = 0; seed < 5; seed++) {
        final titles = drawn(
          const [
            TestTask(_key),
            TestTask(_template, minRound: 2),
            TestTask(_names, minRound: 3),
            TestTask(_chain),
          ],
          [1, 2, 3, 4, 4],
          seed: seed,
        );
        expect({titles[0], titles[3]}, {'Probe keyMatch', 'Probe chainPuzzle'});
        expect(titles[1], 'Probe templateBuild');
        expect(titles[2], 'Probe nameBlitz');
        expect(titles[4], isNull);
      }
    });

    test('nothing comes before its first round', () {
      expect(drawn(const [TestTask(_names, minRound: 3)], [1, 2, 3]), [
        null,
        null,
        'Probe nameBlitz',
      ]);
    });

    test('a repeated round draws anew', () {
      open();
      final first = table.game.sideTaskTitle;
      table.repeatRound();
      expect(
        {first, table.game.sideTaskTitle},
        {'Probe keyMatch', 'Probe chainPuzzle'},
      );
      table.repeatRound();
      expect(table.game.sideTaskTitle, isNull);
    });

    test('the kind seen least in all games comes first', () {
      const types = [TestTask(_key), TestTask(_chain), TestTask(_assembly)];
      for (var seed = 0; seed < 5; seed++) {
        final draws = TestDraws({_key: 3, _chain: 1, _assembly: 2});
        expect(drawn(types, [1, 1, 1], draws: draws, seed: seed), [
          'Probe chainPuzzle',
          'Probe certAssembly',
          'Probe keyMatch',
        ]);
        expect([_key, _chain, _assembly].map(draws.countOf), [4, 2, 3]);
      }
    });

    test('chance decides among kinds seen equally often', () {
      expect({
        for (var seed = 0; seed < 12; seed++)
          drawn(
            const [TestTask(_key), TestTask(_chain)],
            [1],
            seed: seed,
          ).single,
      }, hasLength(2));
    });

    test('switched off there is none, from the next round on', () {
      open();
      table.game.apply(GameAction.endRound);
      table.game
        ..changeSettings(
          table.game.settings.copyWith(sideTasks: SideTaskMode.off),
        )
        ..apply(GameAction.repeatRound);
      expect(table.game.sideTaskTitle, isNull);
      table.wait(_minute * 3);
      expect(on(nord), isNull);
      expect(stateOf(nord, 1), isNull);
    });

    test('nobody is told of one between the rounds', () {
      open();
      table.game.apply(GameAction.endRound);
      expect(table.game.sideTaskTitle, isNull);
    });
  });

  group('coming:', () {
    test('each company gets its own at its own time between the earliest and '
        'the latest', () {
      open(rules: const SideTaskRules());
      final came = <Company, Duration>{};
      var time = Duration.zero;
      while (came.length < 2 && time < _minute * 12) {
        final next = table.game.untilNextEvent!;
        table.wait(next);
        time += next;
        for (final company in [nord, sued]) {
          if (on(company) != null) came.putIfAbsent(company, () => time);
        }
      }
      for (final at in came.values) {
        expect(at, greaterThanOrEqualTo(_minute * 3));
        expect(at, lessThanOrEqualTo(_minute * 7));
      }
      expect(came[nord], isNot(came[sued]));
      expect(
        table.game.scores.running!.sideTasks.values.map((task) => task.id),
        hasLength(2),
      );
    });

    test('not in a pause or while the company is held, but right after', () {
      open();
      table.game.holdCompany(nord.slug, held: true);
      table.wait(_minute * 3);
      expect(on(nord), isNull);
      expect(on(sued), isNotNull);
      table.game
        ..apply(GameAction.pauseRound)
        ..holdCompany(nord.slug, held: false);
      table.wait(_minute * 9);
      expect(on(nord), isNull);
      table.game
        ..apply(GameAction.resumeRound)
        ..advance();
      expect(on(nord), isNotNull);
      expect(table.game.sideTaskOf(nord)!.remaining, _minute * 3);
    });

    test('a company that joins late gets it at once', () {
      open();
      table.wait(_minute * 5);
      final ost = table.join('OstCert', 'second');
      passBriefing(table.game, ost, now: table.now, caKey: 'second');
      expect(on(ost), isNotNull);
    });

    test('in the shortest round it comes early enough to be worked on', () {
      open(rules: const SideTaskRules());
      table.game.apply(GameAction.endRound);
      table.game
        ..changeSettings(table.game.settings.copyWith(roundMinutes: 5))
        ..apply(GameAction.repeatRound);
      table.wait(_minute * 2);
      for (final company in [nord, sued]) {
        expect(table.game.sideTaskOf(company)!.remaining, _minute * 3);
      }
    });

    test('one that comes late ends with the round', () {
      open();
      table.game.holdCompany(nord.slug, held: true);
      table.wait(_minute * 11);
      table.game.holdCompany(nord.slug, held: false);
      table.wait(Duration.zero);
      expect(on(nord), isNotNull);
      final id = on(nord)!.id;
      table.wait(_minute);

      expect(table.game.status.state, GameState.settlement);
      expect(stateOf(nord), SideTaskState.notWorked);
      expect(
        () => table.game.chooseInSideTask(nord, id, 0, 1),
        refused(ApiErrorCode.caseClosed),
      );
    });
  });

  group('working:', () {
    setUp(() {
      open();
      table.wait(_minute * 2);
    });

    test('solved it brings its points at once', () {
      answer(nord);
      expect(on(nord)!.state, SideTaskState.solved);
      expect(points(nord), 10);
      expect(points(sued), 0);
      expect(table.game.scores.handledCases, 0);
      expect(table.game.scores.tallyOf(nord, Desk.counter).right, 0);
      expect(table.game.scores.trust.now, 1000);

      table.game.apply(GameAction.endRound);
      expect(points(nord), 10);
      expect(stateOf(nord), SideTaskState.solved);
      expect(stateOf(sued), SideTaskState.notWorked);
    });

    test('not solved it brings and costs nothing', () {
      answer(nord, right: false);
      expect(on(nord)!.state, SideTaskState.notSolved);
      expect(points(nord), 0);
    });

    test('there is only one go', () {
      answer(nord, right: false);
      final id = on(nord)!.id;
      for (final act in [
        () => table.game.chooseInSideTask(nord, id, 0, 1),
        () => table.game.submitSideTask(nord, id, on(nord)!.answer),
        () => table.game.dismissSideTask(nord, id),
      ]) {
        expect(act, refused(ApiErrorCode.caseClosed));
      }
      expect(on(nord)!.state, SideTaskState.notSolved);
    });

    test('only what the whole company has filled in can be handed in', () {
      final id = on(nord)!.id;
      table.game.chooseInSideTask(nord, id, 0, 1);
      for (final answer in [
        [1, null, null],
        [1, 2, 3],
        <int?>[],
      ]) {
        expect(
          () => table.game.submitSideTask(nord, id, answer),
          refused(ApiErrorCode.actionNotPossible),
        );
      }
      table.game
        ..chooseInSideTask(nord, id, 0, null)
        ..chooseInSideTask(nord, id, 1, 3);
      expect(on(nord)!.answer, [null, 3, null]);
      for (final (row, choice) in [(3, 0), (-1, 0), (0, 4), (0, -1)]) {
        expect(
          () => table.game.chooseInSideTask(nord, id, row, choice),
          refused(ApiErrorCode.invalidRequest),
        );
      }
    });

    test('dismissed or out of time it is gone', () {
      table.game.dismissSideTask(nord, on(nord)!.id);
      expect(on(nord), isNull);
      expect(stateOf(nord), SideTaskState.notWorked);

      table.wait(_minute * 3 - const Duration(milliseconds: 1));
      expect(on(sued), isNotNull);
      final id = on(sued)!.id;
      table.wait(const Duration(milliseconds: 1));
      expect(on(sued), isNull);
      expect(stateOf(sued), SideTaskState.notWorked);
      expect(
        () => table.game.dismissSideTask(sued, id),
        refused(ApiErrorCode.caseClosed),
      );
      expect(points(sued), 0);
      table.wait(_minute);
      expect(on(nord), isNull);
    });

    test('a pause and a hold stop the time, and only handing in waits', () {
      final id = on(nord)!.id;
      table.wait(_minute);
      void isStopped(int choice) {
        for (final row in [0, 1, 2]) {
          table.game.chooseInSideTask(nord, id, row, choice);
        }
        expect(on(nord)!.answer, [choice, choice, choice]);
        expect(
          () => table.game.submitSideTask(nord, id, on(nord)!.answer),
          refused(ApiErrorCode.actionNotPossible),
        );
        expect(on(nord)!.state, SideTaskState.open);
        expect(table.game.sideTaskOf(nord)!.remaining, _minute * 2);
      }

      table.game.apply(GameAction.pauseRound);
      table.wait(_minute * 5);
      isStopped(1);
      table.game
        ..apply(GameAction.resumeRound)
        ..holdCompany(nord.slug, held: true);
      table.wait(_minute * 3);
      isStopped(2);
      table.game.holdCompany(nord.slug, held: false);
      answer(nord);
      expect(points(nord), 10);
    });

    test('it can be dismissed in a pause and while held', () {
      table.game
        ..holdCompany(nord.slug, held: true)
        ..dismissSideTask(nord, on(nord)!.id)
        ..apply(GameAction.pauseRound)
        ..dismissSideTask(sued, on(sued)!.id);
      expect(stateOf(nord), SideTaskState.notWorked);
      expect(stateOf(sued), SideTaskState.notWorked);
    });

    test('one nobody has seen yet does not count as left alone', () {
      table.repeatRound();
      table.game.apply(GameAction.endRound);
      expect(stateOf(nord, 1), isNull);
    });
  });
}

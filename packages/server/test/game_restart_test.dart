import 'dart:convert';

import 'package:test/test.dart';
import 'package:trustnet_server/application/config_json.dart';
import 'package:trustnet_server/application/game_journal.dart';
import 'package:trustnet_server/application/restoration.dart';
import 'package:trustnet_server/domain/game/game.dart' hide ConnectionCase;
import 'package:trustnet_server/domain/sidetasks/break_in.dart';
import 'package:trustnet_server/domain/sidetasks/find_original.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_type.dart';
import 'package:trustnet_server/infrastructure/config_file.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'playthrough.dart';
import 'support.dart';

/// The server stops and starts again (Architektur.md §10).
void main() {
  late TestServer server;
  late String console;
  late String nord;

  Future<void> open({
    GameConfig config = const GameConfig(),
    SideTaskType sideTask = const TestTask(SideTaskKind.keyMatch),
  }) async {
    server = TestServer(config: config, sideTaskTypes: [sideTask]);
    console = (await server.login()).token;
    await server.act(console, GameAction.openTutorial);
    nord = await server.onboarded('NordCert');
    await server.act(console, GameAction.prepareRounds);
  }

  Future<void> startRound({GameConfig config = const GameConfig()}) async {
    await open(config: config);
    await server.act(console, GameAction.startRound);
    await server.passBriefing(nord);
  }

  /// Leaves [server] behind as it is and goes on with another one.
  Future<Restoration> restart({
    StoredGame? stored,
    GameConfig? config,
    Authorities? authorities,
  }) async {
    server = await server.restarted(
      stored: stored,
      config: config,
      authorities: authorities,
    );
    console = (await server.login()).token;
    return server.restoration;
  }

  group('in a running round', () {
    test('the game is paused at its last step and costs nobody time', () async {
      await startRound();
      server.now = server.now.add(const Duration(minutes: 2));
      final [first, ...] = (await server.company(nord)).desk!.gate;
      await server.judge(nord, first.connection!.id, Decision.trust);
      final before = await server.company(nord);
      server.now = server.now.add(const Duration(minutes: 1, seconds: 30));

      final restoration = await restart();

      expect(
        restoration.message,
        'Gespeichertes Spiel fortgesetzt: 1 Firma, Runde 1 (pausiert).',
      );
      server.now = server.now.add(const Duration(hours: 1));
      final paused = await server.company(nord);
      expect(paused.game.round!.paused, isTrue);
      expect(paused.game.round!.remaining, before.game.round!.remaining);
      expect(paused.desk, before.desk);

      await server.act(console, GameAction.resumeRound);
      server.now = server.now.add(const Duration(seconds: 30));
      final running = await server.company(nord);
      expect(running.game.round!.paused, isFalse);
      expect(
        running.game.round!.remaining,
        before.game.round!.remaining! - const Duration(seconds: 30),
      );
      expect(
        running.desk!.counter.first.request!.remaining,
        before.desk!.counter.first.request!.remaining! -
            const Duration(seconds: 30),
      );
    });

    test('it can be restarted again and again', () async {
      await startRound();
      final before = await server.company(nord);
      for (var i = 0; i < 3; i++) {
        await restart();
        server.now = server.now.add(const Duration(minutes: 7));
        expect((await server.company(nord)).desk, before.desk);
        await server.act(console, GameAction.resumeRound);
      }
      await server.act(console, GameAction.endRound);
      await restart();
      expect((await server.settlements(nord)).rounds, hasLength(1));
    });

    test('a pause of the facilitator lasts', () async {
      await startRound();
      await server.act(console, GameAction.pauseRound);
      final steps = server.journal.stored!.steps.length;
      final before = await server.company(nord);

      await restart();

      expect(await server.company(nord), before);
      expect(server.journal.stored!.steps, hasLength(steps));
    });

    test('a place still waits for its key', () async {
      await startRound();
      server.keys.empty = true;
      final request = (await server.company(nord)).desk!.counter.first.request!;
      server.now = server.now.add(request.remaining!);
      server.now = server.now.add(const Duration(seconds: 5));
      server.keys.arriveOne();
      expect((await server.company(nord)).desk!.gate.first.connection, isNull);

      await restart();
      await server.act(console, GameAction.resumeRound);
      Future<int> cases() async {
        final desk = (await server.company(nord)).desk!;
        return desk.counter.where((s) => s.request != null).length +
            desk.gate.where((s) => s.connection != null).length;
      }

      server.keys.arrive();
      expect(await cases(), 4);
    });
  });

  group('outside of a round', () {
    test('the game goes on where it was', () async {
      await open();
      expect(
        (await restart()).message,
        'Gespeichertes Spiel fortgesetzt: 1 Firma, bereit für Runde 1.',
      );
      await server.act(console, GameAction.startRound);
      await server.act(console, GameAction.endRound);
      expect(
        (await restart()).message,
        'Gespeichertes Spiel fortgesetzt: 1 Firma, Abrechnung von Runde 1.',
      );
      await server.act(console, GameAction.endGame);
      expect(
        (await restart()).message,
        'Gespeichertes Spiel fortgesetzt: 1 Firma, Ende.',
      );
      expect((await server.company(nord)).standings, isNotNull);
    });

    test('also in the lobby and in the tutorial', () async {
      server = TestServer();
      await server.found('NordCert');
      nord = (await server.found('SuedCert')).token;
      expect(
        (await restart()).message,
        'Gespeichertes Spiel fortgesetzt: 2 Firmen, Lobby.',
      );
      await server.act(console, GameAction.openTutorial);
      expect((await restart()).message, endsWith('2 Firmen, Tutorial.'));
      expect((await server.company(nord)).name, 'SuedCert');
    });

    test('a new game leaves nothing of the old one but the settings', () async {
      await startRound();
      await server.act(console, GameAction.endRound);
      await server.select(console, Difficulty.hard);
      await server.act(console, GameAction.newGame);
      await server.found('SuedCert');

      await restart();

      final view = await server.console(console);
      expect(view.companies.map((company) => company.name), ['SuedCert']);
      expect(view.settings.difficulty, Difficulty.hard);
      await expectRefusal(
        server.send('GET', ApiPaths.company, token: nord),
        401,
        ApiErrorCode.unauthorized,
      );
    });

    test('so does one in which nothing has happened yet', () async {
      await open();
      await server.act(console, GameAction.newGame);
      expect((await restart()).message, endsWith('0 Firmen, Lobby.'));
    });
  });

  test('the console has to log in again', () async {
    await open();
    final before = console;
    await restart();
    await expectRefusal(
      server.send('GET', ApiPaths.console, token: before),
      401,
      ApiErrorCode.unauthorized,
    );
    final journal = server.journal.stored!;
    for (final secret in [password, before]) {
      expect(journal.header, isNot(contains(secret)));
      for (final step in journal.steps) {
        expect(step.arguments + step.inputs, isNot(contains(secret)));
      }
    }
  });

  test('drawing a side task counts once', () async {
    await startRound();
    final draws = server.surroundings.sideTaskDraws;
    expect(draws.countOf(SideTaskKind.keyMatch), 1);
    await restart();
    expect(draws.countOf(SideTaskKind.keyMatch), 1);
  });

  group('companies against each other', () {
    late String sued;

    Future<void> duel(SideTaskType type) async {
      await open(
        config: const GameConfig(
          sideTasks: SideTaskRules(
            mode: SideTaskMode.duel,
            earliest: Duration(minutes: 2),
            latest: Duration(minutes: 2),
          ),
        ),
        sideTask: type,
      );
      sued = await server.onboarded('SuedCert', caKey: 'customer');
      await server.act(console, GameAction.startRound);
      await server.passBriefing(nord);
      await server.passBriefing(sued, company: 'SuedCert', caKey: 'customer');
      server.now = server.now.add(const Duration(minutes: 2));
    }

    Future<SideTaskView> task(String token) async =>
        (await server.company(token)).desk!.sideTask!;

    Future<void> hand(String token, List<int> answer) async {
      final id = (await task(token)).id;
      for (final (row, choice) in answer.indexed) {
        await server.post(
          ApiPaths.sideTaskChoice,
          SideTaskChoiceRequest(id: id, row: row, choice: choice).toMap(),
          token: token,
        );
      }
      await server.post(
        ApiPaths.submitSideTask,
        SubmitSideTaskRequest(id: id, answer: answer).toMap(),
        token: token,
      );
    }

    /// The server is stopped here, and everybody sees the same afterwards.
    Future<void> interrupt() async {
      final before = [await task(nord), await task(sued)];
      await restart();
      server.now = server.now.add(const Duration(hours: 1));
      expect([await task(nord), await task(sued)], before);
      await server.act(console, GameAction.resumeRound);
    }

    test('a race can still be won by whoever is left', () async {
      await duel(const FindOriginal());
      final id = (await task(nord)).id;
      Future<String> checksum(int? content) async =>
          SideTaskChecksumMapper.fromJson(
            await server.post(
              ApiPaths.sideTaskChecksum,
              SideTaskChecksumRequest(id: id, content: content).toMap(),
              token: nord,
            ),
          ).checksum;
      final signed = await checksum(null);
      final right = [
        for (var i = 0; i < 3; i++)
          if (await checksum(i) == signed) i,
      ];
      await hand(nord, [(right.single + 1) % 3]);
      expect((await task(nord)).duel!.outcome, DuelOutcome.undecided);
      await interrupt();
      await hand(sued, right);
      expect((await task(sued)).duel!.outcome, DuelOutcome.won);
      expect((await task(nord)).duel!.outcome, DuelOutcome.lost);
      expect((await server.company(sued)).points, 15);
    });

    test('a break-in goes on in both parts', () async {
      await duel(const BreakIn());
      await hand(nord, [2, 1]);
      await interrupt();
      // What has been chosen is still known.
      await hand(sued, [0, 2]);
      final defence = (await task(sued)).board as DefenceBoard;
      expect(defence.attacker, 'NordCert');
      await hand(sued, [1, 1]);
      await interrupt();
      expect((await task(sued)).state, SideTaskState.solved);
      server.now = server.now.add(const Duration(seconds: 90));
      final report = (await task(sued)).resolution!.breakIn!;
      expect(report.repelled, isTrue);
      expect(report.ownAttack!.gotThrough, isTrue);
      expect((await server.company(sued)).points, 15);
      expect((await server.company(nord)).points, 0);
      await server.act(console, GameAction.endRound);
      await restart();
      final settled = (await server.settlements(sued)).rounds.single;
      expect(settled.sideTask!.resolution!.breakIn, report);
    });

    test('so does what chance has chosen', () async {
      await duel(const BreakIn());
      expect((await task(nord)).board, isA<AttackBoard>());
      server.now = server.now.add(const Duration(seconds: 40));
      expect((await task(nord)).board, isA<DefenceBoard>());
      await interrupt();
    });
  });

  test('looking at the game stores nothing', () async {
    await startRound();
    await server.act(console, GameAction.endRound);
    final steps = server.journal.stored!.steps.length;
    for (var i = 0; i < 2; i++) {
      server.now = server.now.add(const Duration(minutes: 1));
      await allViews(server, companies: [nord], console: console);
    }
    expect(server.journal.stored!.steps, hasLength(steps));
  });

  group('a refused request', () {
    test('is not stored, whatever was handed in', () async {
      server = TestServer();
      console = (await server.login()).token;
      nord = (await server.found('NordCert')).token;
      final steps = server.journal.stored!.steps.length;
      final database = List.filled(50000, 0x41);
      expect(
        (await server.submit(nord, fixture('key_ca.pem'))).statusCode,
        400,
      );
      expect((await server.submit(nord, database)).statusCode, 409);
      await server.act(console, GameAction.openTutorial);
      for (final file in [fixture('key_ca.pem'), database]) {
        expect((await server.submit(nord, file)).statusCode, 400);
      }
      expect(server.journal.stored!.steps, hasLength(steps + 1));
      expect(await restart(), isA<GameRestored>());
    });

    test('changes nothing, but what was due by then has happened', () async {
      await startRound();
      final request = (await server.company(nord)).desk!.counter.first.request!;
      final steps = server.journal.stored!.steps.length;
      // The case expires, and there is no key for the next one: the place asks
      // for it again and again.
      server.keys.empty = true;
      server.now = server.now.add(request.remaining!);
      server.now = server.now.add(const Duration(minutes: 1));
      await expectRefusal(
        server.issue(nord, request.id, utf8.encode('Hallo')),
        409,
        ApiErrorCode.caseClosed,
      );
      final stored = server.journal.stored!.steps;
      expect(stored, hasLength(steps + 1));
      expect(stored.last.kind, 'time');
      expect(stored.last.arguments, '{}');
      final before = (await server.company(nord)).game.round!.remaining;

      expect(await restart(), isA<GameRestored>());
      expect((await server.company(nord)).game.round!.remaining, before);
    });
  });

  test('a clock that is set back does not take the game back', () async {
    await startRound();
    server.now = server.now.add(const Duration(minutes: 1));
    final before = (await server.company(nord)).game.round!.remaining!;
    server.now = server.now.subtract(const Duration(hours: 1));
    expect((await server.company(nord)).game.round!.remaining, before);
    server.now = server.now.add(const Duration(seconds: 10));
    expect(
      (await server.company(nord)).game.round!.remaining,
      before - const Duration(seconds: 10),
    );
  });

  group('another configuration', () {
    const changed = GameConfig(
      roundDuration: Duration(minutes: 20),
      slotsPerDesk: 3,
    );

    test('counts from the next game on', () async {
      await startRound();
      final restoration = await restart(config: changed);
      expect(
        restoration.message,
        contains('Dieses Spiel behält seine Zahlenwerte; die neuen gelten ab'),
      );
      expect((await server.company(nord)).desk!.counter, hasLength(2));
      await server.act(console, GameAction.endRound);
      await server.act(console, GameAction.startNextRound);
      await server.confirmBriefings(nord);
      expect((await server.company(nord)).desk!.counter, hasLength(2));

      final view = await server.act(console, GameAction.newGame);
      expect(view.settings.roundMinutes, 20);
      nord = await _playable(server, console);
      expect((await server.company(nord)).desk!.counter, hasLength(3));
      expect((await restart(config: changed)).message, isNot(contains('\n')));
      expect((await server.company(nord)).desk!.counter, hasLength(3));
    });

    test('is one with any other number', () {
      final numbers = _leavesOf(configToMap(const GameConfig()));
      expect(numbers, hasLength(configFileKeys.length));
    });
  });

  group('what cannot be continued', () {
    /// A new game has begun, and the old one is still there for the next start
    /// until something happens.
    Future<void> expectNewGame(Future<Restoration> restarted) async {
      final restoration = await restarted;
      expect(restoration, isA<RestorationFailed>());
      expect(
        restoration.message,
        startsWith('Das gespeicherte Spiel ließ sich nicht fortsetzen: '),
      );
      final view = await server.console(console);
      expect(view.game.state, GameState.lobby);
      expect(view.companies, isEmpty);
    }

    test('is a damaged step, wherever the damage is', () async {
      await startRound();
      final before = server;
      final StoredGame(:header, :steps) = server.journal.stored!;
      final number = steps.indexWhere(
        (step) => step.kind != 'time' && step.inputs.contains('"keys"'),
      );
      final step = steps[number];
      GameStep damaged({
        DateTime? at,
        List<int>? seed,
        String? kind,
        String? arguments,
        String? inputs,
        String? check,
      }) => GameStep(
        at: at ?? step.at,
        seed: seed == null ? step.seed : base64.decode(base64.encode(seed)),
        kind: kind ?? step.kind,
        arguments: arguments ?? step.arguments,
        inputs: inputs ?? step.inputs,
        check: check ?? step.check,
      );
      final key = step.inputs.indexOf('"keys"');
      for (final wrong in [
        damaged(at: step.at.add(const Duration(microseconds: 1))),
        damaged(seed: [1, 2, 3]),
        damaged(kind: 'time'),
        damaged(kind: 'unknown'),
        damaged(arguments: '{}'),
        damaged(arguments: 'kein JSON'),
        damaged(inputs: '{}'),
        damaged(inputs: '[]'),
        damaged(inputs: step.inputs.replaceRange(key + 20, key + 21, '!')),
        damaged(check: ''),
      ]) {
        server = before;
        final stored = StoredGame(header, [
          ...steps.take(number),
          wrong,
          ...steps.skip(number + 1),
        ]);
        await expectNewGame(restart(stored: stored));
        expect(
          server.restoration.message,
          contains('Schritt ${number + 1} von ${steps.length}'),
        );
        expect(server.journal.stored!.steps, hasLength(steps.length));
        await server.found('SuedCert');
        expect(server.journal.stored!.steps, hasLength(1));
      }
      server = before;
      await expectNewGame(
        restart(
          stored: StoredGame(header, [
            ...steps.take(number),
            ...steps.skip(number + 1),
          ]),
        ),
      );
    });

    test('is a header that is damaged or of another version', () async {
      await open();
      final before = server;
      final StoredGame(:header, :steps) = server.journal.stored!;
      for (final wrong in [
        '',
        '[]',
        header.replaceFirst('"format":1', '"format":2'),
        header.replaceFirst('"slotsPerDesk"', '"slots"'),
        header.replaceFirst('"slotsPerDesk":2', '"slotsPerDesk":3'),
      ]) {
        expect(wrong, isNot(header));
        server = before;
        await expectNewGame(restart(stored: StoredGame(wrong, steps)));
      }
      server = before;
      await expectNewGame(
        restart(stored: StoredGame(header, steps, readable: false)),
      );
    });

    test('is a game with another Root', () async {
      await open();
      await expectNewGame(
        restart(
          authorities: testAuthorities(server.now.add(const Duration(days: 1))),
        ),
      );
      expect(server.restoration.message, contains('Root'));
    });
  });
}

/// Founds a company and brings it to its desk in round 1.
Future<String> _playable(TestServer server, String console) async {
  await server.act(console, GameAction.openTutorial);
  final token = await server.onboarded('WestSign');
  await server.act(console, GameAction.prepareRounds);
  await server.act(console, GameAction.startRound);
  await server.passBriefing(token, company: 'WestSign');
  return token;
}

List<Object?> _leavesOf(Map<String, Object?> map) => [
  for (final value in map.values)
    if (value is Map<String, Object?>) ..._leavesOf(value) else value,
];

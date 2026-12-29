import 'package:shelf/shelf.dart' show Response;
import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/domain/sidetasks/break_in.dart';
import 'package:trustnet_server/domain/sidetasks/find_original.dart';
import 'package:trustnet_server/domain/sidetasks/key_match.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_type.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

/// Duels as the companies, the projection and the console see them.
void main() {
  late TestServer server;
  late String console;
  late String nord;
  late String sued;

  Future<void> open(SideTaskType type) async {
    server = TestServer(
      config: const GameConfig(
        requestDeadline: Duration(minutes: 10),
        connectionDeadline: Duration(minutes: 10),
        sideTasks: SideTaskRules(
          mode: SideTaskMode.duel,
          earliest: Duration(minutes: 2),
          latest: Duration(minutes: 2),
        ),
      ),
      sideTaskTypes: [type],
    );
    console = (await server.login()).token;
    await server.act(console, GameAction.openTutorial);
    nord = await server.onboarded('NordCert');
    sued = await server.onboarded('SuedCert', caKey: 'customer');
    await server.act(console, GameAction.prepareRounds);
    await server.act(console, GameAction.startRound);
    await server.passBriefing(nord);
    await server.passBriefing(sued, company: 'SuedCert', caKey: 'customer');
    server.now = server.now.add(const Duration(minutes: 2));
  }

  Future<SideTaskView> task(String token) async =>
      (await server.company(token)).desk!.sideTask!;

  Future<CompanyView> hand(String token, List<int> answer) async {
    final id = (await task(token)).id;
    for (final (row, choice) in answer.indexed) {
      await server.post(
        ApiPaths.sideTaskChoice,
        SideTaskChoiceRequest(id: id, row: row, choice: choice).toMap(),
        token: token,
      );
    }
    return CompanyViewMapper.fromJson(
      await server.post(
        ApiPaths.submitSideTask,
        SubmitSideTaskRequest(id: id, answer: answer).toMap(),
        token: token,
      ),
    );
  }

  Future<SideTaskView> settled(String token) async =>
      (await server.settlements(token)).rounds.single.sideTask!;

  Future<int> solved() async => (await server.projection()).sideTask!.solved;

  group('a race', () {
    /// What the texts of the board ask for.
    List<int> solution(SideTaskView view) {
      final ChoiceBoard(:rows, :options) = view.board as ChoiceBoard;
      int option(String start) =>
          options.indexWhere((option) => option.startsWith(start));
      final own = option('öffentlicher Schlüssel der');
      final customer = option('öffentlicher Schlüssel von');
      return [
        for (final row in rows)
          if (row.startsWith('ein Zertifikat für') ||
              row.startsWith('die Sperrliste'))
            option('privater Schlüssel der')
          else if (row.startsWith('einen Antrag'))
            option('privater Schlüssel von')
          else if (row.startsWith('die Signatur des Zertifikats für') ||
              row.startsWith('steht im Zertifikat der'))
            own
          else if (row.startsWith('die Signatur des Zertifikats der'))
            options.indexWhere((option) => option.contains('Root'))
          else
            customer,
      ];
    }

    test('shows opponent and progress, and who won only when the own task is '
        'closed', () async {
      await open(const KeyMatch());
      final shown = await task(sued);
      expect((await task(nord)).board, shown.board);
      expect((await task(nord)).id, isNot(shown.id));
      expect(
        shown.duel,
        const Duel(
          opponents: [DuelOpponent(name: 'NordCert', finished: false)],
          bonus: 5,
          outcome: null,
          winner: null,
        ),
      );
      final right = solution(shown);

      final winner = await hand(nord, right);
      expect(winner.points, 15);
      final won = winner.desk!.sideTask!;
      expect(won.duel!.outcome, DuelOutcome.won);
      expect(won.duel!.winner, isNull);
      expect(won.duel!.opponents.single.finished, isFalse);
      expect(won.resolution!.points, 15);

      final waiting = await task(sued);
      expect(waiting.duel!.opponents.single.finished, isTrue);
      expect(waiting.duel!.outcome, isNull);
      expect(waiting.duel!.winner, isNull);
      expect(waiting.resolution, isNull);

      final second = await hand(sued, right);
      expect(second.points, 10);
      expect(second.desk!.sideTask!.duel!.outcome, DuelOutcome.lost);
      expect(second.desk!.sideTask!.duel!.winner, 'NordCert');
      expect(await solved(), 2);

      await server.act(console, GameAction.endRound);
      expect((await settled(nord)).duel!.outcome, DuelOutcome.won);
      expect((await settled(sued)).duel!.outcome, DuelOutcome.lost);
    });

    test('a company at work sees the same whether the other was right or '
        'wrong', () async {
      final seen = <String>[];
      for (final right in [true, false]) {
        await open(const KeyMatch());
        final answer = solution(await task(nord));
        if (!right) answer[0] = (answer[0] + 1) % 5;
        await hand(nord, answer);
        seen.add(
          [
            await server.get(ApiPaths.company, token: sued),
            await server.get(ApiPaths.directory, token: sued),
            await server.get(ApiPaths.projection),
          ].join('\n'),
        );
      }
      expect(seen.first, seen.last);
    });

    test('an outcome that is undecided is decided by the others', () async {
      for (final right in [true, false]) {
        await open(const KeyMatch());
        final answer = solution(await task(nord));
        final wrong = [(answer[0] + 1) % 5, ...answer.skip(1)];
        final first = await hand(nord, wrong);
        expect(first.desk!.sideTask!.duel!.outcome, DuelOutcome.undecided);
        await hand(sued, right ? answer : wrong);
        final duel = (await task(nord)).duel!;
        expect(duel.outcome, right ? DuelOutcome.lost : DuelOutcome.noWinner);
        expect(duel.winner, right ? 'SuedCert' : isNull);
      }
    });
  });

  group('a break-in', () {
    setUp(() => open(const BreakIn()));

    test('goes from the choice to the defence to both results', () async {
      final choice = await task(nord);
      final board = choice.board as AttackBoard;
      expect(board.target, 'SuedCert');
      expect(board.positions, 3);
      expect(board.attacks.map((attack) => attack.name), [
        'Selbstsigniert',
        'Fremde Root',
        'Gefälschter Aussteller',
      ]);
      expect(choice.task, startsWith('Gleich greifst du SuedCert an.'));
      expect(choice.remaining, const Duration(seconds: 40));

      final chosen = (await hand(nord, [2, 1])).desk!.sideTask!;
      expect(chosen.state, SideTaskState.solved);
      expect(chosen.resolution!.points, 0);
      expect(chosen.resolution!.breakIn, isNull);
      expect(chosen.duel!.opponents.single.finished, isFalse);
      expect((await task(sued)).duel!.opponents.single.finished, isTrue);
      expect(await solved(), 0);
      expect(
        (await server.console(console)).companies.map((c) => c.sideTask),
        everyElement(SideTaskState.open),
      );
      await hand(sued, [0, 0]);

      final defence = await task(sued);
      expect(defence.id, isNot(choice.id));
      expect(defence.remaining, const Duration(seconds: 90));
      final defended = defence.board as DefenceBoard;
      expect(defended.attacker, 'NordCert');
      expect(defended.reasons, [
        RejectionReason.chain,
        RejectionReason.signature,
      ]);
      expect(defended.connections, hasLength(3));

      // Both reasons are right for a forged issuer.
      final repelled = (await hand(sued, [1, 1])).desk!.sideTask!;
      expect(repelled.state, SideTaskState.solved);
      expect(repelled.resolution!.solution, [1, 1]);
      expect(repelled.resolution!.points, 10);
      expect(repelled.resolution!.explanation, startsWith('Abgewehrt. Als'));
      expect(repelled.duel!.outcome, isNull);
      final report = repelled.resolution!.breakIn!;
      expect(report.repelled, isTrue);
      expect(report.attack, 'Gefälschter Aussteller');
      expect(report.chain.boxes.expand((box) => box.defects), isNotEmpty);
      expect(
        report.ownAttack,
        const OwnAttack(
          target: 'NordCert',
          attack: 'Selbstsigniert',
          gotThrough: null,
        ),
      );
      // It must not learn that it has been repelled.
      expect(await solved(), 0);

      final breached = (await hand(nord, [1, 0])).desk!.sideTask!;
      expect(breached.state, SideTaskState.notSolved);
      expect(breached.resolution!.solution, [0, 0]);
      expect(
        breached.resolution!.explanation,
        startsWith('Eingedrungen: Diese Anfrage war gefälscht. Dieses'),
      );
      expect(breached.resolution!.breakIn!.repelled, isFalse);
      expect(breached.resolution!.breakIn!.ownAttack!.gotThrough, isFalse);

      final now = await server.company(sued);
      expect(now.points, 15);
      expect(now.desk!.sideTask!.resolution!.points, 15);
      expect(
        now.desk!.sideTask!.resolution!.breakIn!.ownAttack!.gotThrough,
        isTrue,
      );
      expect(await solved(), 1);

      await server.act(console, GameAction.endRound);
      expect((await settled(sued)).resolution, now.desk!.sideTask!.resolution);
      final round = (await server.settlements(sued)).rounds.single;
      expect(round.cases.map((c) => c.id), isNot(contains(defence.id)));
      expect(round.points, greaterThanOrEqualTo(15));
    });

    test('a company at work sees the same whether its attack got through or '
        'not', () async {
      final seen = <String>[];
      for (final right in [true, false]) {
        await open(const BreakIn());
        await hand(nord, [0, 1]);
        await hand(sued, [0, 1]);
        await hand(sued, [right ? 1 : 0, 0]);
        seen.add(
          [
            await server.get(ApiPaths.company, token: nord),
            await server.get(ApiPaths.directory, token: nord),
            await server.get(ApiPaths.projection),
          ].join('\n'),
        );
      }
      expect(seen.first, seen.last);
    });

    test('nothing tells what the other side has chosen', () async {
      await hand(nord, [1, 2]);
      final before = await server.get(ApiPaths.company, token: sued);
      expect(before, isNot(contains('"solution"')));
      await hand(sued, [1, 2]);
      final raw = await server.get(ApiPaths.company, token: sued);
      final view = (await task(sued));
      expect(view.answer, [null, null]);
      expect(view.resolution, isNull);
      expect(raw, isNot(contains('Fremde Root')));
      expect(raw, isNot(contains('"solution"')));
      expect(raw, isNot(contains('"position')));
    });

    test('signatures are checked with keys from the board and from the '
        'directory', () async {
      await hand(nord, [2, 0]);
      await hand(sued, [0, 0]);
      final view = await task(sued);
      final board = view.board as DefenceBoard;
      final [certificate, sentAlong] = board.connections.first.chain;
      final real = (await server.directory(sued)).companies
          .singleWhere((c) => c.certificate.subject == sentAlong.subject);
      final root = (await server.directory(sued)).root;
      Future<Response> check(String certificate, String key) => server.send(
        'POST',
        ApiPaths.sideTaskCheck,
        body: SideTaskCheckRequest(
          id: view.id,
          certificate: certificate,
          keyCertificate: key,
        ).toJson(),
        token: sued,
      );
      Future<bool> matches(String certificate, String key) async =>
          SideTaskCheckResultMapper.fromJson(
            await (await check(certificate, key)).readAsString(),
          ).matches;

      await server.act(console, GameAction.pauseRound);
      expect(
        await matches(certificate.fingerprint, sentAlong.fingerprint),
        isTrue,
      );
      expect(
        await matches(certificate.fingerprint, real.certificate.fingerprint),
        isFalse,
      );
      expect(await matches(sentAlong.fingerprint, root.fingerprint), isFalse);
      // Only what is on the board is examined.
      await expectRefusal(
        check(root.fingerprint, root.fingerprint),
        400,
        ApiErrorCode.invalidRequest,
      );
    });

    test('cut off by the end of the round it is neither repelled nor '
        'breached', () async {
      expect((await task(nord)).board, isA<AttackBoard>());
      server.now = server.now.add(const Duration(seconds: 40));
      expect((await task(nord)).board, isA<DefenceBoard>());
      await server.act(console, GameAction.endRound);
      final resolution = (await settled(nord)).resolution!;
      expect(resolution.points, 0);
      expect(resolution.breakIn!.repelled, isNull);
      expect(resolution.breakIn!.ownAttack!.gotThrough, isNull);
      expect(resolution.explanation, isNot(contains('Eingedrungen')));
    });

    test('cut off while choosing there was no defence', () async {
      await hand(nord, [0, 0]);
      await server.act(console, GameAction.endRound);
      final view = await settled(nord);
      expect(view.state, SideTaskState.notWorked);
      expect(view.resolution!.breakIn, isNull);
      expect(view.resolution!.explanation, contains('bevor die Abwehr begann'));
      expect(
        (await server.console(console)).companies.map((c) => c.sideTask),
        everyElement(SideTaskState.notWorked),
      );
    });

    test('against the coordinator there is neither a duel nor an attack of '
        'its own', () async {
      server.now = server.now.subtract(const Duration(minutes: 1));
      final west = await server.onboarded('WestSign', caKey: 'second');
      await server.passBriefing(west, company: 'WestSign', caKey: 'second');
      server.now = server.now.add(const Duration(minutes: 5));
      final view = await task(west);
      expect(view.duel, isNull);
      expect((view.board as DefenceBoard).attacker, isNull);
      expect(view.task, startsWith('Jemand versucht einzudringen.'));
      final report = (await hand(west, [
        0,
        0,
      ])).desk!.sideTask!.resolution!.breakIn!;
      expect(report.ownAttack, isNull);
      expect(report.repelled, isNotNull);
    });
  });

  group('checksums', () {
    late SideTaskView view;
    late OriginalBoard board;

    setUp(() async {
      await open(const FindOriginal());
      view = await task(nord);
      board = view.board as OriginalBoard;
    });

    Future<Response> request(int? content) => server.send(
      'POST',
      ApiPaths.sideTaskChecksum,
      body: SideTaskChecksumRequest(id: view.id, content: content).toJson(),
      token: nord,
    );
    Future<String> checksum(int? content) async =>
        SideTaskChecksumMapper.fromJson(
          await (await request(content)).readAsString(),
        ).checksum;

    test('lead to the original, also in a pause', () async {
      await server.act(console, GameAction.pauseRound);
      final steps = server.journal.stored!.steps.length;
      final signed = await checksum(null);
      expect(signed, matches(RegExp(r'^[0-9A-F]{64}$')));
      final matching = [
        for (var i = 0; i < board.contents.length; i++)
          if (await checksum(i) == signed) i,
      ];
      expect(server.journal.stored!.steps, hasLength(steps));
      await server.act(console, GameAction.resumeRound);
      final after = await hand(nord, [matching.single]);
      expect(after.desk!.sideTask!.state, SideTaskState.solved);
      await expectRefusal(request(0), 409, ApiErrorCode.caseClosed);
    });

    test('are only there for what is on the board', () async {
      for (final content in [-1, 3]) {
        await expectRefusal(request(content), 400, ApiErrorCode.invalidRequest);
      }
      await open(const KeyMatch());
      view = await task(nord);
      await expectRefusal(request(0), 400, ApiErrorCode.invalidRequest);
    });
  });
}

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:shelf/shelf.dart' show Response;
import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/domain/sidetasks/chain_puzzle.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_type.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_types.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

/// Side tasks as the devices of a company see them (Bildschirme §2.18).
void main() {
  late TestServer server;
  late String console;
  late String nord;

  /// The clock can be a running one; else the test moves it.
  Future<void> open(SideTaskType type, {Clock? clock}) async {
    server = TestServer(
      clock: clock,
      config: const GameConfig(
        // Keep the cases out of the way of the side task.
        requestDeadline: Duration(minutes: 10),
        connectionDeadline: Duration(minutes: 10),
        sideTasks: SideTaskRules(
          earliest: Duration(minutes: 2),
          latest: Duration(minutes: 2),
        ),
      ),
      sideTaskTypes: [type],
    );
    console = (await server.login()).token;
    await server.act(console, GameAction.openTutorial);
    nord = await server.onboarded('NordCert');
    await server.act(console, GameAction.prepareRounds);
    await server.act(console, GameAction.startRound);
    await server.passBriefing(nord);
    expect((await server.company(nord)).desk!.sideTask, isNull);
    if (clock == null) server.now = server.now.add(const Duration(minutes: 2));
  }

  Future<SideTaskView?> task([String? token]) async =>
      (await server.company(token ?? nord)).desk!.sideTask;

  Future<Response> choose(String id, int row, int? choice, {String? token}) =>
      server.send(
        'POST',
        ApiPaths.sideTaskChoice,
        body: SideTaskChoiceRequest(id: id, row: row, choice: choice).toJson(),
        token: token ?? nord,
      );
  Future<Response> submit(String id, List<int?> answer) => server.send(
    'POST',
    ApiPaths.submitSideTask,
    body: SubmitSideTaskRequest(id: id, answer: answer).toJson(),
    token: nord,
  );

  test('all devices work on one answer, and the solution comes after handing '
      'in', () async {
    await open(const TestTask(SideTaskKind.keyMatch));
    final code = (await server.company(nord)).joinCode;
    final second = (await server.join(code)).token;
    final shown = (await task())!;
    expect(shown.title, 'Probe keyMatch');
    expect(shown.task, 'Ordne zu.');
    expect(shown.answer, [null, null, null]);
    expect(shown.state, SideTaskState.open);
    expect(shown.remaining, const Duration(minutes: 3));
    expect(shown.resolution, isNull);

    await choose(shown.id, 0, 1);
    await choose(shown.id, 1, 2, token: second);
    await choose(shown.id, 2, 0);
    expect((await task(second))!.answer, [1, 2, 0]);
    // Nothing of it leaves the server before.
    final raw = await server.get(ApiPaths.company, token: nord);
    expect(raw, isNot(contains('GEHEIM')));
    expect(raw, isNot(contains('"solution"')));
    expect((await server.console(console)).sideTask, 'Probe keyMatch');
    expect(
      (await server.console(console)).companies.single.sideTask,
      SideTaskState.open,
    );

    await expectRefusal(
      submit(shown.id, [1, 2, 1]),
      409,
      ApiErrorCode.actionNotPossible,
    );
    expect((await submit(shown.id, [1, 2, 0])).statusCode, 200);

    final resolved = (await task(second))!;
    expect(resolved.state, isNot(SideTaskState.open));
    expect(resolved.remaining, isNull);
    expect(resolved.resolution!.solution.last, isNull);
    expect(resolved.resolution!.notes, ['weil', null, null]);
    expect(resolved.resolution!.explanation, contains('GEHEIM'));
    await expectRefusal(choose(shown.id, 0, 0), 409, ApiErrorCode.caseClosed);

    await server.act(console, GameAction.endRound);
    final settled = (await server.settlements(nord)).rounds.single;
    expect(settled.sideTask, resolved);
    expect(settled.cases.map((c) => c.id), isNot(contains(shown.id)));
    expect((await server.console(console)).sideTask, isNull);
    expect(
      (await server.console(console)).companies.single.sideTask,
      resolved.state,
    );
  });

  test('the projection counts the companies that have solved it', () async {
    Future<ProjectedSideTask?> projected() async =>
        ProjectionViewMapper.fromJson(await server.get(ApiPaths.projection))
            .sideTask;

    await open(
      sideTaskTypes.singleWhere((t) => t.kind == SideTaskKind.certAssembly),
    );
    expect(
      await projected(),
      const ProjectedSideTask(title: 'Zertifikat zusammensetzen', solved: 0),
    );
    final shown = (await task())!;
    expect(shown.reward, 10);
    const fromTheRequest = [
      'Name des Inhabers',
      'öffentlicher Schlüssel des Inhabers',
    ];
    final answer = [
      for (final row in (shown.board as ChoiceBoard).rows)
        fromTheRequest.contains(row)
            ? 0
            : row.startsWith('privater')
            ? 2
            : 1,
    ];
    for (final (row, choice) in answer.indexed) {
      await choose(shown.id, row, choice);
    }
    await submit(shown.id, answer);
    expect((await task())!.state, SideTaskState.solved);
    expect((await projected())!.solved, 1);

    await server.act(console, GameAction.endRound);
    expect(await projected(), isNull);
  });

  for (final type in sideTaskTypes.where(
    (type) => type.minRound == 1 && type.kind != SideTaskKind.breakIn,
  )) {
    test('${type.kind.name} gives nothing away before it is closed', () async {
      await open(type);
      final raw = await server.get(ApiPaths.company, token: nord);
      final shown = CompanyViewMapper.fromJson(raw).desk!.sideTask!;
      expect(shown.kind, type.kind);
      expect(shown.resolution, isNull);

      await server.post(ApiPaths.dismissSideTask, {
        'id': shown.id,
      }, token: nord);
      await server.act(console, GameAction.endRound);
      final resolution = (await server.settlements(nord))
          .rounds
          .single
          .sideTask!
          .resolution!;
      expect(resolution.solution, hasLength(shown.answer.length));
      expect(raw, isNot(contains(resolution.explanation)));
    });
  }

  test('its coming and its end after a hold are announced without anyone '
      'asking', () {
    fakeAsync((time) {
      T done<T>(Future<T> future) {
        late T result;
        future.then((value) => result = value);
        time.flushMicrotasks();
        return result;
      }

      const second = Duration(seconds: 1);
      done(
        open(
          const TestTask(SideTaskKind.keyMatch),
          clock: time.getClock(DateTime.utc(2027, 1, 11, 8)),
        ),
      );
      var changes = 0;
      server.service.changes.listen((_) => changes++);
      void hold({required bool held}) => done(
        server.post(
          ApiPaths.consoleHold,
          HoldCompanyRequest(slug: 'nordcert', held: held).toMap(),
          token: console,
        ),
      );

      time.elapse(const Duration(minutes: 2) - second);
      expect(changes, 0);
      time.elapse(second);
      expect(changes, 1);
      expect(done(task()), isNotNull);

      hold(held: true);
      changes = 0;
      time.elapse(const Duration(seconds: 30));
      expect(changes, 0);
      hold(held: false);
      changes = 0;
      time.elapse(const Duration(minutes: 3) - second);
      expect(changes, 0);
      time.elapse(second);
      expect(changes, 1);
      expect(done(task()), isNull);
      done(server.act(console, GameAction.endRound));
    });
  });

  test('one left alone vanishes and stands in the settlement', () async {
    await open(const TestTask(SideTaskKind.keyMatch));
    final id = (await task())!.id;
    await server.post(ApiPaths.dismissSideTask, {'id': id}, token: nord);
    expect(await task(), isNull);

    await server.act(console, GameAction.endRound);
    final settled = (await server.settlements(nord)).rounds.single.sideTask!;
    expect(settled.state, SideTaskState.notWorked);
    expect(settled.resolution!.points, 0);
    expect(settled.resolution!.explanation, isNotEmpty);
  });

  test('another company cannot touch it', () async {
    await open(const TestTask(SideTaskKind.keyMatch));
    final id = (await task())!.id;
    final sued = await server.onboarded('SuedCert', caKey: 'customer');
    await expectRefusal(
      choose(id, 0, 0, token: sued),
      409,
      ApiErrorCode.caseClosed,
    );
    await expectRefusal(
      choose(id, 0, 0, token: 'falsch'),
      401,
      ApiErrorCode.unauthorized,
    );
    expect((await task())!.answer, [null, null, null]);
  });

  test('without a side task the settlement has none', () async {
    await open(const TestTask(SideTaskKind.nameBlitz, minRound: 3));
    expect((await server.console(console)).sideTask, isNull);
    await server.act(console, GameAction.endRound);
    expect((await server.settlements(nord)).rounds.single.sideTask, isNull);
  });

  group('the chain puzzle', () {
    late SideTaskView shown;
    late ChainBoard board;

    setUp(() async {
      await open(const ChainPuzzle());
      shown = (await task())!;
      board = shown.board as ChainBoard;
    });

    Future<Response> check(String certificate, String key) => server.send(
      'POST',
      ApiPaths.sideTaskCheck,
      body: SideTaskCheckRequest(
        id: shown.id,
        certificate: certificate,
        keyCertificate: key,
      ).toJson(),
      token: nord,
    );
    Future<bool> matches(String certificate, String key) async =>
        SideTaskCheckResultMapper.fromJson(
          await (await check(certificate, key)).readAsString(),
        ).matches;

    test('is solved with the signature check and shows the chain', () async {
      final issuers = [
        for (final (index, card) in board.cards.indexed)
          if (await matches(board.certificate.fingerprint, card.fingerprint))
            index,
      ];
      final anchors = [
        for (final (index, card) in board.cards.indexed)
          if (await matches(
            board.cards[issuers.single].fingerprint,
            card.fingerprint,
          ))
            index,
      ];
      await choose(shown.id, 0, issuers.single);
      await choose(shown.id, 1, anchors.single);
      expect(
        (await submit(shown.id, [issuers.single, anchors.single])).statusCode,
        200,
      );

      final view = await server.company(nord);
      expect(view.points, 10);
      final resolution = view.desk!.sideTask!.resolution!;
      expect(resolution.points, 10);
      final chain = resolution.chain!;
      expect(chain.missingAnchor, isNull);
      expect(chain.boxes.map((box) => box.certificate.fingerprint), [
        board.certificate.fingerprint,
        board.cards[issuers.single].fingerprint,
        board.cards[anchors.single].fingerprint,
      ]);
      expect(chain.boxes.expand((box) => box.defects), isEmpty);
    });

    test('is examined further in a pause', () async {
      await server.act(console, GameAction.pauseRound);
      final card = board.cards.first.fingerprint;
      expect(
        (await check(board.certificate.fingerprint, card)).statusCode,
        200,
      );
    });

    test('checks nothing but what is on its board', () async {
      final outside = (await server.company(nord))
          .desk!
          .gate
          .first
          .connection!
          .chain
          .first
          .fingerprint;
      for (final (certificate, key) in [
        (outside, board.cards.first.fingerprint),
        (board.certificate.fingerprint, outside),
      ]) {
        await expectRefusal(
          check(certificate, key),
          400,
          ApiErrorCode.invalidRequest,
        );
      }
    });
  });
}

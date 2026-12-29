import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart'
    show Company, GameConfig, RevocationRules, SideTaskRules;
import 'package:trustnet_server/application/history_view.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';
import 'table.dart';

const _minute = Duration(minutes: 1);

/// What the console shows of all rounds (Bildschirme §4).
void main() {
  test('over HTTP it is for the console only', () async {
    final server = TestServer();
    final company = await server.found('NordCert');
    final console = (await server.login()).token;

    final view = HistoryViewMapper.fromJson(
      await server.get(ApiPaths.consoleHistory, token: console),
    );
    expect(view.companies.single.name, 'NordCert');
    expect(view.companies.single.points, 0);
    expect(view.companies.single.rounds, isEmpty);
    await expectRefusal(
      server.send('GET', ApiPaths.consoleHistory, token: company.token),
      401,
      ApiErrorCode.unauthorized,
    );
  });

  group('the game', () {
    late GameTable table;
    late Company nord;
    late Company sued;

    void open(GameConfig config) {
      table = GameTable(
        config: config,
        sideTaskTypes: const [TestTask(SideTaskKind.keyMatch)],
      );
      nord = table.join('NordCert', 'ca');
      sued = table.join('SuedCert', 'customer');
      table.start();
    }

    CompanyHistory of(Company company) =>
        historyView(table.game).companies
            .firstWhere((history) => history.name == company.name);

    test('has a line per round, the running one last, repeated ones '
        'twice', () {
      open(
        const GameConfig(
          shares: neighboursAtGate,
          sideTasks: SideTaskRules(
            earliest: Duration.zero,
            latest: Duration.zero,
          ),
        ),
      );
      table.goTo(2);
      final request = table.requests(nord).first;
      table.game
        ..buyHint(nord, request.id, 1)
        ..buyHint(nord, request.id, 2);
      final right = request.request.attack != null;
      table.game.refuseRequest(nord, request.id, RefusalReason.rights);
      final second = table.requests(nord).first;
      table.upload(nord, of: second);
      final record = table.game.counterRecordOf(nord);
      final refused = record.refused.last;

      final history = of(nord);
      expect(history.rounds.map((r) => r.round), [1, 2]);
      expect(history.rounds.map((r) => r.running), [false, true]);
      final running = history.rounds.last;
      expect(running.counter.right + running.counter.wrong, 2);
      expect(running.counter.reasons, right ? 1 : 0);
      expect(running.counter.reasonsRight, refused.reasonRight == true ? 1 : 0);
      expect(running.hints, 2);
      expect(running.gate.right, 0);
      expect(running.notice, isFalse);
      expect(running.revokedAfter, isNull);
      expect(running.complaints, 0);
      expect(
        history.points,
        history.rounds.fold(0, (int sum, r) => sum + r.points),
      );
      expect(
        history.points,
        table.game.scores.pointsOf(nord, withRunning: true),
      );
      expect(history.rounds.first.sideTask, SideTaskState.notWorked);
      expect(running.sideTask, isNull);

      table.repeatRound();
      expect(of(nord).rounds.map((r) => r.round), [1, 2, 2]);
      expect(of(nord).rounds.map((r) => r.running), [false, false, true]);
      expect(of(nord).rounds[1].hints, 2);
      expect(of(nord).rounds.last.hints, 0);
    });

    test('a company takes part from the round on in which it got its CA', () {
      open(onlyNeighbours);
      final ost = table.game.found('OstCert');
      expect(of(ost).rounds, isEmpty);
      table.nextRound();
      final west = table.join('WestCert', 'second');
      expect(of(west).rounds.map((r) => r.round), [2]);
      expect(of(ost).rounds, isEmpty);
      table.nextRound();
      expect(of(west).rounds.map((r) => r.round), [2, 3]);
      expect(of(nord).rounds.map((r) => r.round), [1, 2, 3]);
    });

    test('counts complaints that came in, repaired or not', () {
      open(onlyStudents);
      table.goTo(3);
      final issued = table.issueServer(nord, isCa: true);
      expect(issued.defects, isNotEmpty);
      for (var i = 0; i < 40 && nord.counter.complaints.isEmpty; i++) {
        for (final connection in table.connections(sued)) {
          table.judge(
            sued,
            connection,
            Decision.reject,
            RejectionReason.caRight,
          );
        }
        table.wait(const Duration(seconds: 5));
      }
      expect(nord.counter.complaints, isNotEmpty);
      expect(of(nord).rounds.last.complaints, 1);
      expect(of(sued).rounds.last.complaints, 0);
      table.repeatRound();
      expect(of(nord).rounds.last.complaints, 0);
      expect(of(nord).rounds[of(nord).rounds.length - 2].complaints, 1);
    });

    test('says how long the revocation took', () {
      open(
        const GameConfig(
          shares: neighboursAtGate,
          revocation: RevocationRules(latestNotice: _minute),
        ),
      );
      table.goTo(4);
      final stolen = table.issueServer(nord);
      table.wait(_minute);
      expect(of(nord).rounds.last.notice, isTrue);
      expect(of(nord).rounds.last.revokedAfter, isNull);
      final since = table.game.noticeOf(nord)!.since;
      table
        ..wait(_minute)
        ..publish(nord, [stolen.certificate]);
      expect(of(nord).rounds.last.revokedAfter, since + _minute);
      expect(of(sued).rounds.last.revokedAfter, isNull);
      expect(of(sued).rounds.first.notice, isFalse);
      table.repeatRound();
      expect(of(nord).rounds.last.notice, isFalse);
      expect(
        of(nord).rounds[of(nord).rounds.length - 2].revokedAfter,
        since + _minute,
      );
    });
  });
}

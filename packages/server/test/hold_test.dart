import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_shared/trustnet_shared.dart'
    show
        ApiErrorCode,
        Decision,
        KeyOrigin,
        GameAction,
        GameState,
        RefusalReason,
        RejectionReason;

import 'support.dart';
import 'table.dart';

const _minute = Duration(minutes: 1);

/// The facilitator stops a single company (Spielregeln §1).
void main() {
  late GameTable table;
  late Company nord;
  late Company sued;

  void open({GameConfig config = onlyNeighbours, int round = 1}) {
    table = GameTable(config: config);
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    table
      ..start()
      ..goTo(round);
  }

  void hold(Company company) =>
      table.game.holdCompany(company.slug, held: true);
  void release(Company company) {
    table.game
      ..holdCompany(company.slug, held: false)
      ..advance();
  }

  Matcher refused(ApiErrorCode code) =>
      throwsA(isA<Refusal>().having((r) => r.code, 'code', code));
  final notPossible = refused(ApiErrorCode.actionNotPossible);

  Duration? remaining(Company company) =>
      table.game.gateOf(company)!.first.remaining;

  test('its deadlines stand still, the round and the others go on', () {
    open();
    table.wait(_minute);
    hold(nord);
    table.wait(_minute * 4);

    expect(nord.clock.held, isTrue);
    expect(remaining(nord), _minute * 2);
    expect(table.game.gateRecordOf(nord).expired, 0);
    expect(table.game.gateRecordOf(sued).expired, 2);
    expect(table.game.remaining, _minute * 7);

    release(nord);
    table.wait(_minute * 2 - const Duration(seconds: 1));
    expect(table.game.gateRecordOf(nord).expired, 0);
    table.wait(const Duration(seconds: 1));
    expect(table.game.gateRecordOf(nord).expired, 2);
  });

  test('holding it twice or releasing it unasked changes nothing', () {
    open();
    release(nord);
    hold(nord);
    table.wait(_minute);
    hold(nord);
    table.wait(_minute);
    release(nord);
    release(nord);

    expect(remaining(nord), _minute * 3);
    table.wait(_minute);
    expect(remaining(nord), _minute * 2);
    hold(nord);
    table.wait(_minute);
    expect(remaining(nord), _minute * 2);
  });

  test('it can examine, but there is no verdict, no upload, no hint', () {
    open(round: 2);
    final request = table.requests(nord).first;
    final connection = table.connections(nord).first;
    hold(nord);

    expect(() => table.upload(nord), notPossible);
    expect(
      () => table.game.refuseRequest(nord, request.id, RefusalReason.rights),
      notPossible,
    );
    expect(
      () =>
          table.judge(nord, connection, Decision.reject, RejectionReason.chain),
      notPossible,
    );
    expect(() => table.game.buyHint(nord, request.id, 1), notPossible);
    // Examining goes on.
    final leaf = hexWithColons(connection.chain.first.fingerprint);
    table.game.checkSignature(
      nord,
      connection.id,
      certificate: leaf,
      keyOrigin: KeyOrigin.itself,
      keyCertificate: leaf,
      completed: true,
    );
    expect(table.requests(nord), hasLength(2));

    release(nord);
    table.upload(nord);
    expect(table.issued(nord), hasLength(1));
  });

  test('it can publish a list, as in a pause', () {
    open(round: 4);
    hold(nord);
    expect(table.game.revocationPossible(nord), isTrue);
    table.publish(nord);
    expect(nord.revocationList, isNotNull);
  });

  test('a company in its onboarding cannot upload either', () {
    open();
    final late_ = table.game.found('OstCert');
    hold(late_);
    expect(table.game.onboardingPossible(late_), isFalse);
    release(late_);
    expect(table.game.onboardingPossible(late_), isTrue);
  });

  test('no new cases come and the waiting time stands still', () {
    open();
    table.judge(nord, table.connections(nord).first, Decision.trust);
    table.wait(const Duration(seconds: 2));
    hold(nord);
    table.wait(_minute);
    expect(table.connections(nord), hasLength(1));

    release(nord);
    table.wait(const Duration(seconds: 2));
    expect(table.connections(nord), hasLength(1));
    table.wait(const Duration(seconds: 1));
    expect(table.connections(nord), hasLength(2));
  });

  test('the time since its last verdict does not grow', () {
    open();
    table.wait(_minute);
    hold(nord);
    table.wait(_minute * 3);
    expect(table.game.sinceLastVerdict(nord), _minute);
    release(nord);
    table.wait(_minute);
    expect(table.game.sinceLastVerdict(nord), _minute * 2);
  });

  test('it stays stopped across rounds and gets its cases when released', () {
    open();
    table.game.apply(GameAction.endRound);
    hold(nord);
    table.wait(_minute * 10);
    table.game
      ..apply(GameAction.repeatRound)
      ..advance();
    expect(nord.clock.held, isTrue);
    expect(table.connections(nord), isEmpty);
    expect(table.connections(sued), hasLength(2));

    table.wait(_minute * 2);
    release(nord);
    expect(remaining(nord), _minute * 3);
  });

  test('a round can end while it is held, and nothing expires', () {
    open();
    table.wait(_minute * 2);
    hold(nord);
    table.wait(_minute * 10);

    expect(table.game.status.state, GameState.settlement);
    expect(table.game.gateRecordOf(nord).expired, 0);
    expect(table.game.gateRecordOf(nord).open, 0);
  });

  test('the server wakes up for those that are not held', () {
    open();
    expect(table.game.untilNextEvent, _minute * 3);
    hold(nord);
    hold(sued);
    // Half time.
    expect(table.game.untilNextEvent, _minute * 6);
    table.wait(_minute * 2);
    release(sued);
    expect(table.game.untilNextEvent, _minute * 3);
  });

  group('in round 4', () {
    const config = GameConfig(
      shares: neighboursAtGate,
      revocation: RevocationRules(latestNotice: _minute),
    );

    test('its notice waits, and with a pause in between', () {
      open(config: config, round: 4);
      table.issueServer(nord);
      hold(nord);
      table.wait(_minute);
      table.game.apply(GameAction.pauseRound);
      table.wait(_minute * 5);
      table.game.apply(GameAction.resumeRound);
      table.wait(_minute);
      expect(table.game.noticeOf(nord), isNull);

      release(nord);
      table.wait(_minute);
      expect(table.game.noticeOf(nord), isNotNull);
    });

    test('the clock of its notice and the way of the stolen certificate to '
        'the gates stand still', () {
      open(config: config, round: 4);
      final stolen = table.issueServer(nord);
      table.wait(_minute);
      final notice = table.game.noticeOf(nord)!;
      expect(notice.notice.certificate, stolen);
      table.wait(_minute - notice.since);
      hold(nord);
      table.wait(_minute * 4);

      expect(table.game.noticeOf(nord)!.since, _minute);
      expect(notice.notice.presentations, 0);

      release(nord);
      table.wait(_minute);
      table.publish(nord, [stolen.certificate]);
      expect(table.game.noticeOf(nord)!.notice.revokedAfter, _minute * 2);
      expect(
        table.game.scores.pointsOf(nord, withRunning: true),
        greaterThanOrEqualTo(20),
      );
    });

    test('a stolen certificate on its way is not presented meanwhile', () {
      open(config: config, round: 4);
      table
        ..issueServer(nord)
        ..wait(_minute);
      final notice = table.game.noticeOf(nord)!.notice;
      table.wait(_minute * 3 - table.game.noticeOf(nord)!.since);
      final before = notice.presentations;
      hold(nord);
      table.wait(_minute * 4);
      expect(notice.presentations, before);
      release(nord);
      table.wait(_minute * 3);
      expect(notice.presentations, 1);
    });
  });
}

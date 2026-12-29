import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/scoring/scoring_event.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import 'support.dart';
import 'table.dart';

/// Which round comes next and how it is set up (Spielregeln §1).
void main() {
  late GameTable table;
  late Company nord;
  late Company sued;

  void open([GameConfig config = const GameConfig()]) {
    table = GameTable(config: config);
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    table.start();
  }

  Matcher refused(ApiErrorCode code) =>
      throwsA(isA<Refusal>().having((r) => r.code, 'code', code));

  void start(int? round) => table.game
    ..apply(GameAction.startNextRound, round: round)
    ..advance();

  group('the next round', () {
    test('can be any of the game, also after the last one', () {
      open();
      table.game.apply(GameAction.endRound);
      for (final number in [4, 2, 3]) {
        start(number);

        expect(table.game.status.round!.number, number);
        table.game.apply(GameAction.endRound);
      }
      expect(table.game.proposedRound, 4);
      start(4);
      table.game.apply(GameAction.endRound);

      expect(table.game.proposedRound, isNull);
      expect(
        () => table.game.apply(GameAction.startNextRound),
        refused(ApiErrorCode.actionNotPossible),
      );
      for (final number in [0, 5]) {
        expect(
          () => table.game.apply(GameAction.startNextRound, round: number),
          refused(ApiErrorCode.invalidRequest),
        );
      }
      expect(table.game.status.state, GameState.settlement);
    });

    test('is not chosen before the class has decided about an outage', () {
      open(
        const GameConfig(shares: attacksAtGate, trust: TrustValues(start: 1)),
      );
      table
        ..judge(nord, table.connections(nord).first, Decision.trust)
        ..game.apply(GameAction.endRound);

      expect(
        () => table.game.apply(GameAction.startNextRound, round: 3),
        refused(ApiErrorCode.actionNotPossible),
      );
    });

    test('brings the briefings of those skipped but only its own briefing '
        'cases', () {
      open();
      table.game.apply(GameAction.endRound);
      start(3);

      expect(table.game.issuedBriefings.map((b) => b.round), [1, 2, 3]);
      expect(table.game.deskOf(nord), isNull);
      table.game
        ..confirmBriefings(nord, 3)
        ..advance();

      final request = table.requests(nord).single;
      final connection = table.connections(nord).single;
      expect(request.briefing, isTrue);
      expect(request.request.attack, CounterAttack.foreignName);
      expect(connection.briefing, isTrue);
      expect(
        (connection.source as AttackSource).attack,
        GateAttack.wrongTarget,
      );
      passBriefing(table.game, nord, now: table.now);
      expect(table.requests(nord), hasLength(2));
      expect(table.requests(nord).any((r) => r.briefing), isFalse);
    });

    test('brings the attacks of those skipped', () {
      open(const GameConfig(shares: attacksAtGate));
      table.game.apply(GameAction.endRound);
      start(3);
      passBriefing(table.game, nord, now: table.now);

      final seen = <int>{};
      for (var i = 0; i < 12; i++) {
        for (final connection in table.connections(nord)) {
          seen.add((connection.source as AttackSource).attack.round);
          table.judge(nord, connection, Decision.reject, RejectionReason.chain);
        }
        table.wait(const Duration(seconds: 5));
      }
      expect(seen, {1, 2, 3});
    });

    test('lets the trust recover unless it is the same one again', () {
      open(const GameConfig(shares: attacksAtGate));
      for (final connection in table.connections(nord)) {
        table.judge(nord, connection, Decision.trust);
      }
      for (final connection in table.connections(sued)) {
        table.judge(sued, connection, Decision.trust);
      }
      table.game.apply(GameAction.endRound);
      final after = table.game.scores.trust.now;
      start(1);
      expect(table.game.scores.trust.now, after);
      table.game.apply(GameAction.endRound);
      start(3);
      expect(table.game.scores.trust.now, after + 150);
    });

    test('before round 4 lets notices and stolen certificates rest', () {
      open(
        const GameConfig(
          shares: neighboursAtGate,
          revocation: RevocationRules(latestNotice: Duration(minutes: 1)),
        ),
      );
      table.goTo(4);
      table
        ..issueServer(nord)
        ..wait(const Duration(minutes: 1));
      final notice = table.game.noticeOf(nord)!.notice;
      table.game.apply(GameAction.endRound);
      start(2);
      passBriefing(table.game, nord, now: table.now);
      passBriefing(table.game, sued, now: table.now, caKey: 'customer');

      expect(table.game.noticeOf(nord), isNull);
      expect(table.game.revocationPossible(nord), isFalse);
      table.wait(const Duration(minutes: 4));
      expect(notice.presentations, 0);
      table.game.apply(GameAction.endRound);
      expect(
        table.game.scores.settled.last.eventsOf(nord),
        everyElement(isNot(isA<NoticeSettled>())),
      );
      expect(notice.open, isTrue);

      start(4);
      expect(table.game.noticeOf(nord)?.notice, notice);
    });
  });

  group('the settings', () {
    GameSettings settings({
      int minutes = 12,
      SideTaskMode sideTasks = SideTaskMode.single,
    }) => GameSettings(
      difficulty: Difficulty.normal,
      roundMinutes: minutes,
      sideTasks: sideTasks,
    );

    test('come from the configuration at first', () {
      open(
        const GameConfig(
          roundDuration: Duration(minutes: 20),
          sideTasks: SideTaskRules(mode: SideTaskMode.off),
        ),
      );
      expect(
        table.game.settings,
        settings(minutes: 20, sideTasks: SideTaskMode.off),
      );
    });

    test('change the length of the next round only', () {
      open();
      expect(
        () => table.game.changeSettings(settings(minutes: 20)),
        refused(ApiErrorCode.actionNotPossible),
      );
      table.game
        ..apply(GameAction.endRound)
        ..changeSettings(settings(minutes: 20))
        ..apply(GameAction.repeatRound);

      expect(table.game.status.round!.remaining, const Duration(minutes: 20));
    });

    test('keep a round within its limits', () {
      open();
      table.game.apply(GameAction.endRound);
      for (final minutes in [4, 61, 0, -5]) {
        expect(
          () => table.game.changeSettings(settings(minutes: minutes)),
          refused(ApiErrorCode.invalidRequest),
        );
      }
      expect(table.game.settings, settings());
      for (final minutes in [5, 60]) {
        table.game.changeSettings(settings(minutes: minutes));
        expect(table.game.settings.roundMinutes, minutes);
      }
    });

    test('leave room for an urgent notice in the shortest round', () {
      open(const GameConfig(shares: neighboursAtGate));
      table
        ..goTo(3)
        ..game.apply(GameAction.endRound)
        ..game.changeSettings(settings(minutes: 5));
      start(4);
      for (final (company, caKey) in [(nord, 'ca'), (sued, 'customer')]) {
        passBriefing(table.game, company, now: table.now, caKey: caKey);
        table.issueServer(company);
      }
      table.wait(
        const Duration(minutes: 1) -
            (const Duration(minutes: 5) - table.game.remaining!),
      );

      // After it the certificate still has a minute in circulation.
      for (final company in [nord, sued]) {
        expect(table.game.noticeOf(company), isNotNull);
      }
    });
  });
}

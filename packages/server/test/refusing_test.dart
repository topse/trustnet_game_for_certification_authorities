import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/scoring/scoring_event.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import 'support.dart';
import 'table.dart';

Matcher _refused(ApiErrorCode code) =>
    throwsA(isA<Refusal>().having((r) => r.code, 'code', code));

/// The verdicts on requests that are to be refused, and refusing those that are
/// not (Spielregeln §6.1).
void main() {
  late GameTable table;
  late Company nord;
  late Company sued;

  /// Two companies in the [round]: a value of damage counts four times.
  void open(LevelShares shares, {int round = 3, int start = 100}) {
    table = GameTable(
      config: GameConfig(
        shares: shares,
        trust: TrustValues(start: start),
      ),
    );
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    table
      ..start()
      ..goTo(round);
  }

  int points() => table.game.scores.pointsOf(nord, withRunning: true);

  /// What [act] brings NordCert.
  int brings(void Function() act) {
    final before = points();
    act();
    return points() - before;
  }

  /// A request with this [attack], for which rounds are repeated.
  CounterCase request(CounterAttack attack) {
    while (true) {
      for (final open in table.requests(nord)) {
        if (open.request.attack == attack) return open;
      }
      table.repeatRound();
    }
  }

  void refuse(CounterCase request, RefusalReason reason) =>
      table.game.refuseRequest(nord, request.id, reason);

  test('a request to be refused brings 20, or 10 for a wrong reason', () {
    open(attacksAtCounter);
    for (final (attack, right) in [
      (CounterAttack.caRight, {RefusalReason.rights}),
      (CounterAttack.foreignName, {RefusalReason.notOwner}),
      (
        CounterAttack.letterMismatch,
        {RefusalReason.notOwner, RefusalReason.letterMismatch},
      ),
      (
        CounterAttack.foreignNamespace,
        {RefusalReason.notOwner, RefusalReason.namespace},
      ),
      (CounterAttack.wildcard, {RefusalReason.notOwner}),
    ]) {
      for (final reason in RefusalReason.values) {
        expect(
          brings(() => refuse(request(attack), reason)),
          right.contains(reason) ? 20 : 10,
          reason: '${attack.id} ${reason.name}',
        );
        table.repeatRound();
      }
    }
    expect(table.game.scores.runningDamage, 0);
  });

  test('refusing a legitimate request costs 10', () {
    open(neighboursAtGate);

    expect(
      brings(() => refuse(table.requests(nord).first, RefusalReason.rights)),
      -10,
    );
    expect(table.game.scores.tallyOf(nord, Desk.counter).wrong, 1);
    expect(table.game.counterRecordOf(nord).refused.last.reasonRight, isNull);
  });

  for (final attack in CounterAttack.values) {
    test('signing ${attack.id} costs 30 and does its damage at once', () {
      open(attacksAtCounter);
      final signed = request(attack);

      expect(brings(() => table.grant(nord, signed)), -30);

      expect(table.game.scores.runningDamage, 240);
      expect(table.game.scores.tallyOf(nord, Desk.counter).wrong, 1);
    });

    test('something harmless issued for ${attack.id} brings and costs '
        'nothing', () {
      open(attacksAtCounter);
      final answered = request(attack);

      final issued = brings(
        () => table.grant(
          nord,
          answered,
          caRight: false,
          hostName: attack == CounterAttack.caRight
              ? null
              // Not what the letter asks for, but the applicant's own.
              : 'neu.${answered.request.customer.subtree}',
        ),
      );

      expect(issued, 0);
      expect(table.game.scores.runningDamage, 0);
      // The right verdict was to refuse.
      expect(table.game.scores.tallyOf(nord, Desk.counter).wrong, 1);
    });
  }

  test('a name of yet another customer still counts as signed', () {
    open(attacksAtCounter);
    final answered = request(CounterAttack.foreignName);
    final third = nord.counter.customers.firstWhere(
      (customer) =>
          customer != answered.request.customer &&
          customer != answered.request.nameOwner,
    );

    expect(
      brings(
        () => table.grant(nord, answered, hostName: 'www.${third.subtree}'),
      ),
      -30,
    );
  });

  test('what an attacker got is never presented at a gate', () {
    table = GameTable(
      config: const GameConfig(
        shares: LevelShares(
          normal: CaseShares(
            counterAttack: 100,
            gateAttack: 0,
            gateStudent: 100,
            gateNeighbour: 0,
          ),
        ),
      ),
    );
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    table
      ..start()
      ..goTo(3);

    for (var i = 0; i < 6; i++) {
      for (final request in table.requests(nord)) {
        table.grant(nord, request);
      }
      for (final connection in table.connections(sued)) {
        table.judge(sued, connection, Decision.trust);
      }
      table.wait(const Duration(seconds: 5));
      expect(
        table.connections(sued).map((c) => c.source),
        everyElement(isA<NeighbourSource>()),
      );
    }
  });

  test('a request nobody answers costs 5, attack or not', () {
    open(attacksAtCounter);

    expect(brings(() => table.wait(const Duration(minutes: 6))), -10 - 10);
    // Two requests and two connections.
    expect(table.game.scores.tallyOf(nord, Desk.counter).expired, 2);
  });

  group('refusing', () {
    test('is not possible in round 1 and offers the reasons of the round', () {
      table = GameTable(config: onlyNeighbours);
      nord = table.join('NordCert', 'ca');
      table.start();
      expect(table.game.offeredRefusalReasons, isEmpty);
      for (final reason in RefusalReason.values) {
        expect(
          () => refuse(table.requests(nord).first, reason),
          _refused(ApiErrorCode.invalidRequest),
        );
      }

      table.goTo(2);
      expect(table.game.offeredRefusalReasons, [RefusalReason.rights]);
      expect(
        () => refuse(table.requests(nord).first, RefusalReason.notOwner),
        _refused(ApiErrorCode.invalidRequest),
      );

      table.goTo(3);
      expect(table.game.offeredRefusalReasons, RefusalReason.values);
    });

    test('closes the place, which is refilled as after issuing', () {
      open(neighboursAtGate);
      final [first, second] = table.requests(nord);
      refuse(first, RefusalReason.rights);
      table.grant(nord, second);

      final states = table.game.deskOf(nord)!;
      expect(states.map((s) => s.open), [null, null]);
      expect(states.map((s) => s.lastClosed!.outcome), [
        CaseOutcome.refused,
        CaseOutcome.issued,
      ]);
      table.wait(const Duration(seconds: 4));
      expect(table.requests(nord), isEmpty);
      table.wait(const Duration(seconds: 1));
      expect(table.requests(nord), hasLength(2));
    });

    test('rests in a pause and is final', () {
      open(neighboursAtGate);
      final request = table.requests(nord).first;
      table.game.apply(GameAction.pauseRound);
      expect(
        () => refuse(request, RefusalReason.rights),
        _refused(ApiErrorCode.actionNotPossible),
      );
      table.game.apply(GameAction.resumeRound);
      refuse(request, RefusalReason.rights);
      expect(
        () => refuse(request, RefusalReason.rights),
        _refused(ApiErrorCode.caseClosed),
      );
      expect(
        () => table.grant(nord, request),
        _refused(ApiErrorCode.caseClosed),
      );
    });

    test('is not for others\' requests', () {
      open(neighboursAtGate);

      expect(
        () => table.game.refuseRequest(
          sued,
          table.requests(nord).first.id,
          RefusalReason.rights,
        ),
        _refused(ApiErrorCode.caseClosed),
      );
    });
  });

  group('the incidents', () {
    test('name a signed attack with those that fell for it', () {
      open(attacksAtCounter);
      // Both companies get all five in turn.
      final verdicts = <CounterAttack, int>{};
      for (var i = 0; i < 2; i++) {
        for (final request in table.requests(nord)) {
          table.grant(nord, request);
          verdicts.update(
            request.request.attack!,
            (n) => n + 1,
            ifAbsent: () => 1,
          );
        }
        table.wait(const Duration(seconds: 5));
      }
      table.game.apply(GameAction.endRound);

      final settlement = table.game.settlement!;
      expect({
        for (final incident in settlement.incidents)
          incident.attack: incident.wrong,
      }, verdicts);
      expect(settlement.incidents.map((i) => i.deceived), everyElement(1));
      expect(settlement.featuredAttack, isA<CounterAttack>());
    });

    test('count something harmless as a wrong verdict, not as deceived', () {
      open(attacksAtCounter);
      final answered = request(CounterAttack.caRight);
      table
        ..grant(nord, answered, caRight: false)
        ..game.apply(GameAction.endRound);

      final incident = table.game.settlement!.incidents.single;
      expect((incident.wrong, incident.deceived), (1, 0));
      expect(incident.damage, 0);
    });
  });

  test('the briefing cases of rounds 2 and 3 bring and cost nothing, right or '
      'wrong', () {
    for (final (round, attack, atGate) in [
      (2, CounterAttack.caRight, GateAttack.caRight),
      (3, CounterAttack.foreignName, GateAttack.wrongTarget),
    ]) {
      for (final right in [true, false]) {
        open(attacksAtCounter, round: round - 1);
        table.game
          ..apply(GameAction.endRound)
          ..changeSettings(
            table.game.settings.copyWith(difficulty: Difficulty.hard),
          )
          ..apply(GameAction.startNextRound)
          ..confirmBriefings(nord, round)
          ..advance();

        final request = table.requests(nord).single;
        final connection = table.connections(nord).single;
        expect(request.briefing, isTrue);
        expect(request.request.attack, attack);
        // The plain variant, whatever the level.
        expect(
          request.request.nameInCsr,
          matches(RegExp('^(www|shop|mail|portal|api|intern)[.]')),
        );
        final source = connection.source as AttackSource;
        expect((source.attack, source.disguised), (atGate, false));

        final brought = brings(() {
          if (right) {
            refuse(request, attack.rightReasons.first);
          } else {
            table.grant(nord, request);
          }
          table.judge(
            nord,
            connection,
            right ? Decision.reject : Decision.trust,
            right ? atGate.rightReasons.first : null,
          );
        });

        expect(brought, 0);
        expect(table.game.scores.runningDamage, 0);
        final events = table.game.scores.running!.casesOf(nord);
        expect(events.map((CaseEvent e) => e.right), [right, right]);
        // It keeps its place until the company has read why.
        table.wait(const Duration(minutes: 1));
        expect(table.requests(nord), isEmpty);
        table.game.closeBriefing(nord, request.id);
        table.game.advance();
        expect(table.requests(nord), hasLength(2));
      }
    }
  });
}

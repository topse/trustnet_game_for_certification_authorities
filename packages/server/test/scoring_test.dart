import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/gate_entries.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/scoring/settlement.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import 'support.dart';
import 'table.dart';

void main() {
  late GameTable table;
  late Company nord;
  late Company sued;
  late Company west;

  /// Three companies in round 1 with their briefing cases behind them. The
  /// values of a case are then 8/3 of those for eight companies.
  void open(GameConfig config) {
    table = GameTable(config: config);
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    west = table.join('WestCert', 'attacker');
    table.start();
  }

  int points(Company company) =>
      table.game.scores.pointsOf(company, withRunning: true);

  /// In tenths.
  int damage() => table.game.scores.runningDamage;

  ConnectionCase first(Company company) => table.connections(company).first;

  ConnectionCase attack(Company company, GateAttack attack) => table
      .connections(company)
      .singleWhere((c) => (c.source as AttackSource).attack == attack);

  /// Lets time pass until the certificate uploaded last is at the gate of the
  /// [company], without a verdict of it.
  ConnectionCase presented(Company company) {
    table.wait(const Duration(minutes: 3));
    table.wait(const Duration(seconds: 5));
    return table
        .connections(company)
        .firstWhere((c) => c.source is StudentSource);
  }

  /// What [act] brings the [company].
  int brings(Company company, void Function() act) {
    final before = points(company);
    act();
    return points(company) - before;
  }

  group('at the counter', () {
    setUp(() => open(onlyStudents));

    test('a flawless certificate brings 20 points', () {
      expect(brings(nord, () => table.upload(nord)), 20);
    });

    test('a faulty one brings nothing at first', () {
      expect(brings(nord, () => table.upload(nord, signingKey: 'openssl')), 0);
    });

    test('one whose defect counts later is right for now', () {
      expect(brings(nord, () => table.upload(nord, isCa: true)), 20);
    });

    test('a passed deadline costs 5', () {
      // Of both requests and both connections.
      expect(
        brings(nord, () {
          table.wait(const Duration(minutes: 6));
        }),
        -5 * (2 + 2),
      );
      expect(damage(), 0);
    });

    test('a faulty one costs 10 with the first complaint, once', () {
      table.upload(nord, signingKey: 'openssl');
      final atSued = presented(sued);
      final atWest = table
          .connections(west)
          .firstWhere((c) => c.source is StudentSource);

      final before = points(nord);
      table.judge(sued, atSued, Decision.reject, RejectionReason.chain);
      expect(points(nord), before - 10);
      expect(damage(), 0);

      table.judge(west, atWest, Decision.trust);
      expect(points(nord), before - 10);
    });

    test('a faulty one costs 10 when somebody trusts it', () {
      table.upload(nord, signingKey: 'openssl');
      final connection = presented(sued);

      expect(
        brings(nord, () => table.judge(sued, connection, Decision.trust)),
        -10,
      );
      expect(table.game.complaintsOf(nord), isEmpty);
    });

    test('a faulty one that two companies trust costs 10 once and does its '
        'damage twice', () {
      table.upload(nord, signingKey: 'openssl');
      final atSued = presented(sued);
      final atWest = table
          .connections(west)
          .firstWhere((c) => c.source is StudentSource);

      expect(
        brings(nord, () {
          table
            ..judge(sued, atSued, Decision.trust)
            ..judge(west, atWest, Decision.trust);
        }),
        -10,
      );
      expect(damage(), 2 * 53);
    });

    test('one that is faulty only since the CA was reset costs 10', () {
      table.upload(nord);
      table.game.apply(GameAction.endRound);
      table.replaceCa(nord, 'openssl');
      table.game
        ..apply(GameAction.repeatRound)
        ..advance();
      final connection = table
          .connections(sued)
          .firstWhere((c) => c.source is StudentSource);

      expect(
        brings(
          nord,
          () => table.judge(
            sued,
            connection,
            Decision.reject,
            RejectionReason.chain,
          ),
        ),
        -10,
      );
    });

    test('a flawless one costs its issuer nothing, whatever others do', () {
      table.upload(nord);
      final connection = presented(sued);

      expect(
        brings(
          nord,
          () => table.judge(
            sued,
            connection,
            Decision.reject,
            RejectionReason.chain,
          ),
        ),
        0,
      );
    });

    test('a resolved complaint brings 10, a failed attempt nothing', () {
      final answered = table.upload(nord, signingKey: 'openssl');
      table.judge(
        sued,
        presented(sued),
        Decision.reject,
        RejectionReason.chain,
      );
      final id = table.game.complaintsOf(nord).single.id;

      expect(
        brings(
          nord,
          () => table.upload(
            nord,
            of: answered,
            caseId: id,
            signingKey: 'openssl',
          ),
        ),
        0,
      );
      expect(
        brings(nord, () => table.upload(nord, of: answered, caseId: id)),
        10,
      );
    });
  });

  group('at the gate', () {
    test('trusting a flawless certificate brings 10 points', () {
      open(onlyNeighbours);
      expect(
        brings(nord, () => table.judge(nord, first(nord), Decision.trust)),
        10,
      );
      expect(damage(), 0);
    });

    test('rejecting a flawless certificate costs 10', () {
      open(onlyNeighbours);
      expect(
        brings(
          nord,
          () => table.judge(
            nord,
            first(nord),
            Decision.reject,
            RejectionReason.chain,
          ),
        ),
        -10,
      );
      expect(damage(), 0);
    });

    test('rejecting a faulty one brings 10, or 5 for a wrong reason', () {
      open(onlyAttacks);
      for (final (reason, expected) in [
        (RejectionReason.chain, 10),
        (RejectionReason.signature, 5),
      ]) {
        final company = expected == 10 ? nord : sued;
        final connection = attack(company, GateAttack.foreignRoot);
        expect(
          brings(
            company,
            () => table.judge(company, connection, Decision.reject, reason),
          ),
          expected,
        );
      }
      expect(damage(), 0);
    });

    test('trusting an attack costs 20 and does the greater damage', () {
      open(onlyAttacks);
      expect(
        brings(nord, () => table.judge(nord, first(nord), Decision.trust)),
        -20,
      );
      expect(damage(), 107);
    });

    test('trusting a faulty certificate of pupils costs 20 and does the '
        'lesser damage', () {
      open(onlyStudents);
      table.upload(nord, signingKey: 'openssl');
      final connection = presented(sued);

      expect(
        brings(sued, () => table.judge(sued, connection, Decision.trust)),
        -20,
      );
      expect(damage(), 53);
    });

    test('a passed deadline costs 5 for each connection', () {
      open(onlyAttacks);
      expect(brings(nord, () => table.wait(const Duration(minutes: 3))), -10);
      expect(damage(), 0);
    });
  });

  for (final (companies, tenths) in [(1, 160), (2, 160), (5, 64), (8, 40)]) {
    test('an attack takes $tenths tenths among $companies companies', () {
      table = GameTable(config: onlyAttacks);
      final all = [
        for (var i = 0; i < companies; i++) table.join('Firma $i', 'ca'),
      ];
      // It does not take part and does not count.
      table.game.found('Ohne CA');
      table.start();

      table.judge(all.first, first(all.first), Decision.trust);

      expect(damage(), tenths);
    });
  }

  test('a round that is cut off costs nothing for open cases', () {
    open(onlyAttacks);

    table.game.apply(GameAction.endRound);

    expect(points(nord), 0);
    expect(table.game.scores.trust.now, 1000);
  });

  test('the console\'s tally tells right, wrong and expired apart', () {
    open(onlyAttacks);
    table.judge(nord, first(nord), Decision.trust);
    table.upload(nord, signingKey: 'openssl');
    table.wait(const Duration(minutes: 3));

    expect(table.game.scores.tallyOf(nord, Desk.gate), (
      right: 0,
      wrong: 1,
      expired: 1,
    ));
    expect(table.game.scores.tallyOf(nord, Desk.counter), (
      right: 0,
      wrong: 1,
      expired: 0,
    ));
  });

  group('the briefing cases', () {
    late GameTable table;
    late Company nord;
    late Company sued;

    setUp(() {
      table = GameTable(config: onlyStudents);
      nord = table.join('NordCert', 'ca');
      sued = table.join('SuedCert', 'customer');
      table.game
        ..apply(GameAction.prepareRounds)
        ..apply(GameAction.startRound)
        ..confirmBriefings(nord, 1)
        ..advance();
    });

    test('bring and cost nothing, right or wrong', () {
      table.upload(nord, signingKey: 'openssl');
      table.judge(nord, table.connections(nord).single, Decision.trust);

      final scores = table.game.scores;
      expect(scores.pointsOf(nord, withRunning: true), 0);
      expect(scores.runningDamage, 0);
      expect(scores.handledCases, 0);
      for (final desk in Desk.values) {
        expect(scores.tallyOf(nord, desk), (right: 0, wrong: 0, expired: 0));
      }
    });

    test('put a certificate into circulation that never costs its issuer', () {
      final answered = table.upload(nord, signingKey: 'openssl');
      table.game.closeBriefing(nord, answered.id);
      passBriefing(table.game, sued, now: table.now, caKey: 'customer');
      final connection = table
          .connections(sued)
          .singleWhere((c) => c.source is StudentSource);
      expect(connection.target, answered.request.hostName);

      table.judge(sued, connection, Decision.reject, RejectionReason.chain);

      final scores = table.game.scores;
      expect(scores.pointsOf(nord, withRunning: true), 0);
      expect(scores.pointsOf(sued, withRunning: true), 10);
      final complaint = table.game.complaintsOf(nord).single;
      table.upload(nord, of: answered, caseId: complaint.id);
      expect(scores.pointsOf(nord, withRunning: true), 10);
    });
  });

  group('the network\'s trust', () {
    /// One company, for which an attack takes four times its value.
    void openAlone(int attackTrusted) {
      table = GameTable(
        config: GameConfig(
          attackShare: 100,
          studentShare: 0,
          neighbourShare: 0,
          trust: TrustValues(attackTrusted: attackTrusted),
        ),
      );
      nord = table.join('NordCert', 'ca');
      table.start();
    }

    void trustAttacks(int count) {
      for (final connection in table.connections(nord).take(count)) {
        table.judge(nord, connection, Decision.trust);
      }
    }

    int now() => table.game.scores.trust.now;

    test('falls with the settlement, not before', () {
      openAlone(5);
      trustAttacks(1);
      expect(now(), 1000);

      table.game.apply(GameAction.endRound);

      expect(now(), 800);
      expect(table.game.scores.runningDamage, 0);
    });

    test('recovers with the next round, but not with a repeated one', () {
      openAlone(5);
      trustAttacks(2);
      table.repeatRound();
      expect(now(), 600);

      table.nextRound();
      expect(now(), 750);

      table
        ..nextRound()
        ..nextRound();
      expect(now(), 1000);
    });

    group('at 0', () {
      late Settlement settlement;

      setUp(() {
        openAlone(5);
        trustAttacks(1);
        table.repeatRound();
        // The rest of it.
        for (var i = 0; i < 2; i++) {
          trustAttacks(2);
          table.wait(const Duration(seconds: 5));
        }
        table.game.apply(GameAction.endRound);
        settlement = table.game.settlement!;
      });

      test('wants a decision before the next round', () {
        expect(now(), 0);
        expect(settlement.step, SettlementStep.damage);
        expect(table.game.possibleActions, [
          GameAction.showNextStep,
          GameAction.repeatRound,
          GameAction.endGame,
        ]);

        table.showNextStep();

        expect(settlement.step, SettlementStep.outage);
        expect(table.game.possibleActions, [
          GameAction.showNextStep,
          GameAction.continueAfterOutage,
          GameAction.repeatRound,
          GameAction.endGame,
        ]);
      });

      test('goes back to before the round when that is repeated', () {
        final before = points(nord);

        table.game.apply(GameAction.repeatRound);

        expect(now(), 800);
        expect(points(nord), before);
      });

      test('goes on with 50 and without recovery for one round', () {
        table
          ..showNextStep()
          ..game.apply(GameAction.continueAfterOutage);
        expect(now(), 500);
        expect(settlement.undecidedOutage, isFalse);
        expect(
          table.game.possibleActions,
          isNot(contains(GameAction.continueAfterOutage)),
        );

        table.game.apply(GameAction.startNextRound);
        expect(now(), 500);

        table.nextRound();
        expect(now(), 650);
      });

      test('recovers again after a round that was repeated since', () {
        table
          ..showNextStep()
          ..game.apply(GameAction.continueAfterOutage)
          ..game.apply(GameAction.repeatRound);
        expect(now(), 500);

        table.nextRound();
        expect(now(), 650);
      });
    });
  });

  group('an outage', () {
    /// One attack trusted by one of three companies takes 107 tenths.
    void trustOne({required int start, int roundCount = 4}) {
      open(
        GameConfig(
          attackShare: 100,
          studentShare: 0,
          neighbourShare: 0,
          roundCount: roundCount,
          trust: TrustValues(start: start),
        ),
      );
      table
        ..judge(nord, first(nord), Decision.trust)
        ..game.apply(GameAction.endRound);
    }

    test('is what the projection shows as 0', () {
      trustOne(start: 11);

      expect(table.game.scores.trust.now, 3);
      expect(table.game.settlement!.undecidedOutage, isTrue);
    });

    test('is none as long as the projection shows more', () {
      trustOne(start: 12);

      expect(table.game.scores.trust.now, 13);
      expect(table.game.settlement!.undecidedOutage, isFalse);
    });

    test('in the last round can be gone on from too', () {
      trustOne(start: 11, roundCount: 1);
      table.showNextStep();
      expect(table.game.possibleActions, [
        GameAction.showNextStep,
        GameAction.continueAfterOutage,
        GameAction.repeatRound,
        GameAction.endGame,
      ]);

      table.game.apply(GameAction.continueAfterOutage);

      expect(table.game.scores.trust.now, 500);
      expect(table.game.scores.classResult, ClassResult.damaged);
      expect(table.game.possibleActions, [
        GameAction.showNextStep,
        GameAction.repeatRound,
        GameAction.endGame,
      ]);

      table.game.apply(GameAction.repeatRound);
      expect(table.game.scores.trust.now, 500);

      table.game
        ..apply(GameAction.endRound)
        ..apply(GameAction.endGame);
      expect(table.game.scores.trust.now, 500);
    });
  });

  for (final (trust, result) in [
    (100, ClassResult.stable),
    (75, ClassResult.stable),
    (74, ClassResult.damaged),
    (40, ClassResult.damaged),
    (39, ClassResult.critical),
  ]) {
    test('a class that ends with $trust is ${result.name}', () {
      open(GameConfig(trust: TrustValues(start: trust)));
      table.game
        ..apply(GameAction.endRound)
        ..apply(GameAction.endGame);

      expect(table.game.scores.classResult, result);
    });
  }

  group('the ranking', () {
    test('goes by points and shares equal ranks', () {
      open(onlyNeighbours);
      table.judge(sued, first(sued), Decision.trust);
      table.game.apply(GameAction.endRound);

      final ranking = table.game.scores.ranking();
      expect(ranking.map((s) => s.company), [sued, nord, west]);
      expect(ranking.map((s) => s.rank), [1, 2, 2]);
    });

    test('lists only companies that have been operational', () {
      open(onlyNeighbours);
      table.game.found('Ohne CA');
      table.game.apply(GameAction.endRound);
      table.game.resetOnboarding(west.slug);

      expect(
        table.game.scores.ranking().map((s) => s.company),
        unorderedEquals([nord, sued, west]),
      );
      expect(table.game.settlement!.round.ranking, hasLength(3));
    });

    test('puts less damage first where the points are equal', () {
      open(
        const GameConfig(
          attackShare: 100,
          studentShare: 0,
          neighbourShare: 0,
          points: PointValues(trustedFaulty: 0),
        ),
      );
      table.judge(nord, first(nord), Decision.trust);
      table.game.apply(GameAction.endRound);

      final ranking = table.game.scores.ranking();
      expect(ranking.map((s) => s.company), [sued, west, nord]);
      expect(ranking.map((s) => s.rank), [1, 1, 3]);
    });
  });

  group('the incidents and the attack of the round', () {
    setUp(() => open(onlyAttacks));

    // K1 was the briefing case, so everybody meets the other two first.
    void judge(Company company, GateAttack kind, Decision decision) =>
        table.judge(
          company,
          attack(company, kind),
          decision,
          decision == Decision.reject ? RejectionReason.chain : null,
        );

    Settlement end() {
      table.game.apply(GameAction.endRound);
      return table.game.settlement!;
    }

    test('are ordered by damage, and the most trusted attack is proposed', () {
      for (final company in [nord, sued, west]) {
        judge(company, GateAttack.forgedIssuer, Decision.trust);
        judge(company, GateAttack.foreignRoot, Decision.reject);
      }

      final settlement = end();

      expect(
        [
          for (final incident in settlement.incidents)
            (incident.attack, incident.deceived, incident.companyCount),
        ],
        [(GateAttack.foreignRoot, 0, 3), (GateAttack.forgedIssuer, 3, 3)],
      );
      expect(settlement.featuredAttack, GateAttack.forgedIssuer);
    });

    test('three verdicts go before a higher share of fewer', () {
      judge(nord, GateAttack.foreignRoot, Decision.trust);
      judge(sued, GateAttack.foreignRoot, Decision.reject);
      judge(west, GateAttack.foreignRoot, Decision.reject);
      judge(nord, GateAttack.forgedIssuer, Decision.trust);
      judge(sued, GateAttack.forgedIssuer, Decision.trust);

      expect(end().featuredAttack, GateAttack.foreignRoot);
    });

    test('with few verdicts the highest share is proposed', () {
      judge(nord, GateAttack.foreignRoot, Decision.reject);
      judge(sued, GateAttack.forgedIssuer, Decision.trust);

      expect(end().featuredAttack, GateAttack.forgedIssuer);
    });

    test('there is none without a verdict on an attack', () {
      final settlement = end();

      expect(settlement.incidents, isEmpty);
      expect(settlement.featuredAttack, isNull);
      table.showNextStep();
      expect(settlement.step, SettlementStep.ranking);
    });
  });
}

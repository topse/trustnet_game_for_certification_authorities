import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/sidetasks/break_in.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_type.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import 'support.dart';
import 'table.dart';

const _minute = Duration(minutes: 1);
const _second = Duration(seconds: 1);

/// Companies against each other (Spielregeln §14.6 and §14.7).
void main() {
  late GameTable table;
  late List<Company> companies;

  /// The side task comes two minutes after the start.
  void open({
    int count = 2,
    List<SideTaskType> types = const [
      TestTask(SideTaskKind.keyMatch),
      TestTask(SideTaskKind.chainPuzzle),
      TestTask(SideTaskKind.certAssembly),
      TestTask(SideTaskKind.templateBuild),
    ],
    int seed = 1,
    SideTaskMode mode = SideTaskMode.duel,
    SideTaskRules? rules,
  }) {
    table = GameTable(
      config: GameConfig(
        shares: neighboursAtGate,
        sideTasks:
            rules ??
            SideTaskRules(
              mode: mode,
              earliest: _minute * 2,
              latest: _minute * 2,
            ),
      ),
      sideTaskTypes: types,
      seed: seed,
    );
    const keys = ['ca', 'customer', 'second', 'other_ca', 'openssl'];
    companies = [
      for (var i = 0; i < count; i++)
        table.join('Firma ${'ABCDEFGH'[i]}', keys[i % keys.length]),
    ];
    table.start();
  }

  Matcher refused(ApiErrorCode code) =>
      throwsA(isA<Refusal>().having((r) => r.code, 'code', code));

  SideTask? on(Company company) => table.game.sideTaskOf(company)?.task;
  SideTask last(Company company) =>
      table.game.scores.rounds.last.sideTasks[company]!;
  int points(Company company) => table.game.scores.pointsOf(company);
  int booked(Company company) =>
      table.game.scores.pointsOf(company, withRunning: true);

  void hand(Company company, List<int> answer) {
    final task = on(company)!;
    for (final (row, choice) in answer.indexed) {
      table.game.chooseInSideTask(company, task.id, row, choice);
    }
    table.game
      ..submitSideTask(company, task.id, answer)
      ..advance();
  }

  void solve(Company company, {bool right = true}) {
    final solution = on(company)!.instance.solution;
    final choices = on(company)!.instance.choices;
    hand(company, [
      for (final (row, choice) in solution.indexed)
        right || row > 0 ? choice ?? 0 : ((choice ?? 0) + 1) % choices[row],
    ]);
  }

  group('groups:', () {
    for (final (count, sizes) in [
      (2, [2]),
      (3, [3]),
      (4, [2, 2]),
      (5, [2, 3]),
      (8, [2, 2, 2, 2]),
    ]) {
      test('$count companies play in groups of $sizes', () {
        open(count: count);
        table.wait(_minute * 2);
        final drawn = {
          for (final company in companies)
            identityHashCode(last(company).group): last(company).group!,
        }.values;
        expect(
          drawn.map((group) => group.companies.length).toList()..sort(),
          sizes,
        );
        expect(
          drawn.expand((group) => group.companies),
          unorderedEquals(companies),
        );
      });
    }

    test('nobody meets the same opponent again while that is possible', () {
      for (var seed = 0; seed < 10; seed++) {
        open(count: 4, seed: seed);
        final met = <String>[];
        for (var round = 0; round < 4; round++) {
          if (round > 0) {
            table.nextRound();
          }
          table.wait(_minute * 2);
          met.add(
            last(companies.first).group!
                .opponentsOf(companies.first)
                .single
                .name,
          );
        }
        // The fourth round has to repeat one of three.
        expect(met.take(3).toSet(), hasLength(3));
      }
    });

    test('a single company plays on its own', () {
      open(count: 1);
      table.wait(_minute * 2);
      expect(on(companies.single)!.group, isNull);
      solve(companies.single);
      expect(points(companies.single), 10);
    });

    test('without the duel nobody has an opponent', () {
      open(mode: SideTaskMode.single);
      table.wait(_minute * 2);
      expect(on(companies.first)!.group, isNull);
    });
  });

  group('the same for all:', () {
    test('instance and moment, but not the id', () {
      open(rules: const SideTaskRules(mode: SideTaskMode.duel), count: 3);
      while (on(companies.first) == null) {
        expect(companies.map(on), everyElement(isNull));
        table.wait(table.game.untilNextEvent!);
      }
      final tasks = [for (final company in companies) on(company)!];
      expect({for (final task in tasks) task.instance}, hasLength(1));
      expect({for (final task in tasks) task.id}, hasLength(3));
      for (final company in companies) {
        expect(table.game.sideTaskOf(company)!.remaining, _minute * 3);
      }
    });

    test('each company fills in its own answer', () {
      open();
      table.wait(_minute * 2);
      final [a, b] = companies;
      table.game.chooseInSideTask(a, on(a)!.id, 0, 2);
      expect(on(b)!.answer, [null, null, null]);
      expect(
        () => table.game.chooseInSideTask(b, on(a)!.id, 0, 2),
        refused(ApiErrorCode.caseClosed),
      );
    });

    test('if one is held at that moment, all of the group play alone', () {
      open(count: 3);
      final [a, b, c] = companies;
      table.game.holdCompany(b.slug, held: true);
      table.wait(_minute * 2);
      expect(on(a)!.group, isNull);
      expect(on(c)!.group, isNull);
      expect(on(a)!.instance, isNot(same(on(c)!.instance)));
      expect(on(b), isNull);
      table.game
        ..holdCompany(b.slug, held: false)
        ..advance();
      expect(on(b)!.group, isNull);
      solve(a);
      expect(points(a), 10);
    });

    test('a hold before or after it changes nothing', () {
      open();
      final [a, b] = companies;
      table.game.holdCompany(a.slug, held: true);
      table.wait(_minute);
      table.game.holdCompany(a.slug, held: false);
      table.wait(_minute);
      expect(on(a)!.group, isNotNull);
      table.game.holdCompany(b.slug, held: true);
      solve(a);
      expect(points(a), 15);
    });

    test('a company that comes later plays alone', () {
      open();
      final late = table.join('Spaet', 'second');
      passBriefing(table.game, late, now: table.now, caKey: 'second');
      table.wait(_minute * 2);
      expect(on(companies.first)!.group!.companies, companies.toSet());
      expect(on(late)!.group, isNull);
    });
  });

  group('winning:', () {
    late Company a, b, c;
    setUp(() {
      open(count: 3);
      table.wait(_minute * 2);
      [a, b, c] = companies;
    });

    test('the first right one gets the extra points, every other right one '
        'those for solving', () {
      solve(b, right: false);
      expect(points(b), 0);
      solve(a);
      expect(points(a), 15);
      expect(last(a).points, 15);
      expect(last(a).won, isTrue);
      solve(c);
      expect(points(c), 10);
      expect(last(c).won, isFalse);
      table.game.apply(GameAction.endRound);
      expect(companies.map(points), [15, 0, 10]);
      expect(table.game.scores.trust.now, 1000);
    });

    test('nobody wins if nobody is right', () {
      solve(a, right: false);
      solve(b, right: false);
      table.game.dismissSideTask(c, on(c)!.id);
      expect(last(a).group!.winners, isEmpty);
      expect(companies.map(points), [0, 0, 0]);
    });

    test('how many have solved it is told when the group is done', () {
      solve(a);
      expect(table.game.sideTasksSolved, 0);
      solve(b);
      expect(table.game.sideTasksSolved, 0);
      table.wait(_minute * 3);
      expect(last(c).state, SideTaskState.notWorked);
      expect(table.game.sideTasksSolved, 2);
    });
  });

  group('break-in:', () {
    void breakIn({int count = 2, int seed = 1}) =>
        open(count: count, seed: seed, types: const [BreakIn()]);

    /// Which connection of the three is forged and why.
    ({int position, GateAttack attack}) attackOn(Company company) {
      final board = on(company)!.instance.board as ForgedConnection;
      return (
        position: board.connections.indexOf(board.forged.connection),
        attack: board.attack,
      );
    }

    test('is only drawn for a duel of at least two companies', () {
      open(types: const [BreakIn()], mode: SideTaskMode.single);
      expect(table.game.sideTaskTitle, isNull);
      breakIn(count: 1);
      expect(table.game.sideTaskTitle, isNull);
      breakIn();
      expect(table.game.sideTaskTitle, 'Einbruchsversuch');
    });

    test('each company chooses what the other one then has to find', () {
      breakIn();
      final [a, b] = companies;
      table.wait(_minute * 2);
      for (final company in companies) {
        expect(on(company)!.choosing, isTrue);
        expect(table.game.sideTaskOf(company)!.remaining, _second * 40);
      }
      final ids = {on(a)!.id, on(b)!.id};
      hand(a, [2, 1]);
      // Nobody can defend itself before all have chosen.
      expect(on(a)!.choosing, isTrue);
      expect(on(a)!.open, isFalse);
      expect(points(a), 0);
      expect(table.game.sideTasksSolved, 0);
      expect(last(a).progress, SideTaskState.open);
      hand(b, [0, 2]);

      expect(attackOn(b), (position: 1, attack: GateAttack.forgedIssuer));
      expect(attackOn(a), (position: 2, attack: GateAttack.selfSigned));
      ids.addAll([on(a)!.id, on(b)!.id]);
      expect(ids, hasLength(4));
      for (final company in companies) {
        expect(table.game.sideTaskOf(company)!.remaining, _second * 90);
      }
    });

    test('three companies attack in a ring', () {
      breakIn(count: 3);
      table.wait(_minute * 2);
      final targets = {
        for (final company in companies)
          company: (on(company)!.instance.board as AttackChoices).target,
      };
      expect(targets.values.toSet(), companies.toSet());
      for (final MapEntry(:key, :value) in targets.entries) {
        expect(value, isNot(key));
        expect(targets[value], isNot(key));
      }
      for (final (index, company) in companies.indexed) {
        hand(company, [index, index]);
      }
      for (final (index, company) in companies.indexed) {
        final target = targets[company]!;
        expect(attackOn(target), (
          position: index,
          attack: GateAttack.values[index],
        ));
        expect(
          (on(target)!.instance.board as ForgedConnection).attacker,
          company,
        );
      }
    });

    test('whoever does not choose in time leaves it to chance', () {
      final chosen = <({int position, GateAttack attack})>{};
      for (var seed = 0; seed < 25; seed++) {
        breakIn(seed: seed);
        final [a, b] = companies;
        table.wait(_minute * 2);
        hand(a, [1, 0]);
        table.game.chooseInSideTask(b, on(b)!.id, 0, 0);
        table.wait(_second * 40 - const Duration(milliseconds: 1));
        expect(on(a)!.choosing, isTrue);
        table.wait(const Duration(milliseconds: 1));
        expect(attackOn(b), (position: 0, attack: GateAttack.foreignRoot));
        chosen.add(attackOn(a));
      }
      expect(
        {for (final (:position, attack: _) in chosen) position},
        {0, 1, 2},
      );
      expect(
        {for (final (:attack, position: _) in chosen) attack},
        {
          GateAttack.selfSigned,
          GateAttack.foreignRoot,
          GateAttack.forgedIssuer,
        },
      );
    });

    test('leaving the choice alone leaves it to chance too', () {
      breakIn();
      final [a, b] = companies;
      table.wait(_minute * 2);
      table.game.dismissSideTask(a, on(a)!.id);
      expect(on(a), isNull);
      expect(last(a).progress, SideTaskState.open);
      hand(b, [0, 0]);
      expect(on(a)!.choosing, isFalse);
      expect(on(b)!.choosing, isFalse);
      expect(points(b), 0);
    });

    test('the choice has one deadline for all, in game time', () {
      breakIn();
      final [a, b] = companies;
      table.wait(_minute * 2);
      table.game.apply(GameAction.pauseRound);
      table.wait(_minute);
      table.game.apply(GameAction.resumeRound);
      table.game
        ..holdCompany(a.slug, held: true)
        ..holdCompany(b.slug, held: true);
      expect(table.game.untilNextEvent, _second * 40);
      table.wait(_second * 40);
      // The defence waits for a company that is held.
      expect(on(a)!.choosing, isFalse);
      table.wait(_minute);
      expect(table.game.sideTaskOf(a)!.remaining, _second * 90);
      expect(() => solve(a), refused(ApiErrorCode.actionNotPossible));
      table.game.holdCompany(a.slug, held: false);
      table.wait(_second * 90);
      expect(on(a), isNull);
      expect(on(b), isNotNull);
    });

    for (final (repelledByA, repelledByB, a, b) in [
      (true, true, 10, 10),
      (true, false, 15, 0),
      (false, true, 0, 15),
      (false, false, 5, 5),
    ]) {
      test('A ${repelledByA ? 'repels' : 'is breached'}, '
          'B ${repelledByB ? 'repels' : 'is breached'}', () {
        breakIn();
        table.wait(_minute * 2);
        final [first, second] = companies;
        hand(first, [0, 0]);
        hand(second, [0, 1]);
        solve(first, right: repelledByA);
        solve(second, right: repelledByB);
        expect([points(first), points(second)], [a, b]);
        expect([last(first).points, last(second).points], [a, b]);
        table.game.apply(GameAction.endRound);
        expect([points(first), points(second)], [a, b]);
        // It is no case.
        expect(table.game.scores.trust.now, 1000);
        expect(table.game.scores.rounds.last.damage, 0);
        expect(table.game.scores.rounds.last.complaints, isEmpty);
        for (final company in companies) {
          final (:right, :wrong, :expired) = table.game.scores.tallyOf(
            company,
            Desk.gate,
          );
          expect((right, wrong, expired), (0, 0, 0));
        }
      });
    }

    test('the right connection with a wrong reason is no defence', () {
      breakIn();
      final [a, b] = companies;
      table.wait(_minute * 2);
      hand(a, [0, 0]);
      hand(b, [0, 0]);
      final reasons = (on(b)!.instance.board as ForgedConnection).reasons;
      hand(b, [0, reasons.indexOf(RejectionReason.signature)]);
      expect(last(b).state, SideTaskState.notSolved);
      expect(booked(a), 5);
    });

    test('doing nothing is no defence either', () {
      breakIn();
      final [a, b] = companies;
      table
        ..wait(_minute * 2)
        ..wait(_second * 40);
      table.game.dismissSideTask(a, on(a)!.id);
      expect(booked(b), 5);
      table.wait(_second * 90);
      expect(on(b), isNull);
      expect([points(a), points(b)], [5, 5]);
    });

    test('the attacker does not see its points while it defends itself', () {
      breakIn();
      final [a, b] = companies;
      table
        ..wait(_minute * 2)
        ..wait(_second * 40);
      solve(b, right: false);
      expect(booked(a), 5);
      expect(points(a), 0);
      solve(a, right: false);
      expect(points(a), 5);
    });

    test('if the round ends first, nobody is breached', () {
      breakIn();
      final [a, b] = companies;
      table
        ..wait(_minute * 2)
        ..wait(_second * 40);
      solve(b);
      table.game.apply(GameAction.endRound);
      expect([points(a), points(b)], [0, 10]);
      expect(last(a).state, SideTaskState.notWorked);
      expect(last(a).cutOff, isTrue);
    });

    test('if it ends while they choose, it was not worked on', () {
      breakIn();
      final [a, b] = companies;
      table.wait(_minute * 2);
      hand(a, [0, 0]);
      table.game.apply(GameAction.endRound);
      for (final company in [a, b]) {
        expect(last(company).progress, SideTaskState.notWorked);
        expect(last(company).points, 0);
      }
    });

    test('a company alone defends itself at once and wins nothing', () {
      breakIn();
      final [a, b] = companies;
      table.game.holdCompany(b.slug, held: true);
      table.wait(_minute * 2);
      expect(on(a)!.choosing, isFalse);
      expect((on(a)!.instance.board as ForgedConnection).attacker, isNull);
      expect(table.game.sideTaskOf(a)!.remaining, _second * 90);
      table.game
        ..holdCompany(b.slug, held: false)
        ..advance();
      solve(b, right: false);
      solve(a);
      expect([points(a), points(b)], [10, 0]);
    });

    test('it comes early enough for both parts', () {
      open(
        types: const [BreakIn()],
        rules: const SideTaskRules(
          mode: SideTaskMode.duel,
          earliest: Duration(minutes: 11),
          latest: Duration(minutes: 11),
        ),
      );
      expect(on(companies.first), isNull);
      table.wait(_minute * 12 - _second * 130);
      expect(on(companies.first)!.choosing, isTrue);
    });

    test('a revoked certificate stands on the list in the directory', () {
      open(types: const [_FromRound4()]);
      final [c, d] = companies;
      table.goTo(4);
      table.wait(_minute * 2);
      hand(c, [8, 1]);
      hand(d, [0, 0]);
      final board = on(d)!.instance.board as ForgedConnection;
      expect(board.attack, GateAttack.revoked);
      final listed = {
        for (final listing in table.game.directory)
          listing.namespace: listing.revocationList,
      };
      for (final (index, connection) in board.connections.indexed) {
        final list = listed[connection.issuer.namespace]!;
        expect(list.contains(connection.certificate), index == 1);
        expect(list.at, table.now);
        expect(table.check(connection), hasLength(index == 1 ? 1 : 0));
      }
    });
  });
}

/// Kept for round 4, so that all attacks can be chosen.
class _FromRound4 extends BreakIn {
  const _FromRound4();

  @override
  int get minRound => 4;
}

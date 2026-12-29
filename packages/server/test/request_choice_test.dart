import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart'
    show Difficulty, GameAction;

import 'support.dart';
import 'table.dart';

/// Which request comes next at the counter (Spielregeln §4.4).
void main() {
  late GameTable table;
  late Company nord;

  void open(GameConfig config, {int seed = 1}) {
    table = GameTable(config: config, seed: seed);
    nord = table.join('NordCert', 'ca');
    table.start();
  }

  /// The requests of the running round, played [times] times.
  List<CounterCase> collect(int times) {
    final all = <CounterCase>[];
    for (var i = 0; i < times; i++) {
      all.addAll(table.requests(nord));
      table.repeatRound();
    }
    return all;
  }

  const quiet = GameConfig(shares: neighboursAtGate);

  test('round 1 has no attack and no request for a client', () {
    open(const GameConfig(shares: attacksAtCounter));

    for (final CounterCase(:request) in collect(40)) {
      expect(request.attack, isNull);
      expect(request.purpose, Purpose.tlsServer);
    }
  });

  test('from round 2 on a third of the legitimate requests is for clients', () {
    open(quiet);
    table.goTo(2);

    final requests = collect(300);

    final clients = [
      for (final CounterCase(:request) in requests)
        if (request.purpose == Purpose.tlsClient) request,
    ];
    expect(clients.length / requests.length, closeTo(1 / 3, 0.05));
    for (final request in clients) {
      expect(
        request.hostName.split('.').first,
        isIn(['kasse1', 'kasse2', 'laptop7', 'terminal3', 'werkstatt-pc']),
      );
      expect(
        request.coverLetter,
        '${request.customer.name} beantragt ein Zertifikat für das Gerät '
        '${request.hostName}, das sich damit an einem Server anmeldet. Zweck: '
        'TLS-Client.',
      );
    }
  });

  test('attacks N1 to N3 come for clients in the same proportion', () {
    open(const GameConfig(shares: attacksAtCounter));
    table.goTo(3);

    final requests = [
      for (final CounterCase(:request) in collect(300))
        if (request.attack!.forClients(disguised: false)) request.purpose,
    ];

    final clients = requests.where((purpose) => purpose == Purpose.tlsClient);
    expect(clients.length / requests.length, closeTo(1 / 3, 0.06));
  });

  for (final (difficulty, share) in [
    (Difficulty.easy, 0.2),
    (Difficulty.normal, 0.3),
    (Difficulty.hard, 0.4),
  ]) {
    test('${difficulty.name} makes ${(share * 100).round()} % of the requests '
        'attacks', () {
      open(const GameConfig());
      table.goTo(3, difficulty: difficulty);

      final requests = collect(300);

      final attacks = requests.where((r) => r.request.attack != null);
      expect(attacks.length / requests.length, closeTo(share, 0.05));
    });
  }

  test('every attack is seen once before one comes again', () {
    open(const GameConfig(shares: attacksAtCounter));
    table.goTo(3);

    // Round 2 and the briefing case have shown Z1 and N1, so the first way
    // through them has three left.
    final seen = [for (final request in collect(40)) request.request.attack!]
        .sublist(3);

    for (var from = 0; from + 5 <= seen.length; from += 5) {
      expect(seen.sublist(from, from + 5).toSet(), hasLength(5));
    }
    for (var i = 1; i < seen.length; i++) {
      expect(seen[i], isNot(seen[i - 1]));
    }
  });

  test('attacks of the running round come first twice as often', () {
    // The first of the five after a full way through them.
    final firsts = <CounterAttack>[];
    open(const GameConfig(shares: attacksAtCounter));
    table.goTo(3);
    final seen = [for (final request in collect(1500)) request.request.attack!]
        .sublist(3);
    for (var from = 0; from < seen.length; from += 5) {
      firsts.add(seen[from]);
    }

    // One part of nine; the ways that end with Z1 leave it out.
    final share =
        firsts.where((a) => a == CounterAttack.caRight).length / firsts.length;
    expect(share, closeTo(0.08, 0.04));
  });

  test('an attack brings back no name before its time', () {
    // Names that come back early would give away which request is an attack.
    open(
      const GameConfig(
        shares: LevelShares(
          normal: CaseShares(
            counterAttack: 50,
            gateAttack: 0,
            gateStudent: 0,
            gateNeighbour: 1,
          ),
        ),
      ),
    );
    table.goTo(3);
    final own = [
      for (final customer in nord.counter.customers) '.${customer.subtree}',
    ];

    final names = [
      for (final CounterCase(:request) in collect(15)) ...{
        request.hostName,
        request.nameInCsr,
      },
    ].where((name) => own.any(name.endsWith)).toList();

    expect(names.toSet(), hasLength(names.length));
  });

  test('open requests are of different customers, attacks too', () {
    open(const GameConfig());
    table.goTo(3);

    // Fewer than there are names, so that none has to come back.
    for (var i = 0; i < 12; i++) {
      final [a, b] = table.requests(nord);
      expect(a.request.customer, isNot(b.request.customer));
      expect(a.deadline, b.deadline);
      table.repeatRound();
    }
  });

  test('the level counts from the next round on', () {
    open(const GameConfig(shares: attacksAtCounter));
    table.goTo(3);
    final hard = table.game.settings.copyWith(difficulty: Difficulty.hard);
    expect(table.game.settings.difficulty, Difficulty.normal);
    expect(table.game.settingsChangeable, isFalse);
    expect(() => table.game.changeSettings(hard), throwsA(isA<Refusal>()));
    table.game
      ..apply(GameAction.endRound)
      ..changeSettings(hard)
      ..apply(GameAction.repeatRound)
      ..advance();

    final names = [
      for (final CounterCase(:request) in collect(10))
        if (request.attack == CounterAttack.foreignNamespace) request.nameInCsr,
    ];

    expect(names, isNotEmpty);
    expect(names, everyElement(endsWith('-nordcert.trustnet-game.de')));
  });
}

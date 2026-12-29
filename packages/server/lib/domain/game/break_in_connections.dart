import 'dart:math';

import 'package:clock/clock.dart';

import '../catalog/attacks.dart';
import '../pki/pki.dart';
import 'attack_connections.dart';
import 'authorities.dart';
import 'connection_names.dart';
import 'gate.dart';
import 'gate_judgement.dart';
import 'neighbour_lists.dart';
import 'places.dart';

/// Builds the connection requests of a break-in (Spielregeln §14.7).
class BreakInConnections {
  BreakInConnections({
    required Clock clock,
    required this.random,
    required this.authorities,
    required this.names,
    required this.neighbourLists,
    required this.assess,
  }) : _attacks = AttackConnections(
         clock: clock,
         random: random,
         authorities: authorities,
         names: names,
       );

  /// How many there are, one of them forged.
  static const count = 3;

  final Random random;
  final Authorities authorities;
  final ConnectionNames names;
  final NeighbourLists neighbourLists;
  final Assessment Function(ConnectionCase connection) assess;
  final AttackConnections _attacks;

  /// Connections to customers of neighbours. That at the [position] is the
  /// plain [attack]; the others are flawless.
  ({List<ConnectionCase> connections, Assessment forged}) build(
    GateAttack attack, {
    required int position,
    required int round,
  }) {
    // The keys at hand stand in: generating them takes too long. Each server
    // has its own, and which one says nothing.
    final sample = authorities.sampleChain;
    final keys = [sample.root.key, sample.ca.key, sample.server.key]
      ..shuffle(random);
    final taken = <String>{};
    final connections = [
      for (final (index, key) in keys.indexed)
        _connection(
          index == position ? attack : null,
          names.pick(names.neighbours(), taken: taken),
          key,
          taken: taken,
          round: round,
        ),
    ];
    final forged = connections[position];
    // All neighbours concerned publish: were it only the one with the revoked
    // certificate, the time of its list would give it away.
    for (final namespace in {for (final c in connections) c.issuer.namespace}) {
      neighbourLists.publishFor(
        namespace,
        revoking:
            attack == GateAttack.revoked && namespace == forged.issuer.namespace
            ? forged.certificate
            : null,
      );
    }
    return (connections: connections, forged: assess(forged));
  }

  ConnectionCase _connection(
    GateAttack? attack,
    HostPick target,
    PrivateKey key, {
    required Set<String> taken,
    required int round,
  }) {
    taken.add(target.hostName);
    final built = attack == null
        ? _attacks.flawless(target, key: key)
        : _attacks.build(
            attack,
            target,
            disguised: false,
            // Of a forged CA or of a customer that acts as one.
            keys: [authorities.foreignRoot.key, key],
          );
    return ConnectionCase(
      id: newCaseId(random),
      round: round,
      deadline: null,
      source: attack == null
          ? const NeighbourSource()
          : AttackSource(attack, disguised: false),
      target: built.target,
      owner: built.owner,
      issuer: built.issuer,
      certificate: built.presentation.certificate,
      sentAlong: built.presentation.sentAlong,
    );
  }
}

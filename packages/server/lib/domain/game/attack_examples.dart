import '../catalog/attacks.dart';
import '../scenario/request.dart';
import 'authorities.dart';
import 'connection_names.dart';
import 'connection_supply.dart';
import 'gate.dart';
import 'gate_judgement.dart';
import 'neighbour_lists.dart';
import 'request_supply.dart';
import 'revocation_list.dart';

/// The attacks as the projection explains them, each built once. No pupils'
/// company appears in them (Spielregeln §11).
class AttackExamples {
  AttackExamples({
    required this.authorities,
    required this.names,
    required this.connections,
    required this.neighbourLists,
    required this.assess,
  });

  final Authorities authorities;
  final ConnectionNames names;
  final ConnectionSupply connections;
  final NeighbourLists neighbourLists;
  final Assessment Function(ConnectionCase connection, PublishedList? list)
  assess;

  final _connections = <(GateAttack, bool), Assessment>{};
  final _requests = <(CounterAttack, bool), ScenarioRequest>{};

  Assessment connection(GateAttack attack, {required bool disguised}) =>
      _connections[(attack, disguised)] ??= _build(attack, disguised);

  Assessment _build(GateAttack attack, bool disguised) {
    final example = connections.example(attack, disguised: disguised);
    return assess(
      example,
      attack == GateAttack.revoked ? _listWith(example) : null,
    );
  }

  /// The neighbour's list as it would be. Published, it would change what the
  /// companies look up.
  PublishedList _listWith(ConnectionCase example) {
    final issuer = names.neighbours().singleWhere(
      (listing) => listing.namespace == example.issuer.namespace,
    );
    return neighbourLists.listWith(issuer.slug, example.certificate);
  }

  ScenarioRequest request(CounterAttack attack, {required bool disguised}) =>
      _requests[(attack, disguised)] ??= newExampleRequest(
        attack,
        disguised: disguised,
        names: names,
        // Nobody ever answers it, so any key at hand will do.
        key: authorities.foreignCa.key,
      );
}

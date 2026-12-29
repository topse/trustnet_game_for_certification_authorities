import 'dart:math';

import '../catalog/attacks.dart';
import '../catalog/requests.dart';
import '../pki/pki.dart';
import '../scenario/customer.dart';
import '../scenario/request.dart';
import 'connection_names.dart';

/// Makes the requests of the [customers] of one company and chooses their names
/// (Spielregeln §4.3). Attacks follow the same rules as legitimate requests:
/// a name that comes back too early would tell them apart.
class RequestSupply {
  RequestSupply({required this.customers, required this.random});

  final List<Customer> customers;
  final Random random;

  /// The host names shown since all of their purpose have been shown once.
  final Set<String> _shown = {};

  /// A request other than the [open] ones, as far as possible of another
  /// customer.
  ScenarioRequest legitimate(
    RequestEntry entry,
    PrivateKey key, {
    Iterable<ScenarioRequest> open = const [],
  }) => _show(buildRequest(entry: entry, host: _draw(entry, open), key: key));

  /// The [attack] in the form of the [entry]. [otherNamespaces] are those of
  /// other companies.
  ScenarioRequest attack(
    CounterAttack attack,
    RequestEntry entry,
    PrivateKey key, {
    required bool disguised,
    required List<String> otherNamespaces,
    Iterable<ScenarioRequest> open = const [],
  }) {
    final applicant = _draw(entry, open);
    return _show(
      buildAttackRequest(
        attack,
        entry: entry,
        disguised: disguised,
        applicant: applicant,
        other: switch (attack) {
          CounterAttack.foreignName || CounterAttack.letterMismatch => _draw(
            entry,
            open,
            except: applicant.customer,
          ),
          _ => null,
        },
        otherNamespace: otherNamespaces[random.nextInt(otherNamespaces.length)],
        key: key,
      ),
    );
  }

  ScenarioRequest _show(ScenarioRequest request) {
    _shown.addAll([request.hostName, request.nameInCsr]);
    return request;
  }

  /// A host name for the [entry], of any customer or of any [except] one.
  CustomerHost _draw(
    RequestEntry entry,
    Iterable<ScenarioRequest> open, {
    Customer? except,
  }) {
    final taken = {
      for (final request in open) ...[request.hostName, request.nameInCsr],
    };
    final all = hostsFor(entry, [
      for (final customer in customers)
        if (customer != except) customer,
    ]).where((host) => !taken.contains(host.hostName)).toList();
    var unused = all.where((host) => !_shown.contains(host.hostName)).toList();
    if (unused.isEmpty) {
      // Names of the customer left out may still be waiting for their turn.
      if (except == null) _shown.removeAll(all.map((host) => host.hostName));
      unused = all;
    }
    // Two cases of one customer would look alike on the desk.
    final served = {for (final request in open) request.customer};
    final apart = unused
        .where((host) => !served.contains(host.customer))
        .toList();
    final choice = apart.isEmpty ? unused : apart;
    return choice[random.nextInt(choice.length)];
  }
}

/// The [attack] as the projection explains it, by a customer of a neighbour, as
/// those of the round may name a pupils' company.
ScenarioRequest newExampleRequest(
  CounterAttack attack, {
  required bool disguised,
  required ConnectionNames names,
  required PrivateKey key,
}) {
  final [owner, other, ...] = names.neighbours()..shuffle(names.random);
  return RequestSupply(
    customers: names.customersOf(owner),
    random: names.random,
  ).attack(
    attack,
    a1,
    key,
    disguised: disguised && attack.hasDisguise,
    otherNamespaces: [other.namespace],
  );
}

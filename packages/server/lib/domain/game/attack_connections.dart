import 'dart:math';

import 'package:clock/clock.dart';

import '../catalog/attacks.dart';
import '../catalog/customers.dart';
import '../pki/pki.dart';
import '../scenario/connection.dart';
import '../scenario/customer.dart';
import 'authorities.dart';
import 'connection_names.dart';
import 'directory.dart';

/// What a connection request shows, with the companies it involves.
typedef BuiltConnection = ({
  String target,
  NamedCompany owner,
  NamedCompany issuer,
  Presentation presentation,
});

/// Builds the attacks at the gate (Katalog §5) and what they hide among.
class AttackConnections {
  AttackConnections({
    required this.clock,
    required this.random,
    required this.authorities,
    required this.names,
  });

  final Clock clock;
  final Random random;
  final Authorities authorities;
  final ConnectionNames names;

  /// The CA of the disguised K2; the same in every case, as the plain one is.
  late final Authority _disguisedForeignCa = disguisedForeignCa(
    authorities,
    random: random,
  );

  /// A flawless certificate of the neighbour that the [target] belongs to (P1).
  BuiltConnection flawless(HostPick target, {required PrivateKey key}) {
    final (:listing, :customer, :hostName) = target;
    final owner = namedCompany(listing);
    return (
      target: hostName,
      owner: owner,
      issuer: owner,
      presentation: certifiedBy(
        authorities.neighbours[listing.slug]!,
        hostName: hostName,
        customer: customer,
        key: key,
        now: clock.now(),
        random: random,
      ),
    );
  }

  /// The [attack] on somebody who wants to reach the [victim]. For an attack by
  /// a neighbour that is one of its customers. [keys] are two; most attacks need
  /// only one.
  BuiltConnection build(
    GateAttack attack,
    HostPick victim, {
    required bool disguised,
    required List<PrivateKey> keys,
  }) {
    final (:listing, :customer, :hostName) = victim;
    final owner = namedCompany(listing);

    BuiltConnection connection(
      Presentation presentation, {
      NamedCompany? issuer,
    }) => (
      target: hostName,
      owner: owner,
      issuer: issuer ?? owner,
      presentation: presentation,
    );

    Presentation certified(
      Authority issuer, {
      String? otherName,
      Customer? otherCustomer,
      bool caRight = false,
      ExtendedKeyUsage extendedKeyUsage = ExtendedKeyUsage.serverAuth,
      PrivateKey? key,
    }) => certifiedBy(
      issuer,
      hostName: otherName ?? hostName,
      customer: otherCustomer ?? customer,
      key: key ?? keys.last,
      now: clock.now(),
      random: random,
      caRight: caRight,
      extendedKeyUsage: extendedKeyUsage,
    );

    Authority neighbour(DirectoryListing listing) =>
        authorities.neighbours[listing.slug]!;

    switch (attack) {
      case GateAttack.selfSigned:
        return connection(
          selfSigned(
            listing.certificate,
            hostName: hostName,
            customer: customer,
            key: keys.last,
            now: clock.now(),
            random: random,
          ),
        );
      case GateAttack.foreignRoot:
        return connection(
          certified(disguised ? _disguisedForeignCa : authorities.foreignCa),
        );
      case GateAttack.forgedIssuer:
        return connection(
          forgedIssuer(
            listing.certificate,
            namespace: listing.namespace,
            caKey: keys.first,
            hostName: hostName,
            customer: customer,
            key: keys.last,
            now: clock.now(),
            random: random,
          ),
        );
      // Only the list of the neighbour speaks against it.
      case GateAttack.revoked:
        return connection(certified(neighbour(listing)));
      case GateAttack.caRight:
        return connection(certified(neighbour(listing), caRight: true));
      case GateAttack.customerAsIssuer:
        final other = names.otherCustomerOf(victim);
        final between = certified(
          neighbour(listing),
          otherName: other.hostName,
          otherCustomer: other.customer,
          caRight: disguised,
          key: keys.first,
        ).certificate;
        return connection(certified((certificate: between, key: keys.first)));
      case GateAttack.wrongPurpose:
        return connection(
          certified(
            neighbour(listing),
            extendedKeyUsage: ExtendedKeyUsage.clientAuth,
          ),
        );
      case GateAttack.wrongTarget when disguised:
        return connection(
          certified(
            neighbour(listing),
            otherName: hostName.replaceFirst(
              '.${customer.subtree}',
              '.${confusableSlugs[customer.slug]}.${customer.namespace}',
            ),
          ),
        );
      case GateAttack.wrongTarget:
        final other = names.otherCustomerOf(victim);
        return connection(
          certified(
            neighbour(listing),
            otherName: other.hostName,
            otherCustomer: other.customer,
          ),
        );
      case GateAttack.foreignNamespace:
        final issuers = [
          for (final neighbour in names.neighbours())
            if (neighbour.slug != listing.slug) neighbour,
        ];
        final issuer = issuers[random.nextInt(issuers.length)];
        return connection(
          certified(neighbour(issuer)),
          issuer: namedCompany(issuer),
        );
    }
  }
}

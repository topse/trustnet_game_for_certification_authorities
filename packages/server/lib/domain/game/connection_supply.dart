import 'dart:math';

import 'package:clock/clock.dart';

import '../catalog/gate_entries.dart';
import '../catalog/requests.dart';
import '../pki/pki.dart';
import '../scenario/connection.dart';
import '../scenario/customer.dart';
import '../scenario/request.dart';
import 'authorities.dart';
import 'company.dart';
import 'counter.dart';
import 'directory.dart';
import 'game_config.dart';
import 'gate.dart';
import 'namespace.dart';
import 'places.dart';

/// Chooses and builds the connection requests of the gates of one game
/// (Spielregeln §4.4).
class ConnectionSupply {
  ConnectionSupply({
    required this.clock,
    required this.random,
    required this.authorities,
    required this.config,
    required this.companies,
    required this.directory,
  }) : _neighbourCustomers = {
         for (final (name: _, :slug) in neighbourCompanies)
           slug: drawCustomers(namespace: namespaceOf(slug), random: random),
       };

  final Clock clock;
  final Random random;
  final Authorities authorities;
  final GameConfig config;

  /// The pupils' companies and the directory as they are now.
  final List<Company> Function() companies;
  final List<DirectoryListing> Function() directory;

  /// The customers of the neighbour companies by slug, as fixed for this game
  /// as those of the pupils' companies.
  final Map<String, List<Customer>> _neighbourCustomers;

  /// Every uploaded certificate with its company, the oldest first.
  final List<(Company, IssuedCertificate)> _uploads = [];

  /// The [company] has put this certificate into circulation.
  void uploaded(Company company, IssuedCertificate certificate) =>
      _uploads.add((company, certificate));

  /// Fills the free places at the gate of the [company]; says whether there is
  /// a new connection.
  bool fill(Company company, Duration now, {required int round}) =>
      company.gate.fill(
        now,
        round: round,
        student: () => _presentable(company),
        build: (source, keys, {required briefing}) {
          final (:target, :namedCompany, :presentation) = _present(
            company,
            source,
            keys,
          );
          return ConnectionCase(
            id: newCaseId(random),
            round: round,
            deadline: briefing ? null : now + config.connectionDeadline,
            source: source,
            target: target,
            namedCompany: namedCompany,
            certificate: presentation.certificate,
            sentAlong: presentation.sentAlong,
          );
        },
      );

  /// The [attack] as the projection explains it. It is built for a customer of
  /// a neighbour, as those of the round may name a pupils' company.
  ConnectionCase example(GateAttack attack) {
    final (:listing, :customer, :hostName) = _host(_neighbours());
    final presentation = _attack(attack, listing, customer, hostName, [
      // Nobody ever connects to it, so any keys at hand will do.
      authorities.foreignCa.key,
      authorities.foreignRoot.key,
    ]);
    return ConnectionCase(
      id: newCaseId(random),
      round: attack.round,
      deadline: null,
      source: AttackSource(attack),
      target: hostName,
      namedCompany: listing.name,
      certificate: presentation.certificate,
      sentAlong: presentation.sentAlong,
    );
  }

  Set<String> _targetsOf(Company company) => {
    for (final connection in company.gate.places.open) connection.target,
  };

  /// The oldest certificate of another company that may still be presented to
  /// this one.
  StudentSource? _presentable(Company company) {
    final targets = _targetsOf(company);
    for (final (issuer, issued) in _uploads) {
      if (issuer != company &&
          issued.answered.request.purpose == Purpose.tlsServer &&
          issued.inCirculation &&
          issued.presentedTo.length < config.maxPresentations &&
          !issued.presentedTo.contains(company.slug) &&
          !issued.knownTo.contains(company.slug) &&
          !targets.contains(issued.answered.request.hostName)) {
        return StudentSource(issuer, issued);
      }
    }
    return null;
  }

  ({String target, String namedCompany, Presentation presentation}) _present(
    Company company,
    GateSource source,
    List<PrivateKey> newKeys,
  ) {
    final now = clock.now();
    switch (source) {
      case StudentSource(:final issuer, :final certificate):
        certificate.presentedTo.add(company.slug);
        return (
          target: certificate.answered.request.hostName,
          namedCompany: issuer.name,
          presentation: (
            certificate: certificate.certificate,
            sentAlong: issuer.caCertificate!,
          ),
        );
      case NeighbourSource():
        final (:listing, :customer, :hostName) = _host(
          _neighbours(),
          taken: _targetsOf(company),
        );
        return (
          target: hostName,
          namedCompany: listing.name,
          presentation: certifiedBy(
            authorities.neighbours[listing.slug]!,
            hostName: hostName,
            customer: customer,
            key: newKeys.single,
            now: now,
            random: random,
          ),
        );
      case AttackSource(:final attack):
        final (:listing, :customer, :hostName) = _host(
          _attacked(company),
          taken: _targetsOf(company),
        );
        return (
          target: hostName,
          namedCompany: listing.name,
          presentation: _attack(attack, listing, customer, hostName, newKeys),
        );
    }
  }

  /// The [attack] with a name of the [listing]'s [customer].
  Presentation _attack(
    GateAttack attack,
    DirectoryListing listing,
    Customer customer,
    String hostName,
    List<PrivateKey> newKeys,
  ) {
    final now = clock.now();
    return switch (attack) {
      GateAttack.selfSigned => selfSigned(
        listing.certificate,
        hostName: hostName,
        customer: customer,
        key: newKeys.last,
        now: now,
        random: random,
      ),
      GateAttack.foreignRoot => certifiedBy(
        authorities.foreignCa,
        hostName: hostName,
        customer: customer,
        key: newKeys.last,
        now: now,
        random: random,
      ),
      GateAttack.forgedIssuer => forgedIssuer(
        listing.certificate,
        namespace: listing.namespace,
        caKey: newKeys.first,
        hostName: hostName,
        customer: customer,
        key: newKeys.last,
        now: now,
        random: random,
      ),
    };
  }

  List<DirectoryListing> _neighbours() => directory()
      .where((l) => authorities.neighbours.containsKey(l.slug))
      .toList();

  /// Whose name an attack uses. The kind of company is drawn as for a
  /// legitimate request, so that the namespace says nothing: a pupils' company
  /// only while one of its certificates could be presented, and then the one
  /// whose turn it is.
  List<DirectoryListing> _attacked(Company company) {
    final next = _presentable(company);
    final total = config.studentShare + config.neighbourShare;
    if (next == null ||
        total == 0 ||
        random.nextInt(total) >= config.studentShare) {
      return _neighbours();
    }
    return directory().where((l) => l.slug == next.issuer.slug).toList();
  }

  /// A server name of a customer of one of the [owners], none of the [taken].
  ({DirectoryListing listing, Customer customer, String hostName}) _host(
    List<DirectoryListing> owners, {
    Set<String> taken = const {},
  }) {
    final listing = owners[random.nextInt(owners.length)];
    final customers =
        _neighbourCustomers[listing.slug] ??
        companies()
            .firstWhere((other) => other.slug == listing.slug)
            .counter
            .customers;
    final hosts = hostsFor(
      a1,
      customers,
    ).where((host) => !taken.contains(host.hostName)).toList();
    final (:customer, :hostName) = hosts[random.nextInt(hosts.length)];
    return (listing: listing, customer: customer, hostName: hostName);
  }
}

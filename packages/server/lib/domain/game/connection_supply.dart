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
        build: (source, keys) {
          final (:target, :presentation) = _present(company, source, keys);
          return ConnectionCase(
            id: newCaseId(random),
            round: round,
            deadline: now + config.connectionDeadline,
            source: source,
            target: target,
            certificate: presentation.certificate,
            sentAlong: presentation.sentAlong,
          );
        },
      );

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
          issued.presentedTo.length < 2 &&
          !issued.presentedTo.contains(company.slug) &&
          !targets.contains(issued.answered.request.hostName)) {
        return StudentSource(issuer, issued);
      }
    }
    return null;
  }

  ({String target, Presentation presentation}) _present(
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
          presentation: (
            certificate: certificate.certificate,
            sentAlong: issuer.caCertificate!,
          ),
        );
      case NeighbourSource():
        final (:listing, :customer, :hostName) = _otherHost(
          company,
          _neighbours(),
        );
        return (
          target: hostName,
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
        final (:listing, :customer, :hostName) = _otherHost(
          company,
          _attacked(company),
        );
        return (
          target: hostName,
          presentation: switch (attack) {
            GateAttack.selfSigned => selfSigned(
              listing.certificate,
              hostName: hostName,
              customer: customer,
              key: newKeys.single,
              now: now,
              random: random,
            ),
            GateAttack.foreignRoot => certifiedBy(
              authorities.foreignCa,
              hostName: hostName,
              customer: customer,
              key: newKeys.single,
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
          },
        );
    }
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

  /// A server name of a customer of one of the [others] that the [company] has
  /// no open connection to.
  ({DirectoryListing listing, Customer customer, String hostName}) _otherHost(
    Company company,
    List<DirectoryListing> others,
  ) {
    final listing = others[random.nextInt(others.length)];
    final customers =
        _neighbourCustomers[listing.slug] ??
        companies()
            .firstWhere((other) => other.slug == listing.slug)
            .counter
            .customers;
    final targets = _targetsOf(company);
    final hosts = hostsFor(
      a1,
      customers,
    ).where((host) => !targets.contains(host.hostName)).toList();
    final (:customer, :hostName) = hosts[random.nextInt(hosts.length)];
    return (listing: listing, customer: customer, hostName: hostName);
  }
}

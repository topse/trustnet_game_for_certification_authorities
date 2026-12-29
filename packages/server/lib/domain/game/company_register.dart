import 'dart:math';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart' show ApiErrorCode;

import '../pki/pki.dart';
import '../scenario/customer.dart';
import 'authorities.dart';
import 'company.dart';
import 'company_clock.dart';
import 'company_name.dart';
import 'counter.dart';
import 'directory.dart';
import 'game_config.dart';
import 'gate.dart';
import 'key_source.dart';
import 'namespace.dart';
import 'neighbour_lists.dart';
import 'play_clock.dart';
import 'refusal.dart';

/// The pupils' companies of one game and the public directory.
class CompanyRegister {
  CompanyRegister({
    required Clock clock,
    required this._playClock,
    required this.config,
    required this.random,
    required this.keys,
    required this.authorities,
  }) : neighbourLists = NeighbourLists(
         clock: clock,
         random: random,
         authorities: authorities,
       );

  final PlayClock _playClock;
  final GameConfig config;
  final Random random;
  final KeySource keys;
  final Authorities authorities;
  final NeighbourLists neighbourLists;

  final List<Company> _companies = [];

  /// In the order of their founding.
  List<Company> get companies => List.unmodifiable(_companies);

  /// Founds a company under the name a team entered.
  Company found(String enteredName) {
    final (:name, :slug) = checkCompanyName(
      enteredName,
      takenSlugs: _companies.map((company) => company.slug),
    );
    final company = Company(
      name: name,
      slug: slug,
      joinCode: _newJoinCode(),
      counter: Counter(
        customers: drawCustomers(namespace: namespaceOf(slug), random: random),
        config: config,
        random: random,
        keys: keys,
      ),
      gate: Gate(config: config, random: random, keys: keys),
      clock: CompanyClock(_playClock),
    );
    _companies.add(company);
    return company;
  }

  String _newJoinCode() {
    while (true) {
      final code = random.nextInt(1000000).toString().padLeft(6, '0');
      if (_companies.every((company) => company.joinCode != code)) return code;
    }
  }

  Company withJoinCode(String joinCode) => _companies.firstWhere(
    (company) => company.joinCode == joinCode,
    orElse: () => throw const Refusal(ApiErrorCode.unknownJoinCode),
  );

  Company withSlug(String slug) => _companies.firstWhere(
    (company) => company.slug == slug,
    orElse: () => throw const Refusal(ApiErrorCode.unknownCompany),
  );

  void remove(Company company) => _companies.remove(company);

  /// The companies with a CA certificate, the coordinator's own among them,
  /// sorted by name.
  List<DirectoryListing> get directory => [
    for (final (:name, :slug) in neighbourCompanies)
      DirectoryListing(
        name: name,
        slug: slug,
        namespace: namespaceOf(slug),
        certificate: authorities.neighbours[slug]!.certificate,
        revocationList: neighbourLists.of(slug),
      ),
    for (final company in _companies)
      if (company.caCertificate case final certificate?)
        DirectoryListing(
          name: company.name,
          slug: company.slug,
          namespace: company.namespace,
          certificate: certificate,
          revocationList: company.revocationList,
        ),
  ]..sort(compareByName);

  /// The [directory] as a certificate is checked against it.
  DirectorySnapshot get snapshot => DirectorySnapshot(
    root: authorities.root.certificate,
    companies: [
      for (final listing in directory)
        DirectoryCompany(
          caCertificate: listing.certificate,
          namespace: listing.namespace,
          revocationList: listing.revocationList?.crl,
        ),
    ],
  );
}

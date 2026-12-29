import 'dart:math';

import '../catalog/requests.dart';
import '../scenario/customer.dart';
import '../scenario/request.dart';
import 'authorities.dart';
import 'company.dart';
import 'directory.dart';
import 'namespace.dart';

/// A company of the directory as texts name it.
typedef NamedCompany = ({String name, String namespace});

NamedCompany namedCompany(DirectoryListing listing) =>
    (name: listing.name, namespace: listing.namespace);

/// A host name with its owner.
typedef HostPick = ({
  DirectoryListing listing,
  Customer customer,
  String hostName,
});

/// The names connection requests are about: those of the customers of all
/// companies in the directory.
class ConnectionNames {
  ConnectionNames({
    required this.random,
    required this.companies,
    required this.directory,
  }) : _neighbourCustomers = {
         for (final (name: _, :slug) in neighbourCompanies)
           slug: drawCustomers(namespace: namespaceOf(slug), random: random),
       };

  final Random random;

  /// The pupils' companies and the directory as they are now.
  final List<Company> Function() companies;
  final List<DirectoryListing> Function() directory;

  /// The customers of the neighbour companies by slug, as fixed for this game
  /// as those of the pupils' companies.
  final Map<String, List<Customer>> _neighbourCustomers;

  List<DirectoryListing> neighbours() => directory()
      .where((listing) => _neighbourCustomers.containsKey(listing.slug))
      .toList();

  List<Customer> customersOf(DirectoryListing listing) =>
      _neighbourCustomers[listing.slug] ??
      companies()
          .firstWhere((company) => company.slug == listing.slug)
          .counter
          .customers;

  /// A server name of a customer of one of the [owners], none of the [taken].
  HostPick pick(List<DirectoryListing> owners, {Set<String> taken = const {}}) {
    final listing = owners[random.nextInt(owners.length)];
    return _pickOf(listing, customersOf(listing), taken: taken);
  }

  /// A server name of another customer of the same company.
  HostPick otherCustomerOf(HostPick pick) => _pickOf(pick.listing, [
    for (final customer in customersOf(pick.listing))
      if (customer != pick.customer) customer,
  ]);

  HostPick _pickOf(
    DirectoryListing listing,
    List<Customer> customers, {
    Set<String> taken = const {},
  }) {
    final hosts = hostsFor(
      a1,
      customers,
    ).where((host) => !taken.contains(host.hostName)).toList();
    final (:customer, :hostName) = hosts[random.nextInt(hosts.length)];
    return (listing: listing, customer: customer, hostName: hostName);
  }
}

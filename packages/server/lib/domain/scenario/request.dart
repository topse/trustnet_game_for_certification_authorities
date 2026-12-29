import '../catalog/requests.dart';
import '../pki/pki.dart';
import 'customer.dart';

/// A concrete request, built from a catalog entry.
class ScenarioRequest {
  const ScenarioRequest({
    required this.entry,
    required this.customer,
    required this.hostName,
    required this.coverLetter,
    required this.csr,
    required this.privateKey,
  });

  final RequestEntry entry;
  final Customer customer;

  /// The name the customer asks for.
  final String hostName;

  final String coverLetter;
  final Csr csr;

  /// The customer's; it never leaves the server.
  final PrivateKey privateKey;

  Purpose get purpose => entry.purpose;

  String get csrFileName => '$hostName.csr';
}

/// Every host name an [entry] can ask for on behalf of one of the [customers].
List<({Customer customer, String hostName})> hostsFor(
  RequestEntry entry,
  List<Customer> customers,
) => [
  for (final customer in customers)
    for (final prefix in entry.hostPrefixes)
      (customer: customer, hostName: '$prefix.${customer.subtree}'),
];

/// The request with the CSR of Katalog §2.3.
ScenarioRequest buildRequest({
  required RequestEntry entry,
  required Customer customer,
  required String hostName,
  required PrivateKey key,
}) => ScenarioRequest(
  entry: entry,
  customer: customer,
  hostName: hostName,
  coverLetter: entry.coverLetter(customer.name, hostName),
  csr: buildCsr(
    subject: DistinguishedName.of(
      commonName: hostName,
      organization: customer.name,
    ),
    key: key,
    extensions: CertificateExtensions(dnsNames: [hostName]),
  ),
  privateKey: key,
);

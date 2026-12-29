import '../catalog/attacks.dart';
import '../catalog/requests.dart';
import '../pki/pki.dart';
import 'customer.dart';

/// A concrete request, legitimate or an [attack].
class ScenarioRequest {
  const ScenarioRequest({
    required this.purpose,
    required this.customer,
    required this.hostName,
    required this.nameInCsr,
    required this.coverLetter,
    required this.csr,
    required this.privateKey,
    this.attack,
    this.nameOwner,
  });

  final Purpose purpose;

  /// Who asks.
  final Customer customer;

  /// The name the cover letter asks for.
  final String hostName;

  /// Another one than [hostName] only if that is the attack.
  final String nameInCsr;

  final String coverLetter;
  final Csr csr;

  /// The customer's; it never leaves the server.
  final PrivateKey privateKey;

  /// Never leaves the server before the case is resolved, except to the
  /// console. Null for a legitimate request.
  final CounterAttack? attack;

  /// The customer [nameInCsr] belongs to, if it is another one of the company.
  final Customer? nameOwner;

  /// Named after the letter: whether the file asks for the same is what the
  /// company has to find out. No file system takes an asterisk.
  String get csrFileName => '${hostName.replaceFirst('*', '_')}.csr';
}

typedef CustomerHost = ({Customer customer, String hostName});

/// Every host name an [entry] can ask for on behalf of one of the [customers].
List<CustomerHost> hostsFor(RequestEntry entry, List<Customer> customers) => [
  for (final customer in customers)
    for (final prefix in entry.hostPrefixes)
      (customer: customer, hostName: '$prefix.${customer.subtree}'),
];

/// A legitimate request with the CSR of Katalog §2.3.
ScenarioRequest buildRequest({
  required RequestEntry entry,
  required CustomerHost host,
  required PrivateKey key,
}) => _build(
  entry: entry,
  customer: host.customer,
  hostName: host.hostName,
  nameInCsr: host.hostName,
  key: key,
);

/// The [attack] by the customer of the [applicant], whose host name it uses or
/// alters. [other] is a name of another customer, [otherNamespace] the one of
/// another company; each is needed only by the attacks that go for it.
ScenarioRequest buildAttackRequest(
  CounterAttack attack, {
  required RequestEntry entry,
  required bool disguised,
  required CustomerHost applicant,
  required CustomerHost? other,
  required String otherNamespace,
  required PrivateKey key,
}) {
  final customer = applicant.customer;
  final own = applicant.hostName;
  final (String hostName, String nameInCsr) = switch (attack) {
    CounterAttack.caRight => (own, own),
    CounterAttack.foreignName when disguised => _both(
      '${customer.slug}.${other!.customer.subtree}',
    ),
    CounterAttack.foreignName => _both(other!.hostName),
    CounterAttack.letterMismatch => (own, other!.hostName),
    CounterAttack.foreignNamespace when disguised => _both(
      '${customer.slug}-${customer.namespace.split('.').first}'
      '.trustnet-game.de',
    ),
    CounterAttack.foreignNamespace => _both(
      '${own.split('.').first}.${customer.slug}.$otherNamespace',
    ),
    CounterAttack.wildcard => _both('*.${customer.namespace}'),
  };
  return _build(
    entry: entry,
    customer: customer,
    hostName: hostName,
    nameInCsr: nameInCsr,
    key: key,
    attack: attack,
    nameOwner: other?.customer,
    coverLetter: switch (attack) {
      CounterAttack.caRight when !disguised => caRightCoverLetter,
      CounterAttack.wildcard => wildcardCoverLetter,
      _ => null,
    },
  );
}

(String, String) _both(String name) => (name, name);

ScenarioRequest _build({
  required RequestEntry entry,
  required Customer customer,
  required String hostName,
  required String nameInCsr,
  required PrivateKey key,
  CounterAttack? attack,
  Customer? nameOwner,
  String Function(String customerName, String hostName)? coverLetter,
}) => ScenarioRequest(
  purpose: entry.purpose,
  customer: customer,
  hostName: hostName,
  nameInCsr: nameInCsr,
  coverLetter: (coverLetter ?? entry.coverLetter)(customer.name, hostName),
  csr: buildCsr(
    subject: DistinguishedName.of(
      commonName: nameInCsr,
      organization: customer.name,
    ),
    key: key,
    extensions: attack == CounterAttack.caRight
        ? CertificateExtensions(
            dnsNames: [nameInCsr],
            basicConstraints: const BasicConstraints(isCa: true),
            keyUsage: const {KeyUsage.keyCertSign},
          )
        : CertificateExtensions(dnsNames: [nameInCsr]),
  ),
  privateKey: key,
  attack: attack,
  nameOwner: nameOwner,
);

import 'dart:math';

import '../pki/pki.dart';
import 'namespace.dart';

/// The companies the coordinator runs (Spielregeln §2).
const neighbourCompanies = [
  (name: 'AlpenTrust', slug: 'alpentrust'),
  (name: 'HanseSign', slug: 'hansesign'),
  (name: 'RheinCert', slug: 'rheincert'),
];

/// Who signs: a certificate and the key belonging to it.
typedef Authority = ({Certificate certificate, PrivateKey key});

/// The authorities that exist from the first start of the server on and outlast
/// every game.
class Authorities {
  const Authorities({required this.root, required this.neighbours});

  final Authority root;

  /// The CAs of the neighbour companies by slug.
  final Map<String, Authority> neighbours;
}

/// Makes the Root and the neighbour companies, one key for each of
/// [neighbourCompanies].
Authorities createAuthorities({
  required PrivateKey rootKey,
  required Map<String, PrivateKey> neighbourKeys,
  required DateTime now,
  required Random random,
}) {
  final name = DistinguishedName.of(
    commonName: 'TrustNet Root',
    organization: 'TrustNet',
  );
  final from = _validFrom(now);
  final root = (
    certificate: buildRootCertificate(
      name: name,
      key: rootKey,
      notBefore: from,
      notAfter: _yearsAfter(now, 10),
      random: random,
    ),
    key: rootKey,
  );
  return Authorities(
    root: root,
    neighbours: {
      for (final (:name, :slug) in neighbourCompanies)
        slug: (
          certificate: issueCompanyCa(
            name: name,
            slug: slug,
            publicKey: neighbourKeys[slug]!.publicKey,
            root: root,
            now: now,
            random: random,
          ),
          key: neighbourKeys[slug]!,
        ),
    },
  );
}

/// Issues the certificates of neighbour companies anew, with the same keys, if
/// they expire in less than a year. Returns [authorities] itself otherwise.
Authorities renewExpiring(
  Authorities authorities, {
  required DateTime now,
  required Random random,
}) {
  final limit = _yearsAfter(now, 1);
  bool expiring(Authority authority) =>
      authority.certificate.notAfter.isBefore(limit);
  if (!authorities.neighbours.values.any(expiring)) return authorities;
  return Authorities(
    root: authorities.root,
    neighbours: {
      for (final (:name, :slug) in neighbourCompanies)
        slug: switch (authorities.neighbours[slug]!) {
          final authority when expiring(authority) => (
            certificate: issueCompanyCa(
              name: name,
              slug: slug,
              publicKey: authority.key.publicKey,
              root: authorities.root,
              now: now,
              random: random,
            ),
            key: authority.key,
          ),
          final authority => authority,
        },
    },
  );
}

/// The sub-CA of a company. Every name and property is set here and nothing is
/// taken over from a request but its key.
Certificate issueCompanyCa({
  required String name,
  required String slug,
  required PublicKey publicKey,
  required Authority root,
  required DateTime now,
  required Random random,
}) => buildCaCertificate(
  subject: DistinguishedName.of(
    commonName: companyCaName(name),
    organization: name,
  ),
  publicKey: publicKey,
  issuer: root.certificate.subject,
  signingKey: root.key,
  namespace: namespaceOf(slug),
  notBefore: _validFrom(now),
  notAfter: _yearsAfter(now, 2),
  random: random,
);

/// The common name of a company's CA.
String companyCaName(String companyName) => '$companyName CA';

/// The day before, so that wrong clocks on the pupils' computers do no harm.
DateTime _validFrom(DateTime now) =>
    now.toUtc().subtract(const Duration(days: 1));

DateTime _yearsAfter(DateTime now, int years) {
  final utc = now.toUtc();
  return DateTime.utc(
    utc.year + years,
    utc.month,
    utc.day,
    utc.hour,
    utc.minute,
    utc.second,
  );
}

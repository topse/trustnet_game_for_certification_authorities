import 'dart:math';

import '../pki/pki.dart';
import 'namespace.dart';

/// The companies the coordinator runs (Spielregeln §2).
const neighbourCompanies = [
  (name: 'AlpenTrust', slug: 'alpentrust'),
  (name: 'HanseSign', slug: 'hansesign'),
  (name: 'RheinCert', slug: 'rheincert'),
];

/// The namespace of the foreign CA: the whole game, so that nothing but its name
/// and key set it apart (Katalog K2).
const _foreignNamespace = 'trustnet.game';

/// Who signs: a certificate and the key belonging to it.
typedef Authority = ({Certificate certificate, PrivateKey key});

/// The authorities that exist from the first start of the server on and outlast
/// every game.
class Authorities {
  const Authorities({
    required this.root,
    required this.neighbours,
    required this.foreignRoot,
    required this.foreignCa,
  });

  final Authority root;

  /// The CAs of the neighbour companies by slug.
  final Map<String, Authority> neighbours;

  /// A second Root that nobody trusts, and the CA below it (Katalog K2).
  final Authority foreignRoot;
  final Authority foreignCa;
}

/// Makes the Root, the neighbour companies (one key for each of
/// [neighbourCompanies]) and the foreign CAs.
Authorities createAuthorities({
  required PrivateKey rootKey,
  required Map<String, PrivateKey> neighbourKeys,
  required PrivateKey foreignRootKey,
  required PrivateKey foreignCaKey,
  required DateTime now,
  required Random random,
}) {
  final root = _createRoot(
    DistinguishedName.of(commonName: 'TrustNet Root', organization: 'TrustNet'),
    rootKey,
    now: now,
    random: random,
  );
  final (:foreignRoot, :foreignCa) = createForeignAuthorities(
    rootKey: foreignRootKey,
    caKey: foreignCaKey,
    now: now,
    random: random,
  );
  return Authorities(
    root: root,
    foreignRoot: foreignRoot,
    foreignCa: foreignCa,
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

/// Makes the foreign Root and its CA like their real counterparts.
({Authority foreignRoot, Authority foreignCa}) createForeignAuthorities({
  required PrivateKey rootKey,
  required PrivateKey caKey,
  required DateTime now,
  required Random random,
}) {
  final root = _createRoot(
    DistinguishedName.of(commonName: 'Global Trust Root'),
    rootKey,
    now: now,
    random: random,
  );
  return (
    foreignRoot: root,
    foreignCa: (
      certificate: _foreignCa(caKey.publicKey, root, now: now, random: random),
      key: caKey,
    ),
  );
}

Authority _createRoot(
  DistinguishedName name,
  PrivateKey key, {
  required DateTime now,
  required Random random,
}) => (
  certificate: buildRootCertificate(
    name: name,
    key: key,
    notBefore: _validFrom(now),
    notAfter: _yearsAfter(now, 10),
    random: random,
  ),
  key: key,
);

Certificate _foreignCa(
  PublicKey publicKey,
  Authority root, {
  required DateTime now,
  required Random random,
}) => _issueCa(
  subject: DistinguishedName.of(commonName: 'SecureSign CA'),
  publicKey: publicKey,
  root: root,
  namespace: _foreignNamespace,
  now: now,
  random: random,
);

/// The CA of the disguised K2, below a foreign Root that bears the name of the
/// real one. Only the signature and the fingerprint give it away, so it claims
/// the identifier of the real Root's key.
Authority disguisedForeignCa(
  Authorities authorities, {
  required Random random,
}) {
  final (:certificate, :key) = authorities.foreignCa;
  final root = authorities.root.certificate;
  return (
    certificate: buildCaCertificate(
      subject: DistinguishedName.of(commonName: 'TrustNet Services CA'),
      publicKey: key.publicKey,
      issuer: root.subject,
      signingKey: authorities.foreignRoot.key,
      namespace: _foreignNamespace,
      notBefore: certificate.notBefore,
      notAfter: certificate.notAfter,
      random: random,
      authorityKeyId: root.extensions.subjectKeyId,
    ),
    key: key,
  );
}

/// Issues the certificates of neighbour companies and of the foreign CA anew, with the same keys, if
/// they expire in less than a year. Returns [authorities] itself otherwise.
Authorities renewExpiring(
  Authorities authorities, {
  required DateTime now,
  required Random random,
}) {
  final limit = _yearsAfter(now, 1);
  bool expiring(Authority authority) =>
      authority.certificate.notAfter.isBefore(limit);
  final foreignExpiring = expiring(authorities.foreignCa);
  if (!foreignExpiring && !authorities.neighbours.values.any(expiring)) {
    return authorities;
  }
  return Authorities(
    root: authorities.root,
    foreignRoot: authorities.foreignRoot,
    foreignCa: foreignExpiring
        ? (
            certificate: _foreignCa(
              authorities.foreignCa.key.publicKey,
              authorities.foreignRoot,
              now: now,
              random: random,
            ),
            key: authorities.foreignCa.key,
          )
        : authorities.foreignCa,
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
}) => _issueCa(
  subject: DistinguishedName.of(
    commonName: companyCaName(name),
    organization: name,
  ),
  publicKey: publicKey,
  root: root,
  namespace: namespaceOf(slug),
  now: now,
  random: random,
);

Certificate _issueCa({
  required DistinguishedName subject,
  required PublicKey publicKey,
  required Authority root,
  required String namespace,
  required DateTime now,
  required Random random,
}) => buildCaCertificate(
  subject: subject,
  publicKey: publicKey,
  issuer: root.certificate.subject,
  signingKey: root.key,
  namespace: namespace,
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

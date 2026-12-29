import 'package:test/test.dart';
import 'package:trustnet_server/domain/pki/pki.dart';

import 'support.dart';

DistinguishedName _name(String commonName) =>
    DistinguishedName.of(commonName: commonName);

Certificate _root(String keyName, String name) => buildRootCertificate(
  name: _name(name),
  key: key(keyName),
  notBefore: yesterday,
  notAfter: nextYear,
  random: seededRandom(1),
);

Certificate _ca(
  String name,
  String keyName, {
  String issuer = 'TrustNet Root',
  String signedBy = 'root',
}) => buildCaCertificate(
  subject: _name(name),
  publicKey: key(keyName).publicKey,
  issuer: _name(issuer),
  signingKey: key(signedBy),
  namespace: 'trustnet.game',
  notBefore: yesterday,
  notAfter: nextYear,
  random: seededRandom(2),
);

Certificate _leaf(
  String name, {
  required String issuer,
  required String signedBy,
  String holder = 'customer',
}) => buildCertificate(
  subject: _name(name),
  publicKey: key(holder).publicKey,
  issuer: _name(issuer),
  signingKey: key(signedBy),
  notBefore: yesterday,
  notAfter: nextYear,
  random: seededRandom(3),
  extensions: const CertificateExtensions(
    basicConstraints: BasicConstraints(isCa: false),
  ),
);

final _anchor = _root('root', 'TrustNet Root');
final _nordCert = _ca('NordCert CA', 'ca');
final _directory = DirectorySnapshot(
  root: _anchor,
  companies: [
    DirectoryCompany(
      caCertificate: _nordCert,
      namespace: 'nordcert.trustnet.game',
    ),
  ],
);

/// One line per link: origin, whether the issuer was found, whether the
/// signature matches and the defects. Not a record: those compare a list in
/// them by identity.
List<List<Object?>> _trace(
  Certificate certificate,
  List<Certificate> sentAlong,
  List<Defect> defects,
) => [
  for (final link in traceChain(
    certificate,
    [certificate, ...sentAlong],
    _directory,
    defects,
  ))
    [link.origin, link.issuerFound, link.signatureMatches, link.defects],
];

void main() {
  test('a flawless certificate leads over the directory to the Root', () {
    final leaf = _leaf('shop', issuer: 'NordCert CA', signedBy: 'ca');

    expect(_trace(leaf, [_nordCert], []), [
      [LinkOrigin.presented, true, true, <Defect>[]],
      [LinkOrigin.directory, true, true, <Defect>[]],
      [LinkOrigin.directory, true, null, <Defect>[]],
    ]);
  });

  test('K1: a self-signed certificate ends the way at once', () {
    final leaf = _leaf(
      'shop',
      issuer: 'shop',
      signedBy: 'attacker',
      holder: 'attacker',
    );

    expect(_trace(leaf, [_nordCert], [Defect.chain]), [
      [
        LinkOrigin.presented,
        false,
        null,
        [Defect.chain],
      ],
    ]);
  });

  test('K2: a foreign chain ends below its root, which is nowhere', () {
    final foreignCa = _ca(
      'SecureSign CA',
      'second',
      issuer: 'Global Trust Root',
      signedBy: 'other_root',
    );
    final leaf = _leaf('shop', issuer: 'SecureSign CA', signedBy: 'second');

    expect(_trace(leaf, [foreignCa], [Defect.chain]), [
      [LinkOrigin.presented, true, true, <Defect>[]],
      [
        LinkOrigin.sentAlong,
        false,
        null,
        [Defect.chain],
      ],
    ]);
  });

  test('K3: the directory CA of the name does not fit the signature', () {
    final forgedCa = _ca('NordCert CA', 'attacker', signedBy: 'attacker');
    final leaf = _leaf('shop', issuer: 'NordCert CA', signedBy: 'attacker');

    expect(_trace(leaf, [forgedCa], [Defect.chain, Defect.signature]), [
      [
        LinkOrigin.presented,
        true,
        false,
        [Defect.chain, Defect.signature],
      ],
      [LinkOrigin.directory, true, true, <Defect>[]],
      [LinkOrigin.directory, true, null, <Defect>[]],
    ]);
  });

  test('Z3: a customer as issuer carries the defect', () {
    final between = _leaf(
      'www',
      issuer: 'NordCert CA',
      signedBy: 'ca',
      holder: 'second',
    );
    final leaf = _leaf('shop', issuer: 'www', signedBy: 'second');

    expect(_trace(leaf, [between], [Defect.issuerNotCa]), [
      [LinkOrigin.presented, true, true, <Defect>[]],
      [
        LinkOrigin.sentAlong,
        true,
        true,
        [Defect.issuerNotCa],
      ],
      [LinkOrigin.directory, true, true, <Defect>[]],
      [LinkOrigin.directory, true, null, <Defect>[]],
    ]);
  });

  test('Z3 disguised: the defect is at the CA that let a customer be one', () {
    final between = _ca('www', 'second', issuer: 'NordCert CA', signedBy: 'ca');
    final leaf = _leaf('shop', issuer: 'www', signedBy: 'second');

    expect(_trace(leaf, [between], [Defect.issuerNotCa]), [
      [LinkOrigin.presented, true, true, <Defect>[]],
      [LinkOrigin.sentAlong, true, true, <Defect>[]],
      [
        LinkOrigin.directory,
        true,
        true,
        [Defect.issuerNotCa],
      ],
      [LinkOrigin.directory, true, null, <Defect>[]],
    ]);
  });

  test('defects of the certificate itself stay at it', () {
    final leaf = _leaf('shop', issuer: 'NordCert CA', signedBy: 'ca');

    final links = traceChain(
      leaf,
      [leaf, _nordCert],
      _directory,
      [Defect.purpose, Defect.revoked],
    );

    expect(links.first.defects, [Defect.purpose, Defect.revoked]);
    expect(links.skip(1).expand((link) => link.defects), isEmpty);
  });

  test('certificates naming each other as issuer end the way', () {
    final first = _leaf('one', issuer: 'two', signedBy: 'second');
    final second = _leaf(
      'two',
      issuer: 'one',
      signedBy: 'customer',
      holder: 'second',
    );

    expect(traceChain(first, [first, second], _directory, []), hasLength(2));
  });
}

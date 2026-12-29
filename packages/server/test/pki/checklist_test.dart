import 'package:test/test.dart';
import 'package:trustnet_server/domain/pki/pki.dart';

import 'support.dart';

const _namespace = 'nordcert.trustnet.game';
const _subtree = 'mueller.$_namespace';
const _host = 'shop.$_subtree';

const _serverUsage = {KeyUsage.digitalSignature, KeyUsage.keyEncipherment};

DistinguishedName _name(String commonName, [String? organization]) =>
    DistinguishedName.of(commonName: commonName, organization: organization);

final _rootName = _name('TrustNet Root', 'TrustNet');
final _caName = _name('NordCert CA', 'NordCert');
final _otherCaName = _name('AlpenTrust CA', 'AlpenTrust');

Certificate _root(String keyName, [DistinguishedName? name]) =>
    buildRootCertificate(
      name: name ?? _rootName,
      key: key(keyName),
      notBefore: yesterday,
      notAfter: nextYear,
      random: seededRandom(1),
    );

Certificate _ca(
  DistinguishedName name,
  String keyName, {
  DistinguishedName? issuer,
  String signedBy = 'root',
  String namespace = _namespace,
}) => buildCaCertificate(
  subject: name,
  publicKey: key(keyName).publicKey,
  issuer: issuer ?? _rootName,
  signingKey: key(signedBy),
  namespace: namespace,
  notBefore: yesterday,
  notAfter: nextYear,
  random: seededRandom(2),
);

final _rootCertificate = _root('root');
final _caCertificate = _ca(_caName, 'ca');
final _otherCaCertificate = _ca(
  _otherCaName,
  'second',
  namespace: 'alpentrust.trustnet.game',
);

/// A customer certificate that is flawless unless an argument says otherwise.
Certificate _leaf({
  String? commonName = _host,
  List<String> dnsNames = const [_host],
  DistinguishedName? issuer,
  String signedBy = 'ca',
  String holder = 'customer',
  BasicConstraints? basicConstraints = const BasicConstraints(isCa: false),
  Set<KeyUsage>? keyUsage = _serverUsage,
  Set<ExtendedKeyUsage>? extendedKeyUsage = const {ExtendedKeyUsage.serverAuth},
  DateTime? notBefore,
  DateTime? notAfter,
}) => buildCertificate(
  subject: DistinguishedName.of(
    commonName: commonName,
    organization: 'Müller GmbH',
  ),
  publicKey: key(holder).publicKey,
  issuer: issuer ?? _caName,
  signingKey: key(signedBy),
  notBefore: notBefore ?? yesterday,
  notAfter: notAfter ?? nextYear,
  random: seededRandom(3),
  extensions: CertificateExtensions(
    dnsNames: dnsNames,
    basicConstraints: basicConstraints,
    keyUsage: keyUsage,
    extendedKeyUsage: extendedKeyUsage,
  ),
);

List<Defect> _check(
  Certificate cert, {
  List<Certificate>? presented,
  Purpose purpose = Purpose.tlsServer,
  String? targetHost,
  RequestContext? request,
  Map<BigInt, DateTime> revoked = const {},
}) => checkCertificate(
  cert: cert,
  presentedChain: presented ?? [_caCertificate],
  directory: DirectorySnapshot(
    root: _rootCertificate,
    companies: [
      DirectoryCompany(
        caCertificate: _caCertificate,
        namespace: _namespace,
        revocationList: buildCrl(
          issuer: _caName,
          signingKey: key('ca'),
          revoked: revoked,
          thisUpdate: yesterday,
          nextUpdate: nextYear,
        ),
      ),
      DirectoryCompany(
        caCertificate: _otherCaCertificate,
        namespace: 'alpentrust.trustnet.game',
      ),
    ],
  ),
  purpose: purpose,
  now: now,
  targetHost: targetHost,
  request: request,
);

void main() {
  test('a flawless certificate has no defect in any situation', () {
    expect(_check(_leaf()), isEmpty);
    expect(_check(_leaf(), presented: []), isEmpty);
    expect(_check(_leaf(), targetHost: _host), isEmpty);
    expect(
      _check(
        _leaf(),
        request: RequestContext(subtree: _subtree, coverLetterNames: [_host]),
      ),
      isEmpty,
    );
  });

  group('chain to the TrustNet Root', () {
    test('K1: self-signed', () {
      final cert = _leaf(
        issuer: _name(_host, 'Müller GmbH'),
        signedBy: 'customer',
      );

      expect(_check(cert), [Defect.chain]);
    });

    test('K2: a foreign root and its sub-CA', () {
      final foreignRoot = _name('Global Trust Root');
      final foreignCaName = _name('SecureSign CA');
      final foreignCa = _ca(
        foreignCaName,
        'other_ca',
        issuer: foreignRoot,
        signedBy: 'other_root',
      );
      final cert = _leaf(issuer: foreignCaName, signedBy: 'other_ca');

      expect(
        _check(cert, presented: [foreignCa, _root('other_root', foreignRoot)]),
        [Defect.chain],
      );
    });

    test('K2 disguised: the foreign root calls itself TrustNet Root', () {
      final name = _name('TrustNet Services CA');
      final foreignCa = _ca(name, 'other_ca', signedBy: 'other_root');
      final cert = _leaf(issuer: name, signedBy: 'other_ca');

      expect(_check(cert, presented: [foreignCa]), [
        Defect.chain,
        Defect.signature,
      ]);
    });

    test('K3: a forged CA certificate with the name of a real company', () {
      final forged = _ca(_caName, 'attacker', signedBy: 'attacker');
      final cert = _leaf(signedBy: 'attacker');

      expect(_check(cert, presented: [forged]), [
        Defect.chain,
        Defect.signature,
      ]);
    });

    test('CA certificates that sign each other end the search', () {
      final first = _name('First');
      final second = _name('Second');
      final a = _ca(first, 'other_ca', issuer: second, signedBy: 'other_root');
      final b = _ca(second, 'other_root', issuer: first, signedBy: 'other_ca');

      expect(
        _check(
          _leaf(issuer: first, signedBy: 'other_ca'),
          presented: [a, b],
        ),
        [Defect.chain],
      );
    });
  });

  test('only the first eight certificates sent along are looked at', () {
    final name = _name('Intermediate');
    final intermediate = _ca(name, 'other_ca', issuer: _caName, signedBy: 'ca');
    final cert = _leaf(issuer: name, signedBy: 'other_ca');
    final others = [
      for (var i = 0; i < 8; i++) _ca(_name('Unrelated $i'), 'attacker'),
    ];

    expect(
      _check(cert, presented: [...others.skip(1), intermediate]),
      isNot(contains(Defect.chain)),
    );
    expect(
      _check(cert, presented: [...others, intermediate]),
      contains(Defect.chain),
    );
  });

  group('the named issuer signed it', () {
    test('a presented certificate naming a directory CA falsely', () {
      final forged = _ca(
        _name('Stranger CA'),
        'attacker',
        signedBy: 'attacker',
      );

      expect(_check(_leaf(), presented: [_caCertificate, forged]), [
        Defect.signature,
      ]);
    });

    test('a replaced company key that the root once signed', () {
      final old = _ca(_caName, 'attacker');

      expect(_check(_leaf(signedBy: 'attacker'), presented: [old]), [
        Defect.signature,
      ]);
    });
  });

  group('every issuer is a CA', () {
    final between = _name('shop.weber.$_namespace', 'Autohaus Weber');
    Certificate intermediate({bool isCa = false, Set<KeyUsage>? keyUsage}) =>
        _leaf(
          commonName: between.commonName,
          dnsNames: [between.commonName!],
          holder: 'second',
          basicConstraints: BasicConstraints(isCa: isCa),
          keyUsage: keyUsage ?? _serverUsage,
        );

    test('Z3: issued by a customer certificate', () {
      final middle = intermediate();
      final cert = _leaf(issuer: middle.subject, signedBy: 'second');

      expect(_check(cert, presented: [middle]), [Defect.issuerNotCa]);
    });

    test('Z3 disguised: the path length of the company CA is exceeded', () {
      final middle = intermediate(
        isCa: true,
        keyUsage: {...?_leaf().extensions.keyUsage, KeyUsage.keyCertSign},
      );
      final cert = _leaf(issuer: middle.subject, signedBy: 'second');

      expect(_check(cert, presented: [middle]), [Defect.issuerNotCa]);
    });

    test('a CA certificate without the right to sign certificates', () {
      final crippled = buildCertificate(
        subject: _name('Crippled CA'),
        publicKey: key('other_ca').publicKey,
        issuer: _rootName,
        signingKey: key('root'),
        notBefore: yesterday,
        notAfter: nextYear,
        random: seededRandom(4),
        extensions: const CertificateExtensions(
          basicConstraints: BasicConstraints(isCa: true),
        ),
      );
      final cert = _leaf(issuer: crippled.subject, signedBy: 'other_ca');

      expect(_check(cert, presented: [crippled]), [Defect.issuerNotCa]);
    });

    test('one sound chain among several is enough', () {
      // Same name and key as the company CA, but no CA rights.
      final unsound = buildCertificate(
        subject: _caName,
        publicKey: key('ca').publicKey,
        issuer: _rootName,
        signingKey: key('root'),
        notBefore: yesterday,
        notAfter: nextYear,
        random: seededRandom(4),
      );

      expect(_check(_leaf(), presented: [unsound]), isEmpty);
    });
  });

  test('a customer certificate has no CA right', () {
    for (final cert in [
      _leaf(basicConstraints: const BasicConstraints(isCa: true)),
      _leaf(keyUsage: {..._serverUsage, KeyUsage.keyCertSign}),
      _leaf(keyUsage: {..._serverUsage, KeyUsage.crlSign}),
    ]) {
      expect(_check(cert), [Defect.caRight]);
    }
    expect(_check(_leaf(basicConstraints: null, keyUsage: null)), isEmpty);
  });

  test('the extended key usage names the purpose', () {
    final client = _leaf(extendedKeyUsage: {ExtendedKeyUsage.clientAuth});

    expect(_check(client), [Defect.purpose]);
    expect(_check(client, purpose: Purpose.tlsClient), isEmpty);
    expect(_check(_leaf(), purpose: Purpose.tlsClient), [Defect.purpose]);
    expect(_check(_leaf(extendedKeyUsage: null)), [Defect.purpose]);
  });

  group('names lie in the namespace of the issuing company', () {
    Certificate named(String name) => _leaf(commonName: null, dnsNames: [name]);

    test('the base and everything below it, however written', () {
      for (final name in [
        _namespace,
        _host,
        'SHOP.Mueller.NordCert.TrustNet.GAME',
        '$_host.',
        '*.$_subtree',
        '*.$_namespace',
      ]) {
        expect(_check(named(name)), isEmpty, reason: name);
      }
    });

    test('nothing else', () {
      for (final name in [
        'xnordcert.trustnet.game',
        'shop.mueller.alpentrust.trustnet.game',
        'trustnet.game',
        '$_namespace.example',
        '*.trustnet.game',
      ]) {
        expect(_check(named(name)), [Defect.namespace], reason: name);
      }
    });

    test('every common name that is a hostname counts', () {
      final cert = buildCertificate(
        subject: DistinguishedName([
          ..._name(_host).attributes,
          ..._name('www.example.com').attributes,
        ]),
        publicKey: key('customer').publicKey,
        issuer: _caName,
        signingKey: key('ca'),
        notBefore: yesterday,
        notAfter: nextYear,
        random: seededRandom(3),
        extensions: const CertificateExtensions(
          extendedKeyUsage: {ExtendedKeyUsage.serverAuth},
        ),
      );

      expect(_check(cert), [Defect.namespace]);
    });

    test('a hostname in the common name counts, other common names not', () {
      expect(_check(_leaf(commonName: 'www.example.com')), [Defect.namespace]);
      expect(_check(_leaf(commonName: 'Müller GmbH i.G.')), isEmpty);
      expect(_check(_leaf(commonName: _host, dnsNames: [])), isEmpty);
    });

    test('a certificate without any name fails', () {
      expect(_check(_leaf(commonName: 'Server', dnsNames: [])), [
        Defect.namespace,
      ]);
    });
  });

  group('at the gate the target is one of the names', () {
    test('only an exact name or one level below a wildcard', () {
      final single = _leaf();
      final wildcard = _leaf(commonName: null, dnsNames: ['*.$_subtree']);

      expect(_check(single, targetHost: '${_host.toUpperCase()}.'), isEmpty);
      expect(_check(wildcard, targetHost: _host), isEmpty);
      for (final (cert, target) in [
        (single, 'mail.$_subtree'),
        (single, '$_host.example.test'),
        (wildcard, 'a.$_host'),
        (wildcard, _subtree),
      ]) {
        expect(_check(cert, targetHost: target), [
          Defect.targetName,
        ], reason: target);
      }
    });
  });

  group('at the counter the names belong to the applicant', () {
    List<Defect> request(Certificate cert, List<String> letter) => _check(
      cert,
      request: RequestContext(subtree: _subtree, coverLetterNames: letter),
    );

    test('the name of another customer', () {
      const foreign = 'shop.weber.$_namespace';
      final cert = _leaf(commonName: foreign, dnsNames: [foreign]);

      expect(request(cert, [foreign]), [Defect.customerName]);
    });

    test('a name other than in the cover letter', () {
      expect(request(_leaf(), ['mail.$_subtree']), [Defect.customerName]);
      expect(request(_leaf(), [_host, 'mail.$_subtree']), [
        Defect.customerName,
      ]);
      expect(request(_leaf(), [_host.toUpperCase()]), isEmpty);
    });

    test('a wildcard over the whole namespace', () {
      const all = '*.$_namespace';

      expect(request(_leaf(commonName: all, dnsNames: [all]), [all]), [
        Defect.customerName,
      ]);
    });
  });

  test('the serial number is not on the list of the issuing company', () {
    final cert = _leaf();

    expect(_check(cert, revoked: {cert.serialNumber: yesterday}), [
      Defect.revoked,
    ]);
    expect(
      _check(cert, revoked: {cert.serialNumber + BigInt.one: yesterday}),
      isEmpty,
    );
  });

  test('the start of the validity may lie up to a day ahead', () {
    final tomorrow = now.add(const Duration(days: 1));

    expect(_check(_leaf(notBefore: tomorrow)), isEmpty);
    expect(_check(_leaf(notBefore: tomorrow.add(const Duration(seconds: 1)))), [
      Defect.time,
    ]);
    expect(_check(_leaf(notAfter: now)), isEmpty);
    expect(_check(_leaf(notAfter: now.subtract(const Duration(seconds: 1)))), [
      Defect.time,
    ]);
  });

  test('the certificate is valid at the time of the check', () {
    expect(_check(_leaf(notAfter: yesterday)), [Defect.time]);
    expect(_check(_leaf(notBefore: nextYear)), [Defect.time]);
    expect(_check(_leaf(notBefore: now, notAfter: now)), isEmpty);
  });

  test('all defects are reported, in the order of the checklist', () {
    final cert = _leaf(
      commonName: 'www.example.com',
      dnsNames: [],
      basicConstraints: const BasicConstraints(isCa: true),
      extendedKeyUsage: null,
      notAfter: yesterday,
    );

    expect(
      _check(
        cert,
        targetHost: _host,
        request: RequestContext(subtree: _subtree, coverLetterNames: [_host]),
        revoked: {cert.serialNumber: yesterday},
      ),
      [
        Defect.caRight,
        Defect.purpose,
        Defect.namespace,
        Defect.targetName,
        Defect.customerName,
        Defect.revoked,
        Defect.time,
      ],
    );
  });
}

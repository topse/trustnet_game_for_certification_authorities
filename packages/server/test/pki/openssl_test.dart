import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/pki/pki.dart';

import 'support.dart';

void main() {
  group('reading what OpenSSL made', () {
    Certificate read(String name) => readCertificate(fixture(name));
    final leafName = DistinguishedName.of(
      commonName: 'shop.mueller.nordcert.trustnet.game',
      organization: 'Müller GmbH',
    );

    test('root and company CA with their extensions', () {
      final root = read('root.pem');
      final ca = read('ca.pem');

      expect('${root.subject}', 'CN=TrustNet Root, O=TrustNet');
      expect(root.extensions.basicConstraints!.isCa, isTrue);
      expect(root.extensions.keyUsage, {
        KeyUsage.keyCertSign,
        KeyUsage.crlSign,
      });
      expect(ca.serialNumber, BigInt.from(0x1001));
      expect(ca.issuer, root.subject);
      expect(ca.extensions.basicConstraints!.pathLength, 0);
      expect(ca.extensions.nameConstraints!.permittedDnsNames, [
        'nordcert.trustnet.game',
      ]);
      expect(ca.extensions.authorityKeyId, root.extensions.subjectKeyId);
      expect(ca.publicKey, key('ca').publicKey);
      expect(verifySignature(ca, root.publicKey), isTrue);
    });

    test('customer certificate with SAN, EKU and an unknown extension', () {
      for (final name in [
        'leaf_sha256.pem',
        'leaf_sha256.der',
        'leaf_with_text.pem',
      ]) {
        final leaf = read(name);

        expect(leaf.subject, leafName, reason: name);
        expect(leaf.serialNumber, BigInt.from(0x2002));
        expect(leaf.extensions.dnsNames, [
          'shop.mueller.nordcert.trustnet.game',
          '*.mueller.nordcert.trustnet.game',
        ]);
        expect(leaf.extensions.basicConstraints!.isCa, isFalse);
        expect(leaf.extensions.extendedKeyUsage, {
          ExtendedKeyUsage.serverAuth,
          ExtendedKeyUsage.clientAuth,
        });
        expect(verifySignature(leaf, read('ca.pem').publicKey), isTrue);
      }
    });

    test('other RSA signature algorithms are verified', () {
      for (final (name, algorithm) in [
        ('leaf_sha384.pem', SignatureAlgorithm.sha384Rsa),
        ('leaf_sha512.pem', SignatureAlgorithm.sha512Rsa),
        ('leaf_sha1.pem', SignatureAlgorithm.sha1Rsa),
      ]) {
        final leaf = read(name);

        expect(leaf.signatureAlgorithm, algorithm, reason: name);
        expect(verifySignature(leaf, key('ca').publicKey), isTrue);
        expect(verifySignature(leaf, key('root').publicKey), isFalse);
      }
    });

    test('a PSS signature is read but never matches', () {
      final leaf = read('leaf_pss.pem');

      expect(leaf.signatureAlgorithm, SignatureAlgorithm.unsupported);
      expect(verifySignature(leaf, key('ca').publicKey), isFalse);
    });

    test('an EC key is read and marked as not RSA', () {
      final ec = read('ec.pem');
      final request = readCsr(fixture('ec_request.pem'));

      expect(ec.publicKey.isRsa, isFalse);
      expect(ec.publicKey.bitLength, isNull);
      expect(ec.signatureAlgorithm, SignatureAlgorithm.unsupported);
      expect(verifySignature(ec, ec.publicKey), isFalse);
      expect(request.publicKey.isRsa, isFalse);
      expect('${request.subject}', 'CN=Elliptic Request');
    });

    test('names in every common string type', () {
      final umlaut = DistinguishedName.of(
        commonName: 'Müller CA',
        organization: 'Test',
      );

      expect(read('name_t61.pem').subject, umlaut);
      expect(read('name_bmp.pem').subject, umlaut);
      expect(
        read('name_printable.pem').subject,
        DistinguishedName.of(commonName: 'Muster CA', organization: 'Test'),
      );
    });

    test('GeneralizedTime', () {
      final cert = read('generalized_time.pem');

      expect(cert.notBefore, DateTime.utc(2026));
      expect(cert.notAfter, DateTime.utc(2060));
    });

    test('a CA request as XCA makes it', () {
      for (final name in ['ca_request.pem', 'ca_request.der']) {
        final csr = readCsr(fixture(name));

        expect('${csr.subject}', 'CN=NordCert CA', reason: name);
        expect(csr.publicKey, key('ca').publicKey);
        expect(csr.extensions.basicConstraints!.isCa, isTrue);
        expect(csr.extensions.keyUsage, {
          KeyUsage.keyCertSign,
          KeyUsage.crlSign,
        });
        expect(verifySignature(csr, csr.publicKey), isTrue);
      }
    });

    test('a revocation list', () {
      for (final name in ['crl.pem', 'crl.der']) {
        final crl = readCrl(fixture(name));

        expect(crl.issuer, read('ca.pem').subject, reason: name);
        expect(crl.revoked, {
          BigInt.from(0x2002): DateTime.utc(2026, 12, 1, 12),
          BigInt.from(0x2003): DateTime.utc(2026, 12, 2, 12),
        });
        expect(verifySignature(crl, key('ca').publicKey), isTrue);
      }
    });
  });

  group('OpenSSL accepts what this module builds', () {
    late Directory folder;
    setUpAll(() => folder = Directory.systemTemp.createTempSync('pki'));
    tearDownAll(() => folder.deleteSync(recursive: true));

    String file(String name, String content) =>
        (File('${folder.path}/$name')..writeAsStringSync(content)).path;

    String openssl(List<String> arguments) {
      final result = Process.runSync(
        'openssl',
        arguments,
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      expect(result.exitCode, 0, reason: '${result.stderr}');
      return '${result.stdout}${result.stderr}';
    }

    String text(String kind, String path) => openssl([
      kind,
      '-in',
      path,
      '-noout',
      '-text',
      '-nameopt',
      'utf8,sep_comma_plus_space',
    ]);

    final rootName = DistinguishedName.of(
      commonName: 'TrustNet Root',
      organization: 'TrustNet',
    );
    final caName = DistinguishedName.of(
      commonName: 'Nördlich CA',
      organization: 'Nördlich',
    );
    // OpenSSL checks validity against the real clock.
    final from = DateTime.utc(2020);
    final until = DateTime.utc(2060);

    test('a chain passes verify and shows the same values', () {
      final root = buildRootCertificate(
        name: rootName,
        key: key('root'),
        notBefore: from,
        notAfter: until,
        random: seededRandom(),
      );
      final ca = buildCaCertificate(
        subject: caName,
        publicKey: key('ca').publicKey,
        issuer: rootName,
        signingKey: key('root'),
        namespace: 'noerdlich.trustnet.game',
        notBefore: from,
        notAfter: until,
        random: seededRandom(2),
      );
      final leaf = buildCertificate(
        subject: DistinguishedName.of(
          commonName: 'shop.mueller.noerdlich.trustnet.game',
          organization: 'Müller GmbH',
        ),
        publicKey: key('customer').publicKey,
        issuer: caName,
        signingKey: key('ca'),
        notBefore: from,
        notAfter: until,
        random: seededRandom(3),
        extensions: const CertificateExtensions(
          dnsNames: ['shop.mueller.noerdlich.trustnet.game'],
          basicConstraints: BasicConstraints(isCa: false),
          keyUsage: {KeyUsage.digitalSignature, KeyUsage.keyEncipherment},
          extendedKeyUsage: {ExtendedKeyUsage.serverAuth},
        ),
      );

      openssl([
        'verify',
        '-x509_strict',
        '-purpose',
        'sslserver',
        '-CAfile',
        file('root.pem', root.toPem()),
        '-untrusted',
        file('ca.pem', ca.toPem()),
        file('leaf.pem', leaf.toPem()),
      ]);

      final caText = text('x509', '${folder.path}/ca.pem');
      expect(caText, contains('Subject: CN=Nördlich CA, O=Nördlich'));
      expect(caText, contains('Issuer: CN=TrustNet Root, O=TrustNet'));
      expect(caText, contains('CA:TRUE, pathlen:0'));
      expect(caText, contains('Certificate Sign, CRL Sign'));
      expect(caText, contains('DNS:noerdlich.trustnet.game'));
      expect(caText, isNot(contains('Name Constraints: critical')));
      expect(caText, contains('sha256WithRSAEncryption'));
      final leafText = text('x509', '${folder.path}/leaf.pem');
      expect(leafText, contains('O=Müller GmbH'));
      expect(leafText, contains('DNS:shop.mueller.noerdlich.trustnet.game'));
      expect(leafText, contains('CA:FALSE'));
      expect(leafText, contains('Digital Signature, Key Encipherment'));
      expect(leafText, contains('TLS Web Server Authentication'));
      expect(leafText, contains('Not After : Jan  1 00:00:00 2060 GMT'));
      final serial = openssl([
        'x509',
        '-in',
        '${folder.path}/leaf.pem',
        '-noout',
        '-serial',
      ]);
      expect(
        BigInt.parse(serial.trim().split('=')[1], radix: 16),
        leaf.serialNumber,
      );
    });

    test('a CSR passes req -verify', () {
      final csr = buildCsr(
        subject: caName,
        key: key('customer'),
        extensions: const CertificateExtensions(
          dnsNames: ['shop.example'],
          keyUsage: {KeyUsage.keyCertSign},
        ),
      );
      final path = file('request.pem', csr.toPem());

      expect(
        openssl(['req', '-in', path, '-noout', '-verify']),
        contains('verify OK'),
      );
      final shown = text('req', path);
      expect(shown, contains('Subject: CN=Nördlich CA, O=Nördlich'));
      expect(shown, contains('DNS:shop.example'));
      expect(shown, contains('Certificate Sign'));
    });

    test('a revocation list passes crl verification', () {
      final ca = buildCaCertificate(
        subject: caName,
        publicKey: key('ca').publicKey,
        issuer: rootName,
        signingKey: key('root'),
        namespace: 'noerdlich.trustnet.game',
        notBefore: from,
        notAfter: until,
        random: seededRandom(2),
      );
      final crl = buildCrl(
        issuer: caName,
        signingKey: key('ca'),
        revoked: {BigInt.from(0x4711): DateTime.utc(2026, 12, 1)},
        thisUpdate: from,
        nextUpdate: until,
      );
      final path = file('list.pem', crl.toPem());

      expect(
        openssl([
          'crl',
          '-in',
          path,
          '-noout',
          '-CAfile',
          file('crl_ca.pem', ca.toPem()),
        ]),
        contains('verify OK'),
      );
      expect(text('crl', path), contains('Serial Number: 4711'));
    });

    test('a stored private key is a valid PKCS#8 key', () {
      final path = '${folder.path}/key.der';
      File(path).writeAsBytesSync(key('second').encoded);

      openssl(['rsa', '-inform', 'DER', '-in', path, '-noout', '-check']);
    });
  }, skip: opensslSkip);
}

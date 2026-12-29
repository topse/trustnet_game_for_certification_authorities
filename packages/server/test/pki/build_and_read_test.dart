import 'dart:convert';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/pki/pki.dart';

import 'support.dart';

void main() {
  final rootName = DistinguishedName.of(
    commonName: 'TrustNet Root',
    organization: 'TrustNet',
  );
  final caName = DistinguishedName.of(
    commonName: 'Nördlich CA',
    organization: 'Nördlich',
  );

  Certificate root() => buildRootCertificate(
    name: rootName,
    key: key('root'),
    notBefore: yesterday,
    notAfter: nextYear,
    random: seededRandom(),
  );

  Certificate ca() => buildCaCertificate(
    subject: caName,
    publicKey: key('ca').publicKey,
    issuer: rootName,
    signingKey: key('root'),
    namespace: 'noerdlich.trustnet.game',
    notBefore: yesterday,
    notAfter: nextYear,
    random: seededRandom(2),
  );

  test('a built root reads back with its values and signs itself', () {
    final cert = readCertificate(utf8.encode(root().toPem()));

    expect(cert.subject, rootName);
    expect(cert.issuer, rootName);
    expect('${cert.subject}', 'CN=TrustNet Root, O=TrustNet');
    expect(cert.notBefore, yesterday);
    expect(cert.notAfter, nextYear);
    expect(cert.publicKey, key('root').publicKey);
    expect(cert.serialNumber > BigInt.zero, isTrue);
    expect(cert.signatureAlgorithm, SignatureAlgorithm.sha256Rsa);
    expect(cert.extensions.basicConstraints!.isCa, isTrue);
    expect(cert.extensions.basicConstraints!.pathLength, isNull);
    expect(cert.extensions.keyUsage, {KeyUsage.keyCertSign, KeyUsage.crlSign});
    expect(verifySignature(cert, cert.publicKey), isTrue);
    expect(verifySignature(cert, key('ca').publicKey), isFalse);
  });

  test('a company CA carries path length, name constraints and key ids', () {
    final issued = ca();
    final cert = readCertificate(issued.encoded);

    expect(cert, issued);
    expect(cert.subject, caName);
    expect(cert.extensions.basicConstraints!.pathLength, 0);
    expect(cert.extensions.nameConstraints!.permittedDnsNames, [
      'noerdlich.trustnet.game',
    ]);
    expect(cert.extensions.nameConstraints!.isCritical, isFalse);
    expect(cert.extensions.subjectKeyId, hasLength(20));
    expect(cert.extensions.authorityKeyId, root().extensions.subjectKeyId);
    expect(verifySignature(cert, key('root').publicKey), isTrue);
  });

  test('a customer certificate takes any extensions and issuer name', () {
    final cert = readCertificate(
      buildCertificate(
        subject: DistinguishedName.of(commonName: 'shop.example'),
        publicKey: key('customer').publicKey,
        issuer: caName,
        signingKey: key('attacker'),
        notBefore: now,
        notAfter: DateTime.utc(2060),
        random: seededRandom(3),
        extensions: const CertificateExtensions(
          dnsNames: ['shop.example', '*.shop.example'],
          basicConstraints: BasicConstraints(isCa: true),
          keyUsage: {KeyUsage.digitalSignature, KeyUsage.keyCertSign},
          extendedKeyUsage: {ExtendedKeyUsage.clientAuth},
          nameConstraints: NameConstraints(permittedDnsNames: ['example']),
        ),
      ).encoded,
    );

    expect(cert.issuer, caName);
    expect(cert.notAfter, DateTime.utc(2060));
    expect(cert.extensions.dnsNames, ['shop.example', '*.shop.example']);
    expect(cert.extensions.basicConstraints!.isCa, isTrue);
    expect(cert.extensions.keyUsage, {
      KeyUsage.digitalSignature,
      KeyUsage.keyCertSign,
    });
    expect(cert.extensions.extendedKeyUsage, {ExtendedKeyUsage.clientAuth});
    expect(verifySignature(cert, key('attacker').publicKey), isTrue);
    expect(verifySignature(cert, key('ca').publicKey), isFalse);
  });

  test('a certificate without extensions has none', () {
    final cert = buildCertificate(
      subject: caName,
      publicKey: key('customer').publicKey,
      issuer: caName,
      signingKey: key('customer'),
      notBefore: now,
      notAfter: nextYear,
      random: seededRandom(),
    );

    expect(cert.extensions.basicConstraints, isNull);
    expect(cert.extensions.keyUsage, isNull);
    expect(cert.extensions.extendedKeyUsage, isNull);
    expect(cert.extensions.nameConstraints, isNull);
    expect(cert.extensions.dnsNames, isEmpty);
  });

  test('serial numbers are positive and follow the passed random source', () {
    BigInt serial(int seed) => buildRootCertificate(
      name: rootName,
      key: key('root'),
      notBefore: yesterday,
      notAfter: nextYear,
      random: seededRandom(seed),
    ).serialNumber;

    expect(serial(1), serial(1));
    expect(serial(1), isNot(serial(2)));
  });

  test('a CSR reads back with subject, key, requests and own signature', () {
    final csr = readCsr(
      utf8.encode(
        buildCsr(
          subject: caName,
          key: key('customer'),
          extensions: const CertificateExtensions(
            dnsNames: ['shop.example'],
            basicConstraints: BasicConstraints(isCa: true),
          ),
        ).toPem(),
      ),
    );

    expect(csr.subject, caName);
    expect(csr.publicKey, key('customer').publicKey);
    expect(csr.extensions.dnsNames, ['shop.example']);
    expect(csr.extensions.basicConstraints!.isCa, isTrue);
    expect(verifySignature(csr, csr.publicKey), isTrue);
    expect(verifySignature(csr, key('ca').publicKey), isFalse);
  });

  test('a revocation list reads back with its serial numbers', () {
    Crl build(Map<BigInt, DateTime> revoked) => buildCrl(
      issuer: caName,
      signingKey: key('ca'),
      revoked: revoked,
      thisUpdate: now,
      nextUpdate: nextYear,
    );
    final crl = readCrl(utf8.encode(build({BigInt.from(77): now}).toPem()));

    expect(crl.issuer, caName);
    expect(crl.thisUpdate, now);
    expect(crl.nextUpdate, nextYear);
    expect(crl.revoked, {BigInt.from(77): now});
    expect(crl.isRevoked(BigInt.from(77)), isTrue);
    expect(crl.isRevoked(BigInt.from(78)), isFalse);
    expect(verifySignature(crl, key('ca').publicKey), isTrue);
    expect(readCrl(build({}).encoded).revoked, isEmpty);
  });

  test('a generated key signs, and survives storing and loading', () {
    final generated = generateKey(bits: 1024, random: seededRandom(5));
    final loaded = readPrivateKey(generated.encoded);
    final cert = buildRootCertificate(
      name: rootName,
      key: loaded,
      notBefore: yesterday,
      notAfter: nextYear,
      random: seededRandom(),
    );

    expect(generated.publicKey.bitLength, 1024);
    expect(generated.publicKey.isRsa, isTrue);
    expect(loaded.publicKey, generated.publicKey);
    expect(verifySignature(cert, generated.publicKey), isTrue);
    expect(
      generateKey(bits: 1024, random: seededRandom(5)).publicKey,
      generated.publicKey,
    );
  });
}

import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/domain/pki/src/der.dart';

import 'support.dart';

const _certificates = [
  'root.pem',
  'ca.pem',
  'leaf_sha256.pem',
  'leaf_sha256.der',
  'leaf_with_text.pem',
  'leaf_sha1.pem',
  'leaf_sha384.pem',
  'leaf_sha512.pem',
  'leaf_pss.pem',
  'ec.pem',
  'name_bmp.pem',
  'name_printable.pem',
  'name_t61.pem',
  'generalized_time.pem',
  'xca_root.crt',
  'xca_company_ca.crt',
  'xca_tls_server.crt',
];

String _hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

/// A certificate whose key has the given numbers, to sign nothing with.
Certificate _withKey(BigInt modulus, BigInt exponent) => buildCertificate(
  subject: DistinguishedName.of(commonName: 'odd'),
  publicKey: PublicKey.rsa(modulus, exponent),
  issuer: DistinguishedName.of(commonName: 'odd'),
  signingKey: key('ca'),
  notBefore: yesterday,
  notAfter: nextYear,
  random: seededRandom(),
);

void main() {
  Certificate read(String name) => readCertificate(fixture(name));

  test('matches is what the signature check says, whatever the key', () {
    final certificates = [for (final name in _certificates) read(name)];

    var matching = 0;
    for (final cert in certificates) {
      for (final keyCert in certificates) {
        final steps = signatureSteps(cert, keyCert);
        expect(
          steps.matches,
          verifySignature(cert, keyCert.publicKey),
          reason: '${cert.subject} with the key of ${keyCert.subject}',
        );
        if (steps.matches) matching++;
      }
    }
    expect(matching, greaterThan(8));
  });

  group('for SHA-256 with RSA', () {
    final leaf = read('leaf_sha256.pem');
    final ca = read('ca.pem');

    test('the right key opens the signature to the digest of the content', () {
      final steps = signatureSteps(leaf, ca);

      expect(steps.stepsAvailable, isTrue);
      expect(steps.matches, isTrue);
      expect(steps.digestFromSignature, steps.digestOfContent);
      expect(steps.digestOfContent, hasLength(32));
      // PKCS#1 v1.5 as it stands: padding, then the digest at the end.
      expect(steps.rawOpened, hasLength(256));
      expect(_hex(steps.rawOpened), startsWith('0001ffffffff'));
      expect(_hex(steps.rawOpened), endsWith(_hex(steps.digestOfContent)));
    });

    test('a wrong key gives nothing readable, but something', () {
      final steps = signatureSteps(leaf, read('root.pem'));

      expect(steps.matches, isFalse);
      expect(steps.digestFromSignature, isNull);
      expect(steps.rawOpened, hasLength(256));
    });

    test('changed content has another digest', () {
      final bytes = Uint8List.fromList(leaf.encoded);
      final content = _hex(bytes);
      // The "s" of the host name in the content.
      final at = content.indexOf(_hex('shop'.codeUnits)) ~/ 2;
      bytes[at] ^= 1;

      final steps = signatureSteps(readCertificate(bytes), ca);

      expect(steps.digestOfContent, isNot(steps.digestFromSignature));
      expect(steps.digestFromSignature, isNotNull);
      expect(steps.matches, isFalse);
    });
  });

  group('a signature not well formed for the key holds no digest', () {
    final ca = read('ca.pem');
    final modulus = ca.publicKey.modulus!;

    BigInt number(List<int> bytes) =>
        bytes.fold(BigInt.zero, (sum, b) => sum << 8 | BigInt.from(b));

    /// [cert] with [signature] in place of its own.
    Certificate resigned(Certificate cert, List<int> signature) {
      final [content, algorithm, _] = DerValue.parse(cert.encoded).children;
      return readCertificate(
        derSequence([
          content.encoded,
          algorithm.encoded,
          derBitString(signature),
        ]),
      );
    }

    void expectNoDigest(Certificate cert) {
      final steps = signatureSteps(cert, ca);
      expect(steps.digestFromSignature, isNull);
      expect(steps.matches, isFalse);
    }

    test('with a leading zero byte', () {
      final leaf = read('leaf_sha256.pem');

      expectNoDigest(resigned(leaf, [0, ...leaf.signature]));
    });

    test('with the modulus added to it', () {
      // Only some signatures stay as long as the modulus then.
      for (var seed = 1; ; seed++) {
        final leaf = buildCertificate(
          subject: DistinguishedName.of(commonName: 'leaf'),
          publicKey: ca.publicKey,
          issuer: ca.subject,
          signingKey: key('ca'),
          notBefore: yesterday,
          notAfter: nextYear,
          random: seededRandom(seed),
        );
        final larger = number(leaf.signature) + modulus;
        if (larger.bitLength > modulus.bitLength) continue;
        final bytes = [
          for (var i = leaf.signature.length - 1; i >= 0; i--)
            ((larger >> (8 * i)) & BigInt.from(0xff)).toInt(),
        ];

        expectNoDigest(resigned(leaf, bytes));
        return;
      }
    });
  });

  test('other methods have no steps', () {
    for (final name in ['leaf_sha1.pem', 'leaf_sha384.pem', 'leaf_pss.pem']) {
      final steps = signatureSteps(read(name), read('ca.pem'));

      expect(steps.stepsAvailable, isFalse, reason: name);
      expect(steps.digestFromSignature, isNull, reason: name);
      expect(steps.rawOpened, isEmpty, reason: name);
    }
  });

  test('a key nothing is calculated with opens nothing', () {
    final odd = BigInt.one << 9000 | BigInt.one;
    for (final keyCert in [
      _withKey(odd, BigInt.from(65537)),
      _withKey(key('ca').publicKey.modulus!, odd),
      read('ec.pem'),
    ]) {
      final steps = signatureSteps(read('leaf_sha256.pem'), keyCert);

      expect(steps.rawOpened, isEmpty);
      expect(steps.digestFromSignature, isNull);
      expect(steps.matches, isFalse);
    }
  });

  for (final (name, constraints) in [
    ('says "CA: Nein"', const BasicConstraints(isCa: false)),
    ('has no such field', null),
  ]) {
    test('the changed content is that of a CA if the certificate $name', () {
      Certificate built(BasicConstraints? constraints) => buildCertificate(
        subject: DistinguishedName.of(commonName: 'www.kunde-mueller.de'),
        publicKey: key('customer').publicKey,
        issuer: DistinguishedName.of(commonName: 'Übungs-CA NordCert'),
        signingKey: key('ca'),
        notBefore: yesterday,
        notAfter: nextYear,
        random: seededRandom(),
        extensions: CertificateExtensions(
          dnsNames: const ['www.kunde-mueller.de'],
          basicConstraints: constraints,
          keyUsage: const {KeyUsage.digitalSignature},
        ),
      );
      final ca = built(const BasicConstraints(isCa: true));

      expect(
        digestWithCaRight(built(constraints)),
        signatureSteps(ca, ca).digestOfContent,
      );
    });
  }

  test('the changed content of a real XCA certificate', () {
    // Calculated apart from this program: the content with 30 03 01 01 FF as
    // basic constraints.
    expect(
      _hex(digestWithCaRight(read('xca_tls_server.crt'))),
      '0511c0146e8ca51fd27b86e4865f7f61917071d4eb9f758689d67967efd75281',
    );
  });

  test('a certificate with another name', () {
    final certificate = read('xca_tls_server.crt');
    // Calculated apart from this program; the name stands in it twice.
    expect(
      _hex(
        digestWithName(
          certificate,
          'firmato.trustnet.game',
          'firmata.trustnet.game',
        ),
      ),
      '7b8b3ef77bc3235dbfb5196de6a039c0faed03da2a09c38cffabd25b5042255d',
    );
    expect(
      () => digestWithName(certificate, 'firmato', 'firma'),
      throwsArgumentError,
    );
  });
}

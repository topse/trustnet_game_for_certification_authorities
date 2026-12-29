import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/pki/pki.dart';

import 'support.dart';

final _rejected = throwsA(isA<PkiException>());

/// A DER value with the given content.
List<int> _value(int tag, List<int> content) => [
  tag,
  if (content.length < 0x80)
    content.length
  else ...[
    0x82,
    content.length >> 8,
    content.length & 0xff,
  ],
  ...content,
];

void main() {
  final samples = <String, (Uint8List, SignedObject Function(List<int>))>{
    'certificate': (
      readCertificate(fixture('leaf_sha256.pem')).encoded,
      readCertificate,
    ),
    'request': (readCsr(fixture('ca_request.pem')).encoded, readCsr),
    'list': (readCrl(fixture('crl.pem')).encoded, readCrl),
  };

  /// Reading either works, and then the signature can be checked, or ends in a
  /// [PkiException]. Anything else fails the test by being thrown.
  void readOrReject(SignedObject Function(List<int>) read, List<int> input) {
    try {
      final object = read(input);
      verifySignature(object, key('ca').publicKey);
    } on PkiException {
      // Rejected, as damaged input may be.
    }
  }

  for (final MapEntry(key: name, value: (der, read)) in samples.entries) {
    group('a damaged $name', () {
      test('is rejected when truncated anywhere', () {
        for (var length = 0; length < der.length; length++) {
          expect(
            () => read(der.sublist(0, length)),
            _rejected,
            reason: '$length',
          );
        }
      });

      test('never fails otherwise when bytes are changed', () {
        final random = Random(42);
        for (var round = 0; round < 1500; round++) {
          final damaged = Uint8List.fromList(der);
          for (var flips = random.nextInt(3); flips >= 0; flips--) {
            damaged[random.nextInt(damaged.length)] ^= 1 << random.nextInt(8);
          }
          readOrReject(read, damaged);
        }
        for (var position = 0; position < der.length; position++) {
          for (final byte in [0x00, 0x30, 0x80, 0x84, 0xff]) {
            readOrReject(read, Uint8List.fromList(der)..[position] = byte);
          }
        }
      });

      test('is rejected with trailing bytes', () {
        expect(() => read([...der, 0]), _rejected);
        expect(() => read([...der, ...der]), _rejected);
      });
    });
  }

  test('garbage, empty and oversized input is rejected', () {
    for (final input in [
      <int>[],
      utf8.encode('hello'),
      [0x30],
      [0x30, 0x80, 0x00, 0x00], // indefinite length
      [0x30, 0x84, 0xff, 0xff, 0xff, 0xff],
      [0x30, 0x81, 0x01, 0x00], // length not minimal
      List.filled(64 * 1024 + 1, 0x20),
      utf8.encode('-----BEGIN CERTIFICATE-----\nMIIB'),
      utf8.encode('-----BEGIN CERTIFICATE-----\n!!\n-----END CERTIFICATE-----'),
      utf8.encode('-----BEGIN CERTIFICATE-----\n-----END CERTIFICATE-----'),
    ]) {
      expect(() => readCertificate(input), _rejected);
    }
  });

  test('deep nesting is rejected, not a stack overflow', () {
    var nested = <int>[0x05, 0x00];
    while (nested.length < 60000) {
      nested = _value(0x30, nested);
    }

    expect(() => readCertificate(nested), _rejected);
    expect(() => readCsr(nested), _rejected);
    expect(() => readCrl(nested), _rejected);
  });

  test('a huge number is rejected', () {
    final serial = _value(0x02, List.filled(20000, 0x7f));
    final content = _value(0x30, serial);
    final algorithm = _value(0x30, _value(0x06, [0x2a]));
    final signature = _value(0x03, [0, 1]);

    expect(
      () => readCertificate(
        _value(0x30, [...content, ...algorithm, ...signature]),
      ),
      _rejected,
    );
  });

  test('a boolean is 00 or FF and nothing else', () {
    final der = readCertificate(fixture('ca.pem')).encoded;
    // The `critical` and `CA:TRUE` flags.
    final flags = [
      for (var i = 0; i + 2 < der.length; i++)
        if (der[i] == 0x01 && der[i + 1] == 0x01 && der[i + 2] == 0xff) i + 2,
    ];
    expect(flags, isNotEmpty);

    for (final position in flags) {
      expect(
        () => readCertificate(Uint8List.fromList(der)..[position] = 0x01),
        _rejected,
      );
    }
  });

  test('a file must hold one object of the wanted kind', () {
    final certificate = fixture('ca.pem');

    expect(() => readCertificate(fixture('ca_request.pem')), _rejected);
    expect(() => readCsr(certificate), _rejected);
    expect(() => readCrl(certificate), _rejected);
    expect(() => readCertificate(fixture('ca_request.der')), _rejected);
    expect(
      () => readCertificate([...certificate, ...fixture('root.pem')]),
      _rejected,
    );
    expect(
      () => readCertificate([...certificate, ...fixture('key_ca.pem')]),
      _rejected,
    );
  });

  test('pasted text with indentation and Windows line ends is read', () {
    final text = File('test/pki/fixtures/ca.pem')
        .readAsStringSync()
        .replaceAll('\n', '\r\n  ');

    expect(readCertificate(utf8.encode('\n  $text\n')).serialNumber, isNotNull);
  });

  test('keys too large to calculate with never match', () {
    final certificate = readCertificate(fixture('ca.pem'));
    final modulus = key('root').publicKey.modulus!;
    final exponent = key('root').publicKey.exponent!;
    final huge = (BigInt.one << 16384) + BigInt.one;

    for (final candidate in [
      PublicKey.rsa(huge, exponent),
      PublicKey.rsa(modulus, (BigInt.one << 2000) + BigInt.one),
      PublicKey.rsa(modulus, BigInt.one),
      PublicKey.rsa(BigInt.zero, exponent),
      PublicKey.rsa(BigInt.from(3233), BigInt.from(17)),
    ]) {
      expect(candidate.canVerify, isFalse);
      expect(verifySignature(certificate, candidate), isFalse);
    }
    expect(key('root').publicKey.canVerify, isTrue);
  });

  test('a damaged stored key is rejected', () {
    final der = key('second').encoded;
    for (var length = 0; length < der.length; length += 7) {
      expect(() => readPrivateKey(der.sublist(0, length)), _rejected);
    }
    final random = Random(7);
    for (var round = 0; round < 500; round++) {
      final damaged = Uint8List.fromList(der);
      damaged[random.nextInt(damaged.length)] ^= 1 << random.nextInt(8);
      try {
        readPrivateKey(damaged);
      } on PkiException {
        // Rejected, as damaged input may be.
      }
    }
  });
}

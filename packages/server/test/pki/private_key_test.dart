import 'dart:convert';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/pki/pki.dart';

import 'support.dart';

void main() {
  test('private keys are recognised in every format', () {
    for (final name in [
      'key_openssl.pem',
      'private_pkcs1.pem',
      'private_pkcs1.der',
      'private_pkcs8.der',
      'private_encrypted.pem',
      'private_encrypted.der',
      'private_encrypted_pbe.der',
      'private_encrypted_rsa.pem',
      'private.p12',
      'private_ec.pem',
      'private_ec.der',
    ]) {
      expect(containsPrivateKey(fixture(name)), isTrue, reason: name);
    }
  });

  test('a key is found anywhere in a file', () {
    expect(
      containsPrivateKey([...fixture('ca.pem'), ...fixture('key_ca.pem')]),
      isTrue,
    );
    expect(
      containsPrivateKey([
        ...readCertificate(fixture('ca.pem')).encoded,
        ...fixture('private_pkcs8.der'),
      ]),
      isTrue,
    );
    // Cut off when pasting, or larger than anything that would be read.
    expect(
      containsPrivateKey(utf8.encode('-----BEGIN PRIVATE KEY-----\nMIIEvQ')),
      isTrue,
    );
    expect(
      containsPrivateKey([
        ...List.filled(100000, 0x20),
        ...fixture('key_ca.pem'),
      ]),
      isTrue,
    );
    // Microsoft's PVK format.
    expect(containsPrivateKey([0x1e, 0xf1, 0xb5, 0xb0, 0, 0, 0, 0]), isTrue);
    // A BER encoded PKCS#12 file starts with an indefinite length.
    expect(containsPrivateKey([0x30, 0x80, 0x02, 0x01, 0x03, 0x30]), isTrue);
  });

  test('certificates, requests, lists and junk hold none', () {
    for (final input in [
      for (final name in [
        'ca.pem',
        'leaf_sha256.der',
        'leaf_with_text.pem',
        'ec.pem',
        'name_bmp.pem',
        'ca_request.pem',
        'ca_request.der',
        'ec_request.pem',
        'crl.pem',
        'crl.der',
      ])
        fixture(name),
      <int>[],
      [0x30],
      [0x30, 0x80],
      utf8.encode('-----BEGIN PUBLIC KEY-----'),
      utf8.encode('my private key'),
    ]) {
      expect(containsPrivateKey(input), isFalse);
    }
  });
}

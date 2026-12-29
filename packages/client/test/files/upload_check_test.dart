import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trustnet_client/files/download.dart';
import 'package:trustnet_client/files/upload_check.dart';

UploadProblem? check(List<int> bytes) => checkUpload(bytes, expected: isDerCsr);

List<int> fixture(String name) => File('test/fixtures/$name').readAsBytesSync();

void main() {
  test('a CSR may be sent as PEM and as DER', () {
    expect(check(utf8.encode('-----BEGIN CERTIFICATE REQUEST-----\n')), isNull);
    expect(check(fixture('ca_request.der')), isNull);
  });

  test('binary private keys are held back', () {
    expect(check(fixture('private_ec.der')), UploadProblem.privateKey);
    expect(check(fixture('private.p12')), UploadProblem.privateKey);
    // The start of an encrypted PKCS#8 key: algorithm and ciphertext.
    expect(
      check([0x30, 0x0a, 0x30, 0x03, 0x06, 0x01, 0x2a, 0x04, 0x03, 1, 2, 3]),
      UploadProblem.privateKey,
    );
  });

  test('other binary files are not sent', () {
    final csr = fixture('ca_request.der');
    for (final bytes in [
      // Something else appended to a CSR.
      [...csr, ...fixture('private_ec.der')],
      // Cut off.
      csr.sublist(0, 100),
      [0x50, 0x4b, 0x03, 0x04, 0x00, 0x00],
      [0x30, 0x82, 0x02],
    ]) {
      expect(check(bytes), UploadProblem.notExpected);
    }
  });

  test('a certificate may be sent as DER, a private key is held back', () {
    UploadProblem? certificate(List<int> bytes) =>
        checkUpload(bytes, expected: isDerCertificate);
    // Content, algorithm and signature, as every certificate has them.
    const signed = [
      0x30, 0x0d, 0x30, 0x03, 0x02, 0x01, 0x01, 0x30, 0x02, 0x06, 0x00, //
      0x03, 0x02, 0x00, 0xff,
    ];

    expect(certificate(signed), isNull);
    expect(certificate(utf8.encode('-----BEGIN CERTIFICATE-----\n')), isNull);
    expect(certificate(fixture('private_ec.der')), UploadProblem.privateKey);
    expect(certificate(fixture('private.p12')), UploadProblem.privateKey);
    expect(certificate(fixture('ca_request.der')), isNull);
    expect(
      certificate([...signed, ...fixture('private_ec.der')]),
      UploadProblem.notExpected,
    );
  });

  test('every kind of private key is held back', () {
    for (final label in [
      'PRIVATE KEY',
      'RSA PRIVATE KEY',
      'ENCRYPTED PRIVATE KEY',
      'EC PRIVATE KEY',
    ]) {
      final text =
          '-----BEGIN CERTIFICATE REQUEST-----\nabc\n'
          '-----BEGIN $label-----\n';
      expect(check(utf8.encode(text)), UploadProblem.privateKey, reason: label);
    }
  });

  test('64 KB may be sent, one byte more may not', () {
    expect(check(List.filled(65536, 65)), isNull);
    expect(check(List.filled(65537, 65)), UploadProblem.tooLarge);
  });

  test('the CA file is named after the first label of the namespace', () {
    expect(caFileName('suedcert.trustnet.game'), 'suedcert-ca.crt');
  });
}

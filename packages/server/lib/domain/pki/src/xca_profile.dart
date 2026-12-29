import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'certificate.dart';
import 'der.dart';
import 'extensions.dart';
import 'keys.dart';
import 'names.dart';

/// What XCA 2.9.0 writes with its template TLS_server
/// (test/pki/fixtures/xca_tls_server.crt).
const _keyUsages = {
  KeyUsage.digitalSignature,
  KeyUsage.nonRepudiation,
  KeyUsage.keyEncipherment,
  KeyUsage.keyAgreement,
};
const _comment = 'xca certificate';

/// A TLS server certificate that cannot be told apart from one made in XCA with
/// that template: same extensions in the same order, same encodings, a serial
/// number of 8 bytes. [issuer] is null for a self-signed one.
///
/// With [caRight] or another [extendedKeyUsage] only the extensions that say so
/// differ, as if somebody had changed just that in the template.
Certificate buildXcaServerCertificate({
  required DistinguishedName subject,
  required PublicKey publicKey,
  required DistinguishedName? issuer,
  required PrivateKey signingKey,
  required List<String> dnsNames,
  required DateTime notBefore,
  required DateTime notAfter,
  required Random random,
  bool caRight = false,
  ExtendedKeyUsage extendedKeyUsage = ExtendedKeyUsage.serverAuth,
}) {
  // XCA copies the name from the request byte for byte, and the customers'
  // requests are written with the same function.
  final subjectDer = subject.toDer();
  return signCertificate(
    serialNumber: xcaSerialNumber(random),
    // XCA copies the issuer's name as the CA certificate has it.
    issuer: issuer?.toDer() ?? subjectDer,
    subject: subjectDer,
    publicKey: publicKey,
    signingKey: signingKey,
    notBefore: notBefore,
    notAfter: notAfter,
    extensions: derSequence([
      // CA:FALSE is the default and therefore left out.
      _extension(
        '2.5.29.19',
        derSequence([if (caRight) derBoolean(true)]),
        critical: true,
      ),
      _extension('2.5.29.14', derOctetString(publicKey.keyIdentifier)),
      _extension(
        '2.5.29.35',
        derSequence([
          derValue(Tag.primitive(0), signingKey.publicKey.keyIdentifier),
        ]),
      ),
      _extension(
        '2.5.29.15',
        writeKeyUsage({..._keyUsages, if (caRight) KeyUsage.keyCertSign}),
      ),
      _extension('2.5.29.37', writeExtendedKeyUsage({extendedKeyUsage})),
      _extension(
        '2.5.29.17',
        derSequence([for (final name in dnsNames) writeDnsName(name)]),
      ),
      // Netscape certificate type: SSL server.
      _extension('2.16.840.1.113730.1.1', derBitString([0x40], unusedBits: 6)),
      _extension(
        '2.16.840.1.113730.1.13',
        derValue(Tag.ia5String, ascii.encode(_comment)),
      ),
    ]),
  );
}

Uint8List _extension(String oid, Uint8List value, {bool critical = false}) =>
    derSequence([
      derOid(oid),
      if (critical) derBoolean(true),
      derOctetString(value),
    ]);

/// One as XCA draws them: 8 random bytes; positive and never shorter.
BigInt xcaSerialNumber(Random random) {
  var serial = BigInt.from(1 + random.nextInt(0x7f));
  for (var i = 1; i < 8; i++) {
    serial = serial << 8 | BigInt.from(random.nextInt(256));
  }
  return serial;
}

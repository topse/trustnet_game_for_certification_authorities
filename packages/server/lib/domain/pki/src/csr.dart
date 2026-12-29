import 'dart:typed_data';

import 'der.dart';
import 'extensions.dart';
import 'keys.dart';
import 'names.dart';
import 'pem.dart';
import 'signed.dart';

/// The attribute carrying requested extensions, and the older Microsoft one.
const _extensionRequestOids = {
  '1.2.840.113549.1.9.14',
  '1.3.6.1.4.1.311.2.1.14',
};

/// A certificate signing request (PKCS#10).
class Csr extends SignedObject {
  Csr._(
    super.parts, {
    required this.subject,
    required this.publicKey,
    required this.extensions,
  });

  factory Csr._parse(Uint8List der) {
    final parts = SignedParts.parse(der);
    final reader = parts.content.reader;
    reader.next(Tag.integer);
    final subject = DistinguishedName.fromDer(reader.next());
    final publicKey = PublicKey.fromDer(reader.next());
    final attributes = reader.optional(Tag.constructed(0));
    reader.end();
    var extensions = const CertificateExtensions();
    for (final attribute in attributes?.children ?? const <DerValue>[]) {
      final entry = attribute.expect(Tag.sequence).reader;
      if (_extensionRequestOids.contains(entry.next().oid)) {
        extensions = CertificateExtensions.fromDer(
          entry.next(Tag.set).reader.next(),
        );
      }
    }
    return Csr._(
      parts,
      subject: subject,
      publicKey: publicKey,
      extensions: extensions,
    );
  }

  final DistinguishedName subject;
  final PublicKey publicKey;

  /// The extensions the applicant asks for.
  final CertificateExtensions extensions;

  String toPem() => encodePem('CERTIFICATE REQUEST', encoded);
}

/// Reads a PEM or DER file holding exactly one request. The signature is not
/// checked; see [verifySignature].
Csr readCsr(List<int> input) => Csr._parse(
  singleObject(input, const {'CERTIFICATE REQUEST', 'NEW CERTIFICATE REQUEST'}),
);

/// Builds a request for [key] and signs it with that key.
Csr buildCsr({
  required DistinguishedName subject,
  required PrivateKey key,
  CertificateExtensions extensions = const CertificateExtensions(),
}) {
  final requested = extensions.toDer();
  final content = derSequence([
    derInteger(BigInt.zero),
    subject.toDer(),
    key.publicKey.info,
    derSequence(tag: Tag.constructed(0), [
      if (requested != null)
        derSequence([
          derOid(_extensionRequestOids.first),
          derSequence(tag: Tag.set, [requested]),
        ]),
    ]),
  ]);
  return Csr._parse(signDer(content, key));
}

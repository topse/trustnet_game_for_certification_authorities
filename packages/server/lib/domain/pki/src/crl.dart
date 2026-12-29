import 'dart:typed_data';

import 'der.dart';
import 'extensions.dart';
import 'keys.dart';
import 'names.dart';
import 'pem.dart';
import 'signed.dart';

/// A certificate revocation list.
class Crl extends SignedObject {
  Crl._(
    super.parts, {
    required this.issuer,
    required this.thisUpdate,
    required this.nextUpdate,
    required this.revoked,
  });

  factory Crl._parse(Uint8List der) {
    final parts = SignedParts.parse(der);
    final reader = parts.content.reader;
    reader.optional(Tag.integer);
    reader.next(Tag.sequence);
    final issuer = DistinguishedName.fromDer(reader.next());
    final thisUpdate = reader.next().time;
    final nextUpdate =
        (reader.optional(Tag.utcTime) ?? reader.optional(Tag.generalizedTime))
            ?.time;
    final revoked = <BigInt, DateTime>{};
    final entries = reader.optional(Tag.sequence);
    for (final entry in entries?.children ?? const <DerValue>[]) {
      final fields = entry.expect(Tag.sequence).reader;
      revoked[fields.next().integer] = fields.next().time;
    }
    reader.optional(Tag.constructed(0));
    reader.end();
    return Crl._(
      parts,
      issuer: issuer,
      thisUpdate: thisUpdate,
      nextUpdate: nextUpdate,
      revoked: Map.unmodifiable(revoked),
    );
  }

  final DistinguishedName issuer;
  final DateTime thisUpdate;
  final DateTime? nextUpdate;

  /// Revoked serial numbers with the time of their revocation.
  final Map<BigInt, DateTime> revoked;

  bool isRevoked(BigInt serialNumber) => revoked.containsKey(serialNumber);

  String toPem() => encodePem('X509 CRL', encoded);
}

/// Reads a PEM or DER file holding exactly one revocation list.
Crl readCrl(List<int> input) =>
    Crl._parse(singleObject(input, const {'X509 CRL'}));

Crl buildCrl({
  required DistinguishedName issuer,
  required PrivateKey signingKey,
  required Map<BigInt, DateTime> revoked,
  required DateTime thisUpdate,
  required DateTime nextUpdate,
}) {
  final keyId = CertificateExtensions(
    authorityKeyId: signingKey.publicKey.keyIdentifier,
  );
  final content = derSequence([
    derInteger(BigInt.one), // Version 2.
    signingAlgorithm(),
    issuer.toDer(),
    derTime(thisUpdate),
    derTime(nextUpdate),
    // An empty list is left out altogether.
    if (revoked.isNotEmpty)
      derSequence([
        for (final MapEntry(:key, :value) in revoked.entries)
          derSequence([derInteger(key), derTime(value)]),
      ]),
    derSequence(tag: Tag.constructed(0), [keyId.toDer()!]),
  ]);
  return Crl._parse(signDer(content, signingKey));
}

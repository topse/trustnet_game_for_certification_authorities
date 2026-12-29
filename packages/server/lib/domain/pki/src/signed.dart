import 'dart:typed_data';

import 'der.dart';
import 'keys.dart';

const _sha256RsaOid = '1.2.840.113549.1.1.11';

enum SignatureAlgorithm {
  sha256Rsa(_sha256RsaOid, Hash.sha256),
  sha384Rsa('1.2.840.113549.1.1.12', Hash.sha384),
  sha512Rsa('1.2.840.113549.1.1.13', Hash.sha512),
  sha1Rsa('1.2.840.113549.1.1.5', Hash.sha1),

  /// Read, but its signatures never count as matching.
  unsupported('', null);

  const SignatureAlgorithm(this._oid, this._hash);

  final String _oid;
  final Hash? _hash;

  static SignatureAlgorithm _of(String oid) =>
      values.firstWhere((a) => a._oid == oid, orElse: () => unsupported);
}

/// A certificate, request or revocation list: signed content and signature.
abstract class SignedObject {
  SignedObject(SignedParts parts)
    : encoded = parts.encoded,
      signedBytes = parts.content.encoded,
      signatureAlgorithm = parts.algorithm,
      signature = parts.signature;

  /// The whole object in DER.
  final Uint8List encoded;

  /// The signed part, exactly as it stands in [encoded].
  final Uint8List signedBytes;
  final SignatureAlgorithm signatureAlgorithm;
  final Uint8List signature;
}

/// The three parts every signed structure consists of.
class SignedParts {
  SignedParts._(this.encoded, this.content, this.algorithm, this.signature);

  factory SignedParts.parse(Uint8List der) {
    final reader = DerValue.parse(der).expect(Tag.sequence).reader;
    final content = reader.next(Tag.sequence);
    final algorithm = readAlgorithm(reader.next());
    final signature = reader.next().bitStringBytes;
    reader.end();
    return SignedParts._(der, content, algorithm, signature);
  }

  final Uint8List encoded;
  final DerValue content;
  final SignatureAlgorithm algorithm;
  final Uint8List signature;
}

SignatureAlgorithm readAlgorithm(DerValue identifier) =>
    SignatureAlgorithm._of(identifier.expect(Tag.sequence).reader.next().oid);

/// The algorithm identifier of everything this module signs.
Uint8List signingAlgorithm() => derSequence([derOid(_sha256RsaOid), derNull()]);

/// Signs [content] and wraps both into the outer structure.
Uint8List signDer(Uint8List content, PrivateKey key) => derSequence([
  content,
  signingAlgorithm(),
  derBitString(signSha256(key, content)),
]);

/// Whether the signature of [signed] was made with the key belonging to [key].
/// Names play no part.
bool verifySignature(SignedObject signed, PublicKey key) {
  final hash = signed.signatureAlgorithm._hash;
  return hash != null &&
      verifyRsa(key, hash, signed.signedBytes, signed.signature);
}

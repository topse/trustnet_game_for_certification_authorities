import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart' as pc;

import 'bytes.dart';
import 'der.dart';
import 'pem.dart';
import 'pki_exception.dart';

const _rsaEncryptionOid = '1.2.840.113549.1.1.1';
final _publicExponent = BigInt.from(65537);

/// Beyond these sizes a signature check is not calculated, so that a crafted
/// certificate cannot keep the server busy.
const _maxModulusBits = 8192;
const _maxExponentBits = 32;
const _minModulusBits = 512;

/// The public key of a certificate or request. Keys that are not RSA are kept
/// but cannot verify anything.
class PublicKey {
  PublicKey._(this.info, this.modulus, this.exponent);

  factory PublicKey.rsa(BigInt modulus, BigInt exponent) => PublicKey._(
    derSequence([
      derSequence([derOid(_rsaEncryptionOid), derNull()]),
      derBitString(derSequence([derInteger(modulus), derInteger(exponent)])),
    ]),
    modulus,
    exponent,
  );

  factory PublicKey.fromDer(DerValue value) {
    final reader = value.expect(Tag.sequence).reader;
    final algorithm = reader.next(Tag.sequence).reader.next().oid;
    final bits = reader.next(Tag.bitString);
    reader.end();
    // Copied so that the key does not keep the whole input alive.
    final info = Uint8List.fromList(value.encoded);
    if (algorithm != _rsaEncryptionOid) return PublicKey._(info, null, null);
    final numbers = DerValue.parse(bits.bitStringBytes).expect(Tag.sequence);
    final key = numbers.reader;
    final publicKey = PublicKey._(info, key.next().integer, key.next().integer);
    key.end();
    return publicKey;
  }

  /// The encoded SubjectPublicKeyInfo.
  final Uint8List info;
  final BigInt? modulus;
  final BigInt? exponent;

  bool get isRsa => modulus != null;

  int? get bitLength => modulus?.bitLength;

  /// Whether a signature check is calculated with this key at all. With any
  /// other key nothing matches.
  bool get canVerify {
    final modulus = this.modulus;
    final exponent = this.exponent;
    return modulus != null &&
        exponent != null &&
        modulus.bitLength >= _minModulusBits &&
        modulus.bitLength <= _maxModulusBits &&
        modulus.isOdd &&
        exponent > BigInt.one &&
        exponent.isOdd &&
        exponent.bitLength <= _maxExponentBits;
  }

  /// The bytes the key identifier is the hash of (RFC 5280, 4.2.1.2).
  Uint8List get keyIdentifier =>
      sha1(DerValue.parse(info).children[1].bitStringBytes);

  String toPem() => encodePem('PUBLIC KEY', info);

  @override
  bool operator ==(Object other) =>
      other is PublicKey &&
      (isRsa
          ? other.modulus == modulus && other.exponent == exponent
          : sameBytes(other.info, info));

  @override
  int get hashCode => isRsa ? Object.hash(modulus, exponent) : info.length;
}

/// Reads a PEM or DER file holding exactly one public key.
PublicKey readPublicKey(List<int> input) => PublicKey.fromDer(
  DerValue.parse(singleObject(input, const {'PUBLIC KEY'})),
);

/// Gives the signature over a content, which it can [calculate] or know from
/// before.
typedef Signing = Uint8List Function(
  Uint8List content,
  Uint8List Function() calculate,
);

/// An RSA private key.
class PrivateKey {
  PrivateKey._(this._d, this._p, this._q, BigInt exponent)
    : publicKey = PublicKey.rsa(_p * _q, exponent),
      _signing = null;

  PrivateKey._through(this._signing, PrivateKey key)
    : _d = key._d,
      _p = key._p,
      _q = key._q,
      publicKey = key.publicKey;

  /// The same key, but [signing] is asked for everything that is signed with
  /// it.
  PrivateKey signingThrough(Signing signing) =>
      PrivateKey._through(signing, this);

  final Signing? _signing;

  final BigInt _d;
  final BigInt _p;
  final BigInt _q;
  final PublicKey publicKey;

  /// PKCS#8 in DER, for storing the key.
  Uint8List get encoded {
    final one = BigInt.one;
    return derSequence([
      derInteger(BigInt.zero),
      derSequence([derOid(_rsaEncryptionOid), derNull()]),
      derOctetString(
        derSequence([
          derInteger(BigInt.zero),
          derInteger(publicKey.modulus!),
          derInteger(publicKey.exponent!),
          derInteger(_d),
          derInteger(_p),
          derInteger(_q),
          derInteger(_d % (_p - one)),
          derInteger(_d % (_q - one)),
          derInteger(_q.modInverse(_p)),
        ]),
      ),
    ]);
  }
}

/// Reads a key written by [PrivateKey.encoded] or an unencrypted PKCS#8 file.
PrivateKey readPrivateKey(List<int> input) {
  final der = singleObject(input, const {'PRIVATE KEY'});
  final outer = DerValue.parse(der).expect(Tag.sequence).reader;
  outer.next(Tag.integer);
  if (outer.next(Tag.sequence).reader.next().oid != _rsaEncryptionOid) {
    throw const PkiException('not an RSA key');
  }
  final key = DerValue.parse(outer.next(Tag.octetString).content)
      .expect(Tag.sequence)
      .reader;
  key.next(Tag.integer);
  final modulus = key.next().integer;
  final exponent = key.next().integer;
  final d = key.next().integer;
  final p = key.next().integer;
  final q = key.next().integer;
  final two = BigInt.two;
  if (p < two ||
      q < two ||
      p * q != modulus ||
      p.gcd(q) != BigInt.one ||
      d < two ||
      exponent < two) {
    throw const PkiException('inconsistent RSA key');
  }
  return PrivateKey._(d, p, q, exponent);
}

/// A new RSA key pair; all randomness comes from [random].
PrivateKey generateKey({required int bits, required Random random}) {
  final seed = Uint8List.fromList([
    for (var i = 0; i < 32; i++) random.nextInt(256),
  ]);
  final generator = pc.RSAKeyGenerator()
    ..init(
      pc.ParametersWithRandom(
        pc.RSAKeyGeneratorParameters(_publicExponent, bits, 32),
        pc.FortunaRandom()..seed(pc.KeyParameter(seed)),
      ),
    );
  final key = generator.generateKeyPair().privateKey;
  return PrivateKey._(key.privateExponent!, key.p!, key.q!, _publicExponent);
}

enum Hash {
  // Digest name and the DER of its object identifier, as pointycastle wants it.
  sha1('SHA-1', '06052b0e03021a'),
  sha256('SHA-256', '0609608648016503040201'),
  sha384('SHA-384', '0609608648016503040202'),
  sha512('SHA-512', '0609608648016503040203');

  const Hash(this.digestName, this.identifier);

  final String digestName;
  final String identifier;

  pc.RSASigner get signer => pc.RSASigner(pc.Digest(digestName), identifier);
}

Uint8List sha1(Uint8List bytes) => pc.SHA1Digest().process(bytes);

Uint8List sha256(Uint8List bytes) => pc.SHA256Digest().process(bytes);

Uint8List signSha256(PrivateKey key, Uint8List content) =>
    switch (key._signing) {
      null => _calculateSignature(key, content),
      final signing => signing(
        content,
        () => _calculateSignature(key, content),
      ),
    };

Uint8List _calculateSignature(PrivateKey key, Uint8List content) {
  final signer = Hash.sha256.signer
    ..init(
      true,
      pc.PrivateKeyParameter<pc.RSAPrivateKey>(
        pc.RSAPrivateKey(key.publicKey.modulus!, key._d, key._p, key._q),
      ),
    );
  return signer.generateSignature(content).bytes;
}

/// Whether [signature] over [content] was made with the key belonging to [key].
bool verifyRsa(
  PublicKey key,
  Hash hash,
  Uint8List content,
  Uint8List signature,
) {
  // pointycastle expects a signature of exactly this shape and fails otherwise.
  if (!isSignatureFor(key, signature)) return false;
  final modulus = key.modulus!;
  final exponent = key.exponent!;
  final signer = hash.signer
    ..init(
      false,
      pc.PublicKeyParameter<pc.RSAPublicKey>(
        pc.RSAPublicKey(modulus, exponent),
      ),
    );
  return signer.verifySignature(content, pc.RSASignature(signature));
}

/// Whether [signature] is well formed for [key], whatever it says: as long as
/// the modulus and, read as a number, below it.
bool isSignatureFor(PublicKey key, Uint8List signature) =>
    key.canVerify &&
    signature.length == _length(key) &&
    _number(signature) < key.modulus!;

int _length(PublicKey key) => (key.modulus!.bitLength + 7) ~/ 8;

/// What the key makes of [signature], as long as the modulus; empty if nothing
/// is calculated with this key or the signature is longer than any could be.
Uint8List openRsa(PublicKey key, Uint8List signature) {
  if (!key.canVerify || signature.length > _maxModulusBits ~/ 8) {
    return Uint8List(0);
  }
  var value = _number(signature).modPow(key.exponent!, key.modulus!);
  final opened = Uint8List(_length(key));
  for (var i = opened.length - 1; i >= 0; i--) {
    opened[i] = (value & _byte).toInt();
    value >>= 8;
  }
  return opened;
}

final _byte = BigInt.from(0xff);

BigInt _number(Uint8List bytes) =>
    bytes.fold(BigInt.zero, (sum, byte) => sum << 8 | BigInt.from(byte));

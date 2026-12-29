import 'dart:math';
import 'dart:typed_data';

import 'bytes.dart';
import 'der.dart';
import 'extensions.dart';
import 'keys.dart';
import 'names.dart';
import 'pem.dart';
import 'signed.dart';

/// An X.509 certificate.
class Certificate extends SignedObject {
  Certificate._(
    super.parts, {
    required this.serialNumber,
    required this.serialNumberBytes,
    required this.issuer,
    required this.subject,
    required this.notBefore,
    required this.notAfter,
    required this.publicKey,
    required this.extensions,
  });

  factory Certificate._parse(Uint8List der) {
    final parts = SignedParts.parse(der);
    final reader = parts.content.reader;
    reader.optional(Tag.constructed(0));
    final serial = reader.next();
    final serialNumber = serial.integer;
    reader.next(Tag.sequence);
    final issuer = DistinguishedName.fromDer(reader.next());
    final validity = reader.next(Tag.sequence).reader;
    final notBefore = validity.next().time;
    final notAfter = validity.next().time;
    validity.end();
    final subject = DistinguishedName.fromDer(reader.next());
    final publicKey = PublicKey.fromDer(reader.next());
    // The unique identifiers of issuer and subject are of no use here.
    reader.optional(Tag.primitive(1));
    reader.optional(Tag.primitive(2));
    final extensions = reader.optional(Tag.constructed(3));
    reader.end();
    return Certificate._(
      parts,
      serialNumber: serialNumber,
      serialNumberBytes: serial.content,
      issuer: issuer,
      subject: subject,
      notBefore: notBefore,
      notAfter: notAfter,
      publicKey: publicKey,
      extensions: extensions == null
          ? const CertificateExtensions()
          : CertificateExtensions.fromDer(extensions.reader.next()),
    );
  }

  final BigInt serialNumber;

  /// The serial number as it stands in the certificate, in two's complement.
  final Uint8List serialNumberBytes;
  final DistinguishedName issuer;
  final DistinguishedName subject;
  final DateTime notBefore;
  final DateTime notAfter;
  final PublicKey publicKey;
  final CertificateExtensions extensions;

  Uint8List get tbsCertificateBytes => signedBytes;

  /// SHA-256 over the whole certificate.
  Uint8List get fingerprint => sha256(encoded);

  String toPem() => encodePem('CERTIFICATE', encoded);

  @override
  bool operator ==(Object other) =>
      other is Certificate && sameBytes(other.encoded, encoded);

  @override
  int get hashCode => Object.hashAll(signature);
}

/// Reads a PEM or DER file holding exactly one certificate.
Certificate readCertificate(List<int> input) => Certificate._parse(
  singleObject(input, const {'CERTIFICATE', 'X509 CERTIFICATE'}),
);

/// Builds and signs a certificate with exactly the given [extensions] plus the
/// two key identifiers. [issuer] is written as given, whoever owns
/// [signingKey]. [authorityKeyId] replaces the identifier of that key.
Certificate buildCertificate({
  required DistinguishedName subject,
  required PublicKey publicKey,
  required DistinguishedName issuer,
  required PrivateKey signingKey,
  required DateTime notBefore,
  required DateTime notAfter,
  required Random random,
  CertificateExtensions extensions = const CertificateExtensions(),
  Uint8List? authorityKeyId,
}) {
  final allExtensions = CertificateExtensions(
    dnsNames: extensions.dnsNames,
    basicConstraints: extensions.basicConstraints,
    keyUsage: extensions.keyUsage,
    extendedKeyUsage: extensions.extendedKeyUsage,
    nameConstraints: extensions.nameConstraints,
    subjectKeyId: publicKey.keyIdentifier,
    authorityKeyId: authorityKeyId ?? signingKey.publicKey.keyIdentifier,
  );
  return signCertificate(
    serialNumber: _serialNumber(random),
    issuer: issuer.toDer(),
    subject: subject.toDer(),
    publicKey: publicKey,
    signingKey: signingKey,
    notBefore: notBefore,
    notAfter: notAfter,
    extensions: allExtensions.toDer()!,
  );
}

/// Puts the encoded parts together and signs them.
Certificate signCertificate({
  required BigInt serialNumber,
  required Uint8List issuer,
  required Uint8List subject,
  required PublicKey publicKey,
  required PrivateKey signingKey,
  required DateTime notBefore,
  required DateTime notAfter,
  required Uint8List extensions,
}) => Certificate._parse(
  signDer(
    derSequence([
      // Version 3.
      derSequence(tag: Tag.constructed(0), [derInteger(BigInt.two)]),
      derInteger(serialNumber),
      signingAlgorithm(),
      issuer,
      derSequence([derTime(notBefore), derTime(notAfter)]),
      subject,
      publicKey.info,
      derSequence(tag: Tag.constructed(3), [extensions]),
    ]),
    signingKey,
  ),
);

/// 16 random bytes; the top bits make the number positive and of fixed length.
BigInt _serialNumber(Random random) {
  var serial = BigInt.from(0x40 | random.nextInt(0x40));
  for (var i = 1; i < 16; i++) {
    serial = serial << 8 | BigInt.from(random.nextInt(256));
  }
  return serial;
}

const _caKeyUsage = {KeyUsage.keyCertSign, KeyUsage.crlSign};

/// A self-signed trust anchor.
Certificate buildRootCertificate({
  required DistinguishedName name,
  required PrivateKey key,
  required DateTime notBefore,
  required DateTime notAfter,
  required Random random,
}) => buildCertificate(
  subject: name,
  publicKey: key.publicKey,
  issuer: name,
  signingKey: key,
  notBefore: notBefore,
  notAfter: notAfter,
  random: random,
  extensions: const CertificateExtensions(
    basicConstraints: BasicConstraints(isCa: true),
    keyUsage: _caKeyUsage,
  ),
);

/// A sub-CA that may not have further CAs below it and may only certify names
/// within [namespace].
Certificate buildCaCertificate({
  required DistinguishedName subject,
  required PublicKey publicKey,
  required DistinguishedName issuer,
  required PrivateKey signingKey,
  required String namespace,
  required DateTime notBefore,
  required DateTime notAfter,
  required Random random,
  Uint8List? authorityKeyId,
}) => buildCertificate(
  authorityKeyId: authorityKeyId,
  subject: subject,
  publicKey: publicKey,
  issuer: issuer,
  signingKey: signingKey,
  notBefore: notBefore,
  notAfter: notAfter,
  random: random,
  extensions: CertificateExtensions(
    basicConstraints: const BasicConstraints(isCa: true, pathLength: 0),
    keyUsage: _caKeyUsage,
    nameConstraints: NameConstraints(permittedDnsNames: [namespace]),
  ),
);

import 'package:dart_mappable/dart_mappable.dart';

part 'certificate.mapper.dart';

/// The fields of a certificate as the certificate view shows them
/// (Bildschirme §2.11). They state facts and judge nothing; null stands for an
/// extension the certificate does not have.
@MappableClass()
class CertificateDetails with CertificateDetailsMappable {
  const CertificateDetails({
    required this.subject,
    required this.issuer,
    required this.serialNumber,
    required this.validFrom,
    required this.validUntil,
    required this.subjectAltNames,
    required this.basicConstraints,
    required this.keyUsage,
    required this.extendedKeyUsage,
    required this.nameConstraints,
    required this.subjectKeyId,
    required this.authorityKeyId,
    required this.fingerprint,
    required this.pem,
  });

  /// As `CN=NordCert CA, O=NordCert`.
  final String subject;
  final String issuer;

  /// Hexadecimal, bytes separated by colons, as in XCA; so are the key ids and
  /// the fingerprint.
  final String serialNumber;

  /// UTC.
  final DateTime validFrom;
  final DateTime validUntil;
  final List<String>? subjectAltNames;
  final BasicConstraints? basicConstraints;

  /// The names of RFC 5280, e.g. `keyCertSign`.
  final List<String>? keyUsage;

  /// The names of RFC 5280, e.g. `serverAuth`; unknown ones as their OID.
  final List<String>? extendedKeyUsage;

  /// The permitted name spaces.
  final List<String>? nameConstraints;
  final String? subjectKeyId;
  final String? authorityKeyId;

  /// SHA-256 over the whole certificate.
  final String fingerprint;
  final String pem;
}

@MappableClass()
class BasicConstraints with BasicConstraintsMappable {
  const BasicConstraints({required this.isCa, required this.pathLength});

  final bool isCa;
  final int? pathLength;
}

import 'package:trustnet_shared/trustnet_shared.dart' as shared;

import '../domain/game/hex.dart';
import '../domain/pki/pki.dart';

/// The fields of a certificate in the form the client shows them.
shared.CertificateDetails certificateDetails(Certificate certificate) {
  final extensions = certificate.extensions;
  final constraints = extensions.basicConstraints;
  String? id(List<int>? bytes) => bytes == null ? null : hexWithColons(bytes);
  return shared.CertificateDetails(
    subject: '${certificate.subject}',
    issuer: '${certificate.issuer}',
    serialNumber: hexWithColons(_serialBytes(certificate)),
    validFrom: certificate.notBefore,
    validUntil: certificate.notAfter,
    subjectAltNames: extensions.dnsNames.isEmpty ? null : extensions.dnsNames,
    basicConstraints: constraints == null
        ? null
        : shared.BasicConstraints(
            isCa: constraints.isCa,
            pathLength: constraints.pathLength,
          ),
    keyUsage: extensions.keyUsage?.map(_keyUsageName).toList(),
    extendedKeyUsage: extensions.extendedKeyUsage == null
        ? null
        : [
            for (final usage in extensions.extendedKeyUsage!)
              _extendedKeyUsageName(usage),
            ...extensions.otherExtendedKeyUsages,
          ],
    nameConstraints: extensions.nameConstraints?.permittedDnsNames,
    subjectKeyId: id(extensions.subjectKeyId),
    authorityKeyId: id(extensions.authorityKeyId),
    fingerprint: hexWithColons(certificate.fingerprint),
    pem: certificate.toPem(),
  );
}

/// Without the zero DER puts before a positive number whose first bit is set.
/// A negative number, which some programs write, is shown as it stands.
List<int> _serialBytes(Certificate certificate) {
  final bytes = certificate.serialNumberBytes;
  return bytes.length > 1 && bytes.first == 0 ? bytes.sublist(1) : bytes;
}

/// The spelling of RFC 5280.
String _keyUsageName(KeyUsage usage) =>
    usage == KeyUsage.crlSign ? 'cRLSign' : usage.name;

String _extendedKeyUsageName(ExtendedKeyUsage usage) =>
    usage == ExtendedKeyUsage.ocspSigning ? 'OCSPSigning' : usage.name;

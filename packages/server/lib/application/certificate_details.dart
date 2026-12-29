import 'package:trustnet_shared/trustnet_shared.dart' as shared;

import '../domain/game/hex.dart';
import '../domain/pki/pki.dart';

/// The fields of a certificate in the form the client shows them.
shared.CertificateDetails certificateDetails(Certificate certificate) {
  final extensions = certificate.extensions;
  String? id(List<int>? bytes) => bytes == null ? null : hexWithColons(bytes);
  return shared.CertificateDetails(
    subject: '${certificate.subject}',
    issuer: '${certificate.issuer}',
    serialNumber: hexWithColons(_serialBytes(certificate)),
    validFrom: certificate.notBefore,
    validUntil: certificate.notAfter,
    subjectAltNames: _altNames(extensions),
    basicConstraints: _basicConstraints(extensions),
    keyUsage: _keyUsages(extensions),
    extendedKeyUsage: _extendedKeyUsages(extensions),
    nameConstraints: extensions.nameConstraints?.permittedDnsNames,
    subjectKeyId: id(extensions.subjectKeyId),
    authorityKeyId: id(extensions.authorityKeyId),
    fingerprint: hexWithColons(certificate.fingerprint),
    pem: certificate.toPem(),
  );
}

/// What a [csr] asks for, in the same form.
shared.CsrContent csrContent(Csr csr) => shared.CsrContent(
  subject: '${csr.subject}',
  subjectAltNames: _altNames(csr.extensions),
  basicConstraints: _basicConstraints(csr.extensions),
  keyUsage: _keyUsages(csr.extensions),
  extendedKeyUsage: _extendedKeyUsages(csr.extensions),
);

List<String>? _altNames(CertificateExtensions extensions) =>
    extensions.dnsNames.isEmpty ? null : extensions.dnsNames;

shared.BasicConstraints? _basicConstraints(CertificateExtensions extensions) =>
    switch (extensions.basicConstraints) {
      null => null,
      final constraints => shared.BasicConstraints(
        isCa: constraints.isCa,
        pathLength: constraints.pathLength,
      ),
    };

List<String>? _keyUsages(CertificateExtensions extensions) =>
    extensions.keyUsage?.map(_keyUsageName).toList();

List<String>? _extendedKeyUsages(CertificateExtensions extensions) =>
    switch (extensions.extendedKeyUsage) {
      null => null,
      final usages => [
        for (final usage in usages) _extendedKeyUsageName(usage),
        ...extensions.otherExtendedKeyUsages,
      ],
    };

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

import 'package:trustnet_shared/trustnet_shared.dart';

/// The value runs up to the next attribute, which is named by a word such as
/// `O` or `emailAddress`, or by its OID; it may hold commas itself.
final _commonName = RegExp(
  r'(?:^|, )CN=(.*?)(?=, (?:[A-Za-z]+|\d+(?:\.\d+)+)=|$)',
);

const _transliterations = {
  'ä': 'ae',
  'ö': 'oe',
  'ü': 'ue',
  'Ä': 'Ae',
  'Ö': 'Oe',
  'Ü': 'Ue',
  'ß': 'ss',
};

/// The common name in a name such as `CN=NordCert CA, O=NordCert`; the whole
/// name if it has none.
String commonName(String name) =>
    _commonName.firstMatch(name)?.group(1) ?? name;

/// A file name for a certificate, from its holder.
String certificateFileName(CertificateDetails certificate) {
  final holder = commonName(certificate.subject)
      .replaceAllMapped(
        RegExp('[äöüÄÖÜß]'),
        (match) => _transliterations[match[0]]!,
      )
      .replaceAll(RegExp('[^A-Za-z0-9.-]+'), '-');
  return '$holder.crt';
}

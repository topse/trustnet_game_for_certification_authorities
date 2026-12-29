import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/domain/pki/src/der.dart';

/// Everything of a certificate that does not depend on names, keys, the value
/// of the serial number or the times. The subject is left out: XCA copies it
/// from the request, so compare it with a request ([subjectStringsOf]).
Map<String, Object> profileOf(Certificate certificate) {
  final [content, algorithm, signature] = DerValue.parse(certificate.encoded)
      .children;
  final [
    version,
    serial,
    contentAlgorithm,
    issuer,
    validity,
    _,
    publicKey,
    extensions,
  ] = content.children;
  return {
    'version': version.encoded,
    'serialLength': serial.content.length,
    'algorithms': [algorithm.encoded, contentAlgorithm.encoded],
    'signatureLength': signature.content.length,
    'publicKey': [publicKey.children.first.encoded, publicKey.encoded.length],
    'issuerStrings': _nameStrings(issuer).first,
    'times': [for (final time in validity.children) time.tag],
    'wholeMinutes': [certificate.notBefore.second, certificate.notAfter.second],
    'validity': certificate.notAfter.difference(certificate.notBefore),
    'extensions': [
      for (final extension in extensions.children.single.children)
        _extension(extension),
    ],
  };
}

/// Type and string type of every attribute of the subject.
List<String> subjectStringsOf(Certificate certificate) => _nameStrings(
  DerValue.parse(certificate.encoded).children.first.children[5],
);

/// Type and string type of every attribute of a name.
List<String> _nameStrings(DerValue name) => [
  for (final set in name.children)
    for (final attribute in set.children)
      '${attribute.children.first.oid} ${attribute.children.last.tag}',
];

Object _extension(DerValue extension) {
  final parts = extension.children;
  final oid = parts.first.oid;
  final value = DerValue.parse(parts.last.content);
  return [
    oid,
    if (parts.length == 3) parts[1].boolean,
    // The key identifiers and names differ; their form must not.
    switch (oid) {
      '2.5.29.14' => [value.tag, value.content.length],
      '2.5.29.35' ||
      '2.5.29.17' => [for (final entry in value.children) entry.tag],
      _ => value.encoded,
    },
  ];
}

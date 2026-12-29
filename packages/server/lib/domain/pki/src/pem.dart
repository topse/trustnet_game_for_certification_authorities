import 'dart:convert';
import 'dart:typed_data';

import 'der.dart';
import 'pki_exception.dart';

/// Certificates, requests and lists are a few kilobytes.
const maxInputLength = 64 * 1024;

final _beginLine = RegExp(r'-----BEGIN ([A-Z0-9 ]{1,40})-----');

/// The DER bytes of the single object in [input], which is either DER or PEM
/// with one of the [labels].
Uint8List singleObject(List<int> input, Set<String> labels) {
  if (input.length > maxInputLength) {
    throw const PkiException('input too large');
  }
  final bytes = Uint8List.fromList(input);
  if (bytes.isEmpty) throw const PkiException('input is empty');
  if (bytes.first == Tag.sequence && _isOneValue(bytes)) return bytes;

  final text = latin1.decode(bytes);
  final blocks = _beginLine.allMatches(text).toList();
  if (blocks.isEmpty) throw const PkiException('neither PEM nor DER');
  if (blocks.length > 1) {
    throw const PkiException('more than one object in the input');
  }
  final label = blocks.single.group(1)!;
  if (!labels.contains(label)) {
    throw PkiException('unexpected object: $label');
  }
  final end = text.indexOf('-----END $label-----', blocks.single.end);
  if (end < 0) throw const PkiException('PEM block is not closed');
  final body = text.substring(blocks.single.end, end);
  try {
    return base64.decode(body.replaceAll(RegExp(r'\s'), ''));
  } on FormatException {
    throw const PkiException('PEM block is not Base64');
  }
}

bool _isOneValue(Uint8List bytes) {
  try {
    return DerValue.parsePrefix(bytes, 0).encoded.length == bytes.length;
  } on PkiException {
    return false;
  }
}

String encodePem(String label, List<int> der) {
  final body = base64.encode(der);
  return [
    '-----BEGIN $label-----',
    for (var i = 0; i < body.length; i += 64)
      body.substring(i, i + 64 < body.length ? i + 64 : body.length),
    '-----END $label-----',
    '',
  ].join('\n');
}

import 'dart:convert';
import 'dart:typed_data';

import 'bytes.dart';
import 'der.dart';
import 'pki_exception.dart';

/// Covers PKCS#8 (plain and encrypted) and the RSA, EC and other older labels.
final _privateKeyLine = RegExp(r'-----BEGIN [A-Z0-9 ]{0,40}PRIVATE KEY');

/// Password based encryption schemes of PKCS#5 and PKCS#12.
const _encryptionOids = ['1.2.840.113549.1.5.', '1.2.840.113549.1.12.1.'];

/// The first bytes of Microsoft's PVK files.
const _pvkMagic = [0x1e, 0xf1, 0xb5, 0xb0];

/// Whether [input] holds a private key, in PEM anywhere in the text or in DER.
/// Works on input of any size and never rejects it.
bool containsPrivateKey(List<int> input) {
  final bytes = Uint8List.fromList(input);
  if (_privateKeyLine.hasMatch(latin1.decode(bytes))) return true;
  if (bytes.length >= _pvkMagic.length &&
      sameBytes(bytes.sublist(0, _pvkMagic.length), _pvkMagic)) {
    return true;
  }
  try {
    // Several DER objects may have been joined into one file.
    for (var start = 0; start < bytes.length;) {
      if (_isPkcs12(bytes, start)) return true;
      final value = DerValue.parsePrefix(bytes, start);
      if (_isPrivateKey(value)) return true;
      start += value.encoded.length;
    }
  } on PkiException {
    // Not DER, so there is no DER key in it.
  }
  return false;
}

/// SEQUENCE { version 3, ContentInfo ... }, checked on the bytes because older
/// programs write PKCS#12 in BER with indefinite length.
bool _isPkcs12(Uint8List bytes, int start) {
  if (bytes.length - start < 2 || bytes[start] != Tag.sequence) return false;
  final length = bytes[start + 1];
  final content = start + 2 + (length > 0x80 ? length & 0x7f : 0);
  const versionAndSequence = [Tag.integer, 1, 3, Tag.sequence];
  if (content + versionAndSequence.length > bytes.length) return false;
  for (var i = 0; i < versionAndSequence.length; i++) {
    if (bytes[content + i] != versionAndSequence[i]) return false;
  }
  return true;
}

bool _isPrivateKey(DerValue value) {
  if (value.tag != Tag.sequence) return false;
  final parts = value.children;
  final tags = [for (final part in parts) part.tag];
  return switch (tags) {
    // PKCS#1 RSAPrivateKey: version and at least eight numbers.
    _ when tags.length >= 9 && tags.every((t) => t == Tag.integer) => true,
    // PKCS#8: version, algorithm, key.
    [Tag.integer, Tag.sequence, Tag.octetString, ...] => true,
    // SEC1 ECPrivateKey: version 1, key, optional tagged fields.
    [Tag.integer, Tag.octetString, ...] => parts.first.integer == BigInt.one,
    // Encrypted PKCS#8: scheme and ciphertext.
    [Tag.sequence, Tag.octetString] => _isEncryptionScheme(parts.first),
    _ => false,
  };
}

bool _isEncryptionScheme(DerValue algorithm) {
  final oid = algorithm.reader.next().oid;
  return _encryptionOids.any(oid.startsWith);
}

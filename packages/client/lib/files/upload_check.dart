import 'dart:convert';

/// The largest file a company may submit.
const maxUploadBytes = 64 * 1024;

final _privateKey = RegExp('-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----');

const _objectIdentifier = 0x06;
const _integer = 0x02;
const _bitString = 0x03;
const _octetString = 0x04;
const _sequence = 0x30;

/// Why a file must not be sent.
enum UploadProblem { tooLarge, privateKey, notExpected }

/// The shape a binary (DER) file has to have to be sent.
typedef DerShape = bool Function(List<int> bytes);

/// Checked before anything is sent, so that a private key never leaves the
/// computer. Text is sent unless it holds a private key in PEM form; of binary
/// files only those of the [expected] shape.
UploadProblem? checkUpload(List<int> bytes, {required DerShape expected}) {
  if (bytes.length > maxUploadBytes) return UploadProblem.tooLarge;
  // latin1 reads any bytes; PEM labels are ASCII.
  if (_privateKey.hasMatch(latin1.decode(bytes))) {
    return UploadProblem.privateKey;
  }
  if (!_isBinary(bytes) || expected(bytes)) return null;
  return _looksLikePrivateKey(bytes)
      ? UploadProblem.privateKey
      : UploadProblem.notExpected;
}

/// A certification request: SEQUENCE { SEQUENCE { INTEGER version, ... }, ... }
/// and nothing after it.
bool isDerCsr(List<int> bytes) {
  final request = _Element.at(bytes, 0);
  if (request == null || request.tag != _sequence) return false;
  if (request.end != bytes.length) return false;
  final info = _Element.at(bytes, request.content);
  if (info == null || info.tag != _sequence) return false;
  return _Element.at(bytes, info.content)?.tag == _integer;
}

/// A public key as XCA exports it: SEQUENCE { SEQUENCE algorithm, BIT STRING }
/// and nothing after it. An encrypted private key ends with an OCTET STRING.
bool isDerPublicKey(List<int> bytes) {
  final key = _Element.at(bytes, 0);
  if (key == null || key.tag != _sequence) return false;
  if (key.end != bytes.length) return false;
  final algorithm = _Element.at(bytes, key.content);
  if (algorithm == null || algorithm.tag != _sequence) return false;
  final value = _Element.at(bytes, algorithm.end);
  return value?.tag == _bitString && value?.end == bytes.length;
}

/// Anything signed, as a certificate is: SEQUENCE { SEQUENCE, SEQUENCE
/// algorithm, BIT STRING signature } and nothing after it. No form of private
/// key looks like that.
bool isDerCertificate(List<int> bytes) {
  final signed = _Element.at(bytes, 0);
  if (signed == null || signed.tag != _sequence) return false;
  if (signed.end != bytes.length) return false;
  final content = _Element.at(bytes, signed.content);
  if (content == null || content.tag != _sequence) return false;
  final algorithm = _Element.at(bytes, content.end);
  if (algorithm == null || algorithm.tag != _sequence) return false;
  final signature = _Element.at(bytes, algorithm.end);
  return signature?.tag == _bitString && signature?.end == bytes.length;
}

/// Unencrypted keys and PKCS#12 start with a version number; an encrypted
/// PKCS#8 key with its algorithm, followed by the ciphertext.
bool _looksLikePrivateKey(List<int> bytes) {
  final outer = _Element.at(bytes, 0);
  if (outer == null || outer.tag != _sequence) return false;
  final first = _Element.at(bytes, outer.content);
  if (first == null) return false;
  if (first.tag == _integer) return true;
  return first.tag == _sequence &&
      _Element.at(bytes, first.content)?.tag == _objectIdentifier &&
      _Element.at(bytes, first.end)?.tag == _octetString;
}

/// PEM and other text have no control characters but white space; DER always
/// has some, as tags or lengths.
bool _isBinary(List<int> bytes) => bytes.any(
  (byte) => byte < 0x20 && byte != 0x09 && byte != 0x0a && byte != 0x0d,
);

/// The head of a DER element.
class _Element {
  const _Element(this.tag, this.content, this.end);

  final int tag;

  /// Where the content starts, and where the next element does.
  final int content;
  final int end;

  /// Null if there is no complete head at [start].
  static _Element? at(List<int> bytes, int start) {
    if (start + 2 > bytes.length) return null;
    var content = start + 2;
    var length = bytes[start + 1];
    if (length >= 0x80) {
      final count = length - 0x80;
      // Indefinite lengths aren't DER; files here need at most three bytes.
      if (count == 0 || count > 3 || content + count > bytes.length) {
        return null;
      }
      length = 0;
      for (final byte in bytes.sublist(content, content + count)) {
        length = length * 256 + byte;
      }
      content += count;
    }
    return _Element(bytes[start], content, content + length);
  }
}

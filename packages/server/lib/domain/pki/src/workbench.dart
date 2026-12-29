import 'dart:convert';
import 'dart:typed_data';

import 'bytes.dart';
import 'certificate.dart';
import 'der.dart';
import 'extensions.dart';
import 'keys.dart';
import 'signed.dart';

/// What the workbench shows of one signature check (Spielregeln §13.2): values,
/// never a verdict on whether to trust.
class SignatureSteps {
  const SignatureSteps({
    required this.stepsAvailable,
    required this.digestOfContent,
    required this.digestFromSignature,
    required this.rawOpened,
    required this.matches,
  });

  /// Only for SHA-256 with RSA; otherwise there is just [matches].
  final bool stepsAvailable;

  /// SHA-256 over the signed content.
  final Uint8List digestOfContent;

  /// Null if what the key makes of the signature is not a signature.
  final Uint8List? digestFromSignature;

  /// What the key makes of the signature, readable or not; empty if nothing is
  /// calculated with the key.
  final Uint8List rawOpened;

  /// What the ordinary check of the signature says.
  final bool matches;
}

/// The signature of [cert] checked with the key of [keyCert], step by step.
/// Names play no part.
SignatureSteps signatureSteps(Certificate cert, Certificate keyCert) {
  final available = cert.signatureAlgorithm == SignatureAlgorithm.sha256Rsa;
  final key = keyCert.publicKey;
  final opened = available ? openRsa(key, cert.signature) : Uint8List(0);
  return SignatureSteps(
    stepsAvailable: available,
    digestOfContent: sha256(cert.signedBytes),
    // Anything else than a well formed signature holds no digest, whatever
    // the calculation makes of it.
    digestFromSignature: isSignatureFor(key, cert.signature)
        ? _digestIn(opened)
        : null,
    rawOpened: opened,
    matches: verifySignature(cert, key),
  );
}

/// The DER of a SHA-256 DigestInfo up to the digest, with and without the NULL
/// parameter; both are in use.
final _digestInfoStarts = [
  for (final parameters in [derNull(), Uint8List(0)])
    Uint8List.fromList(
      derSequence([
        derSequence([derOid('2.16.840.1.101.3.4.2.1'), parameters]),
        derOctetString(Uint8List(32)),
      ]),
    ).sublist(0, parameters.isEmpty ? 17 : 19),
];

/// PKCS#1 v1.5 asks for at least this many bytes of padding.
const _minPadding = 8;

/// The digest of a SHA-256 signature with the shape `00 01 FF … FF 00`,
/// DigestInfo, digest; null if [opened] is anything else.
Uint8List? _digestIn(Uint8List opened) {
  if (opened.length < 2 || opened[0] != 0 || opened[1] != 1) return null;
  var end = 2;
  while (end < opened.length && opened[end] == 0xff) {
    end++;
  }
  if (end - 2 < _minPadding || end == opened.length || opened[end] != 0) {
    return null;
  }
  final rest = opened.sublist(end + 1);
  for (final start in _digestInfoStarts) {
    if (rest.length != start.length + 32) continue;
    var same = true;
    for (var i = 0; i < start.length; i++) {
      same &= rest[i] == start[i];
    }
    if (same) return rest.sublist(start.length);
  }
  return null;
}

/// SHA-256 over what the content of [cert] would be if somebody had changed
/// nothing but "CA: Nein" to "CA: Ja". There is no signature for it.
Uint8List digestWithCaRight(Certificate cert) {
  final fields = DerValue.parse(cert.signedBytes).children;
  final extensionsTag = Tag.constructed(3);
  final hasExtensions = fields.last.tag == extensionsTag;
  return sha256(
    derSequence([
      for (final field in fields)
        if (field.tag != extensionsTag) field.encoded,
      derSequence(tag: extensionsTag, [
        extensionsWithCaRight(
          hasExtensions ? fields.last.children.single.children : const [],
        ),
      ]),
    ]),
  );
}

/// The same with another host name of the same length in place of [name],
/// wherever that stands.
Uint8List digestWithName(Certificate cert, String name, String other) {
  final (from, to) = (ascii.encode(name), ascii.encode(other));
  if (from.length != to.length) throw ArgumentError.value(other, 'other');
  final content = Uint8List.fromList(cert.signedBytes);
  for (var start = 0; start + from.length <= content.length; start++) {
    final end = start + from.length;
    if (sameBytes(Uint8List.sublistView(content, start, end), from)) {
      content.setRange(start, end, to);
    }
  }
  return sha256(content);
}

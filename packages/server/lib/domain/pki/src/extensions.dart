import 'dart:convert';
import 'dart:typed_data';

import 'der.dart';
import 'pki_exception.dart';

const _subjectKeyId = '2.5.29.14';
const _keyUsage = '2.5.29.15';
const _subjectAltName = '2.5.29.17';
const _basicConstraints = '2.5.29.19';
const _nameConstraints = '2.5.29.30';
const _authorityKeyId = '2.5.29.35';
const _extendedKeyUsage = '2.5.29.37';

/// Context tag of a DNS name within a GeneralName.
final _dnsTag = Tag.primitive(2);

/// In the order of their bits.
enum KeyUsage {
  digitalSignature,
  nonRepudiation,
  keyEncipherment,
  dataEncipherment,
  keyAgreement,
  keyCertSign,
  crlSign,
  encipherOnly,
  decipherOnly,
}

enum ExtendedKeyUsage {
  serverAuth('1.3.6.1.5.5.7.3.1'),
  clientAuth('1.3.6.1.5.5.7.3.2'),
  codeSigning('1.3.6.1.5.5.7.3.3'),
  emailProtection('1.3.6.1.5.5.7.3.4'),
  timeStamping('1.3.6.1.5.5.7.3.8'),
  ocspSigning('1.3.6.1.5.5.7.3.9');

  const ExtendedKeyUsage(this._oid);

  final String _oid;
}

class BasicConstraints {
  const BasicConstraints({required this.isCa, this.pathLength});

  final bool isCa;
  final int? pathLength;
}

/// Only the DNS entries of the extension.
class NameConstraints {
  const NameConstraints({
    this.permittedDnsNames = const [],
    this.excludedDnsNames = const [],
    this.isCritical = false,
  });

  final List<String> permittedDnsNames;
  final List<String> excludedDnsNames;
  final bool isCritical;
}

/// The extensions of the certificate view. `null` means "not present".
class CertificateExtensions {
  const CertificateExtensions({
    this.dnsNames = const [],
    this.basicConstraints,
    this.keyUsage,
    this.extendedKeyUsage,
    this.otherExtendedKeyUsages = const [],
    this.nameConstraints,
    this.subjectKeyId,
    this.authorityKeyId,
  });

  /// Reads a SEQUENCE OF Extension; unknown extensions are skipped.
  factory CertificateExtensions.fromDer(DerValue extensions) {
    var dnsNames = const <String>[];
    BasicConstraints? basicConstraints;
    Set<KeyUsage>? keyUsage;
    Set<ExtendedKeyUsage>? extendedKeyUsage;
    var otherExtendedKeyUsages = const <String>[];
    NameConstraints? nameConstraints;
    Uint8List? subjectKeyId;
    Uint8List? authorityKeyId;
    final seen = <String>{};
    for (final extension in extensions.expect(Tag.sequence).children) {
      final reader = extension.expect(Tag.sequence).reader;
      final oid = reader.next().oid;
      final critical = reader.optional(Tag.boolean)?.boolean ?? false;
      final bytes = reader.next(Tag.octetString).content;
      reader.end();
      if (!seen.add(oid)) throw const PkiException('extension appears twice');
      DerValue value() => DerValue.parse(bytes);
      switch (oid) {
        case _subjectAltName:
          dnsNames = [
            for (final name in value().expect(Tag.sequence).children)
              if (name.tag == _dnsTag) latin1.decode(name.content),
          ];
        case _basicConstraints:
          basicConstraints = _readBasicConstraints(value());
        case _keyUsage:
          keyUsage = _readKeyUsage(value());
        case _extendedKeyUsage:
          final oids = {
            for (final usage in value().expect(Tag.sequence).children)
              usage.oid,
          };
          extendedKeyUsage = {
            for (final usage in ExtendedKeyUsage.values)
              if (oids.contains(usage._oid)) usage,
          };
          otherExtendedKeyUsages = [
            ...oids.difference({
              for (final usage in ExtendedKeyUsage.values) usage._oid,
            }),
          ];
        case _nameConstraints:
          nameConstraints = _readNameConstraints(value(), critical);
        case _subjectKeyId:
          subjectKeyId = value().expect(Tag.octetString).content;
        case _authorityKeyId:
          authorityKeyId = value()
              .expect(Tag.sequence)
              .reader
              .optional(Tag.primitive(0))
              ?.content;
      }
    }
    return CertificateExtensions(
      dnsNames: dnsNames,
      basicConstraints: basicConstraints,
      keyUsage: keyUsage,
      extendedKeyUsage: extendedKeyUsage,
      otherExtendedKeyUsages: otherExtendedKeyUsages,
      nameConstraints: nameConstraints,
      subjectKeyId: subjectKeyId,
      authorityKeyId: authorityKeyId,
    );
  }

  final List<String> dnsNames;
  final BasicConstraints? basicConstraints;
  final Set<KeyUsage>? keyUsage;
  final Set<ExtendedKeyUsage>? extendedKeyUsage;

  /// OIDs of usages without a name here. Read only; they are never written.
  final List<String> otherExtendedKeyUsages;
  final NameConstraints? nameConstraints;
  final Uint8List? subjectKeyId;
  final Uint8List? authorityKeyId;

  /// The SEQUENCE OF Extension, or `null` when there is nothing to write.
  Uint8List? toDer() {
    Uint8List extension(String oid, Uint8List value, {bool critical = false}) =>
        derSequence([
          derOid(oid),
          if (critical) derBoolean(true),
          derOctetString(value),
        ]);
    final extensions = [
      if (basicConstraints case final constraints?)
        extension(
          _basicConstraints,
          derSequence([
            if (constraints.isCa) derBoolean(true),
            if (constraints.pathLength case final length?)
              derInteger(BigInt.from(length)),
          ]),
          critical: true,
        ),
      if (keyUsage case final usages?)
        extension(_keyUsage, writeKeyUsage(usages), critical: true),
      if (extendedKeyUsage case final usages?)
        extension(_extendedKeyUsage, writeExtendedKeyUsage(usages)),
      if (dnsNames.isNotEmpty)
        extension(
          _subjectAltName,
          derSequence([for (final name in dnsNames) writeDnsName(name)]),
        ),
      if (nameConstraints case final constraints?)
        extension(
          _nameConstraints,
          derSequence([
            for (final (tag, names) in [
              (Tag.constructed(0), constraints.permittedDnsNames),
              (Tag.constructed(1), constraints.excludedDnsNames),
            ])
              if (names.isNotEmpty)
                derSequence(tag: tag, [
                  for (final name in names) derSequence([writeDnsName(name)]),
                ]),
          ]),
          critical: constraints.isCritical,
        ),
      if (subjectKeyId case final id?)
        extension(_subjectKeyId, derOctetString(id)),
      if (authorityKeyId case final id?)
        extension(
          _authorityKeyId,
          derSequence([derValue(Tag.primitive(0), id)]),
        ),
    ];
    return extensions.isEmpty ? null : derSequence(extensions);
  }
}

/// The SEQUENCE OF Extension with the [extensions] of a certificate, only that
/// their basic constraints say "CA: Ja".
Uint8List extensionsWithCaRight(List<DerValue> extensions) {
  final caRight = const CertificateExtensions(
    basicConstraints: BasicConstraints(isCa: true),
  ).toDer()!;
  bool isConstraints(DerValue extension) =>
      extension.reader.next().oid == _basicConstraints;
  return derSequence([
    if (!extensions.any(isConstraints)) DerValue.parse(caRight).content,
    for (final extension in extensions)
      isConstraints(extension)
          ? DerValue.parse(caRight).content
          : extension.encoded,
  ]);
}

/// A DNS name is an IA5String; other characters are a programming error.
Uint8List writeDnsName(String name) => derValue(_dnsTag, ascii.encode(name));

BasicConstraints _readBasicConstraints(DerValue value) {
  final reader = value.expect(Tag.sequence).reader;
  final isCa = reader.optional(Tag.boolean)?.boolean ?? false;
  final length = reader.optional(Tag.integer)?.integer;
  reader.end();
  if (length != null && (length.isNegative || length.bitLength > 31)) {
    throw const PkiException('path length out of range');
  }
  return BasicConstraints(isCa: isCa, pathLength: length?.toInt());
}

Set<KeyUsage> _readKeyUsage(DerValue value) {
  final content = value.expect(Tag.bitString).content;
  if (content.isEmpty) throw const PkiException('empty bit string');
  return {
    for (final usage in KeyUsage.values)
      if (1 + usage.index ~/ 8 < content.length &&
          content[1 + usage.index ~/ 8] & 0x80 >> usage.index % 8 != 0)
        usage,
  };
}

Uint8List writeKeyUsage(Set<KeyUsage> usages) {
  // DER drops trailing zero bits.
  final highest = usages.fold(-1, (h, u) => u.index > h ? u.index : h);
  final bytes = List.filled(highest ~/ 8 + (highest < 0 ? 0 : 1), 0);
  for (final usage in usages) {
    bytes[usage.index ~/ 8] |= 0x80 >> usage.index % 8;
  }
  return derBitString(bytes, unusedBits: highest < 0 ? 0 : 7 - highest % 8);
}

Uint8List writeExtendedKeyUsage(Set<ExtendedKeyUsage> usages) =>
    derSequence([for (final usage in usages) derOid(usage._oid)]);

NameConstraints _readNameConstraints(DerValue value, bool critical) {
  final reader = value.expect(Tag.sequence).reader;
  List<String> names(int tag) => [
    for (final subtree in reader.optional(tag)?.children ?? const <DerValue>[])
      if (subtree.expect(Tag.sequence).reader.next() case final base
          when base.tag == _dnsTag)
        latin1.decode(base.content),
  ];
  final permitted = names(Tag.constructed(0));
  final excluded = names(Tag.constructed(1));
  reader.end();
  return NameConstraints(
    permittedDnsNames: permitted,
    excludedDnsNames: excluded,
    isCritical: critical,
  );
}

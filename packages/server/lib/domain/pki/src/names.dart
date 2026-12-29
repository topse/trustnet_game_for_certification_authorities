import 'dart:convert';
import 'dart:typed_data';

import 'der.dart';

const _commonNameOid = '2.5.4.3';
const _organizationOid = '2.5.4.10';
const _countryOid = '2.5.4.6';

const _shortNames = {
  _commonNameOid: 'CN',
  _organizationOid: 'O',
  '2.5.4.11': 'OU',
  _countryOid: 'C',
  '2.5.4.7': 'L',
  '2.5.4.8': 'ST',
  '1.2.840.113549.1.9.1': 'emailAddress',
};

/// One entry of a distinguished name.
typedef NameAttribute = ({String oid, String value});

/// A subject or issuer name. Two names are equal when their attribute types
/// and texts are, whatever string type DER used for them.
class DistinguishedName {
  DistinguishedName(Iterable<NameAttribute> attributes)
    : attributes = List.unmodifiable(attributes);

  DistinguishedName.of({String? commonName, String? organization})
    : this([
        if (commonName != null) (oid: _commonNameOid, value: commonName),
        if (organization != null) (oid: _organizationOid, value: organization),
      ]);

  factory DistinguishedName.fromDer(DerValue name) => DistinguishedName([
    for (final set in name.expect(Tag.sequence).children)
      for (final entry in set.expect(Tag.set).children)
        _attribute(entry.expect(Tag.sequence).reader),
  ]);

  static NameAttribute _attribute(DerReader reader) {
    final attribute = (oid: reader.next().oid, value: reader.next().text);
    reader.end();
    return attribute;
  }

  final List<NameAttribute> attributes;

  String? get commonName => _first(_commonNameOid);

  /// A name may hold several of them.
  List<String> get commonNames => [
    for (final (:oid, :value) in attributes)
      if (oid == _commonNameOid) value,
  ];

  String? get organization => _first(_organizationOid);

  String? _first(String oid) =>
      attributes.where((a) => a.oid == oid).firstOrNull?.value;

  /// Strings are UTF-8 as RFC 5280 asks for.
  Uint8List toDer() => derSequence([
    for (final (:oid, :value) in attributes)
      derSequence(tag: Tag.set, [
        derSequence([
          derOid(oid),
          // RFC 5280 requires PrintableString for the country.
          derValue(
            oid == _countryOid ? Tag.printableString : Tag.utf8String,
            utf8.encode(value),
          ),
        ]),
      ]),
  ]);

  @override
  bool operator ==(Object other) =>
      other is DistinguishedName &&
      other.attributes.length == attributes.length &&
      Iterable.generate(attributes.length)
          .every((i) => other.attributes[i] == attributes[i]);

  @override
  int get hashCode => Object.hashAll(attributes);

  @override
  String toString() => attributes
      .map((a) => '${_shortNames[a.oid] ?? a.oid}=${a.value}')
      .join(', ');
}

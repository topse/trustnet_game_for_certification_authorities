/// The thin layer between asn1lib and this module: elements are read one level
/// at a time, and every failure is a [PkiException].
///
/// Reading goes through [ASN1Object] rather than [ASN1Parser] because the
/// parser of asn1lib 1.6.9 decodes every element at once and then fails on
/// T61String and BMPString names with non-ASCII characters and on
/// VisibleString. Its time types read a two digit year up to 75 as 20xx
/// (RFC 5280: up to 49) and accept impossible dates and a missing `Z`, so
/// strings and times are decoded here.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:asn1lib/asn1lib.dart';

import 'pki_exception.dart';

abstract final class Tag {
  static const boolean = 0x01;
  static const integer = 0x02;
  static const bitString = 0x03;
  static const octetString = 0x04;
  static const nul = 0x05;
  static const oid = 0x06;
  static const utf8String = 0x0c;
  static const numericString = 0x12;
  static const printableString = 0x13;
  static const t61String = 0x14;
  static const ia5String = 0x16;
  static const utcTime = 0x17;
  static const generalizedTime = 0x18;
  static const visibleString = 0x1a;
  static const bmpString = 0x1e;
  static const sequence = 0x30;
  static const set = 0x31;

  /// A context specific tag `[number]` holding a plain value.
  static int primitive(int number) => 0x80 | number;

  /// A context specific tag `[number]` holding further values.
  static int constructed(int number) => 0xa0 | number;
}

Never _malformed(String what) => throw PkiException('malformed DER: $what');

/// One tag-length-value element. The bytes are views into the input.
class DerValue {
  DerValue._(this.tag, this.encoded, this.content);

  /// Reads exactly one value that fills [bytes].
  factory DerValue.parse(Uint8List bytes) {
    final value = DerValue.parsePrefix(bytes, 0);
    // asn1lib ignores whatever follows the element.
    if (value.encoded.length != bytes.length) _malformed('trailing bytes');
    return value;
  }

  /// Reads the value starting at [start]; more data may follow.
  factory DerValue.parsePrefix(Uint8List bytes, int start) {
    // asn1lib fails with a RangeError on empty input.
    if (start >= bytes.length) _malformed('truncated');
    final rest = Uint8List.sublistView(bytes, start);
    final ASN1Object element;
    try {
      element = ASN1Object.fromBytes(rest);
    } on ASN1Exception catch (e) {
      _malformed(e.message);
    }
    // asn1lib takes the BER indefinite length for an empty value.
    if (rest[1] == 0x80) _malformed('indefinite length');
    return DerValue._(
      element.tag,
      Uint8List.sublistView(rest, 0, element.totalEncodedByteLength),
      element.valueBytes(),
    );
  }

  final int tag;
  final Uint8List encoded;
  final Uint8List content;

  DerValue expect(int expected) =>
      tag == expected ? this : _malformed('unexpected tag $tag');

  /// The values inside a constructed value.
  List<DerValue> get children {
    if (tag & 0x20 == 0) _malformed('value has no elements');
    final values = <DerValue>[];
    for (var position = 0; position < content.length;) {
      final value = DerValue.parsePrefix(content, position);
      values.add(value);
      position += value.encoded.length;
    }
    return values;
  }

  DerReader get reader => DerReader(children);

  BigInt get integer {
    expect(Tag.integer);
    return _decode(() => ASN1Integer.fromBytes(encoded).valueAsBigInteger);
  }

  /// Checked here because asn1lib reads every byte but FF as false.
  bool get boolean {
    expect(Tag.boolean);
    return switch (content) {
      [0x00] => false,
      [0xff] => true,
      _ => _malformed('boolean'),
    };
  }

  /// The bytes of a bit string that is a whole number of bytes long.
  Uint8List get bitStringBytes {
    expect(Tag.bitString);
    final bits = _decode(() => ASN1BitString.fromBytes(encoded));
    if (bits.unusedbits != 0) _malformed('bit string');
    return bits.contentBytes();
  }

  String get oid {
    expect(Tag.oid);
    final oid = _decode(() => ASN1ObjectIdentifier.fromBytes(encoded));
    return oid.identifier!;
  }

  T _decode<T>(T Function() decode) {
    try {
      return decode();
    } on ASN1Exception catch (e) {
      _malformed(e.message);
    }
  }

  String get text {
    switch (tag) {
      case Tag.utf8String:
        try {
          return utf8.decode(content);
        } on FormatException {
          _malformed('invalid UTF-8');
        }
      case Tag.printableString ||
          Tag.ia5String ||
          Tag.numericString ||
          Tag.visibleString ||
          // T.61 is treated as Latin-1, as OpenSSL does.
          Tag.t61String:
        return latin1.decode(content);
      case Tag.bmpString:
        if (content.length.isOdd) _malformed('BMPString size');
        return String.fromCharCodes([
          for (var i = 0; i < content.length; i += 2)
            content[i] << 8 | content[i + 1],
        ]);
      default:
        _malformed('unsupported string type $tag');
    }
  }

  DateTime get time {
    final pattern = switch (tag) {
      Tag.utcTime => RegExp(r'^(\d\d)(\d\d)(\d\d)(\d\d)(\d\d)(\d\d)Z$'),
      Tag.generalizedTime => RegExp(
        r'^(\d{4})(\d\d)(\d\d)(\d\d)(\d\d)(\d\d)(?:\.\d+)?Z$',
      ),
      _ => _malformed('not a time'),
    };
    final match = pattern.firstMatch(latin1.decode(content));
    if (match == null) _malformed('time format');
    final parts = [for (var i = 1; i <= 6; i++) int.parse(match.group(i)!)];
    var [year, month, day, hour, minute, second] = parts;
    if (tag == Tag.utcTime) year += year < 50 ? 2000 : 1900;
    final time = DateTime.utc(year, month, day, hour, minute, second);
    // DateTime carries overflowing fields into the next unit.
    if (time.month != month ||
        time.day != day ||
        time.hour != hour ||
        time.minute != minute ||
        time.second != second) {
      _malformed('time out of range');
    }
    return time;
  }
}

/// Walks the elements of a constructed value in order.
class DerReader {
  DerReader(this._values);

  final List<DerValue> _values;
  var _position = 0;

  bool get hasMore => _position < _values.length;

  DerValue next([int? tag]) {
    if (!hasMore) _malformed('element missing');
    final value = _values[_position++];
    return tag == null ? value : value.expect(tag);
  }

  /// The next element if it has [tag].
  DerValue? optional(int tag) =>
      hasMore && _values[_position].tag == tag ? _values[_position++] : null;

  void end() {
    if (hasMore) _malformed('unexpected element');
  }
}

Uint8List derValue(int tag, List<int> content) =>
    ASN1Object.preEncoded(tag, Uint8List.fromList(content)).encodedBytes;

/// ASN1Sequence and ASN1Set take asn1lib objects, and the latter drops equal
/// elements; the elements here are already encoded.
Uint8List derSequence(List<List<int>> elements, {int tag = Tag.sequence}) =>
    derValue(tag, [for (final element in elements) ...element]);

Uint8List derInteger(BigInt value) => ASN1Integer(value).encodedBytes;

Uint8List derOid(String oid) =>
    ASN1ObjectIdentifier.fromComponentString(oid).encodedBytes;

Uint8List derBoolean(bool value) => ASN1Boolean(value).encodedBytes;

Uint8List derNull() => ASN1Null().encodedBytes;

Uint8List derOctetString(List<int> bytes) =>
    ASN1OctetString(bytes).encodedBytes;

Uint8List derBitString(List<int> bytes, {int unusedBits = 0}) =>
    ASN1BitString(bytes, unusedbits: unusedBits).encodedBytes;

/// UTCTime up to 2049 and GeneralizedTime after that (RFC 5280).
Uint8List derTime(DateTime time) {
  final utc = time.toUtc();
  return utc.year >= 1950 && utc.year < 2050
      ? ASN1UtcTime(utc).encodedBytes
      : ASN1GeneralizedTime(utc).encodedBytes;
}

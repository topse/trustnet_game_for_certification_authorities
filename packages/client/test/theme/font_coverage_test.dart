import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// A character missing in the bundled fonts shows as a box: there is no font to
/// fall back to (nothing is loaded from the internet).
void main() {
  test('the bundled fonts have every character of the texts', () {
    final used = <int>{};
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      for (final line in file.readAsLinesSync()) {
        if (line.trimLeft().startsWith('//')) continue;
        // Upper case too: headings and buttons are shown that way.
        used.addAll('$line${line.toUpperCase()}'.runes.where((r) => r > 127));
      }
    }

    for (final name in ['Roboto-Regular', 'RobotoMono-Regular']) {
      final covered = _characters(File('fonts/$name.ttf').readAsBytesSync());
      expect(
        String.fromCharCodes(used.where((r) => !covered.contains(r))),
        isEmpty,
        reason: name,
      );
    }
  });
}

/// The characters of a TrueType font, from the format 4 table of its "cmap".
Set<int> _characters(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  int u16(int at) => data.getUint16(at);
  int u32(int at) => data.getUint32(at);

  final record = [for (var i = 0; i < u16(4); i++) 12 + 16 * i]
      .firstWhere((at) => String.fromCharCodes(bytes, at, at + 4) == 'cmap');
  final cmap = u32(record + 8);
  final table = [
    for (var i = 0; i < u16(cmap + 2); i++) cmap + u32(cmap + 8 + 8 * i),
  ].firstWhere((at) => u16(at) == 4);

  final segments = u16(table + 6) ~/ 2;
  final ends = table + 14;
  final starts = ends + 2 * segments + 2;
  final deltas = starts + 2 * segments;
  final offsets = deltas + 2 * segments;
  final characters = <int>{};
  for (var i = 0; i < 2 * segments; i += 2) {
    for (var c = u16(starts + i); c <= u16(ends + i) && c < 0xffff; c++) {
      final offset = u16(offsets + i);
      final glyph = offset == 0
          ? (c + u16(deltas + i)) & 0xffff
          : u16(offsets + i + offset + 2 * (c - u16(starts + i)));
      if (glyph != 0) characters.add(c);
    }
  }
  return characters;
}

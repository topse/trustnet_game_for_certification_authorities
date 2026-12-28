import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trustnet_client/theme/font_licences.dart';

void main() {
  testWidgets('the licences of the bundled fonts are listed', (tester) async {
    addTearDown(LicenseRegistry.reset);
    registerFontLicences();

    final texts = <String, String>{};
    await tester.runAsync(() async {
      await for (final licence in LicenseRegistry.licenses) {
        for (final package in licence.packages) {
          texts[package] = [
            for (final paragraph in licence.paragraphs) paragraph.text,
          ].join('\n');
        }
      }
    });

    expect(texts['Roboto'], contains('Apache License'));
    expect(texts['Roboto Mono'], isNotEmpty);
  });
}

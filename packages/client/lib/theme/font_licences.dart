import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The bundled fonts and their licence files. The licence page only knows the
/// licences of packages by itself.
const _fontLicences = {
  'Roboto': 'fonts/Roboto-LICENSE.txt',
  'Roboto Mono': 'fonts/RobotoMono-LICENSE.txt',
};

void registerFontLicences() => LicenseRegistry.addLicense(() async* {
  for (final MapEntry(key: font, value: asset) in _fontLicences.entries) {
    yield LicenseEntryWithLineBreaks([
      font,
    ], await rootBundle.loadString(asset));
  }
});

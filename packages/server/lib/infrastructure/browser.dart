import 'dart:io';

/// Opens [url] in the default browser. Throws a [ProcessException] if the
/// system has no program for that.
///
/// Written here because the packages for it need Flutter or are unmaintained.
Future<void> openInBrowser(String url) async {
  final (program, arguments) = switch (Platform.operatingSystem) {
    'windows' => ('rundll32', ['url.dll,FileProtocolHandler', url]),
    'macos' => ('open', [url]),
    _ => ('xdg-open', [url]),
  };
  // Detached: the browser may stay open long after the server has ended.
  await Process.start(program, arguments, mode: ProcessStartMode.detached);
}

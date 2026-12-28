import 'dart:io';

import 'package:args/args.dart';
import 'package:trustnet_server/api/client_files.dart';

/// TrustNet's own fixed port (Architektur.md §1).
const _defaultPort = '4211';

/// Where `flutter build web` puts the client, seen from packages/server.
const _defaultClientDir = '../client/build/web';

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('port', defaultsTo: _defaultPort, help: 'Port des Servers')
    ..addOption(
      'client-dir',
      defaultsTo: _defaultClientDir,
      help: 'Ordner mit dem gebauten Client',
    );

  final ArgResults options;
  try {
    options = parser.parse(arguments);
  } on FormatException catch (error) {
    _fail(64, '${error.message}\nMöglich sind:\n${parser.usage}');
    return;
  }

  final port = int.tryParse(options.option('port')!);
  if (port == null || port < 1 || port > 65535) {
    _fail(64, '--port erwartet eine Zahl von 1 bis 65535.');
    return;
  }

  final clientDir = options.option('client-dir')!;
  if (!File('$clientDir/index.html').existsSync()) {
    _fail(
      66,
      'Kein gebauter Client in "${Directory(clientDir).absolute.path}".\n'
      'Zuerst bauen: dart run melos run build:client',
    );
    return;
  }

  try {
    await serveClient(
      clientFilesHandler(clientDir),
      InternetAddress.anyIPv4,
      port,
    );
  } on SocketException catch (error) {
    _fail(
      69,
      'Port $port ist nicht verfügbar (${error.osError?.message.trim()}).\n'
      'Läuft der Server schon? Sonst einen anderen Port wählen: --port 4212',
    );
    return;
  }

  stdout.writeln('TrustNet läuft: http://localhost:$port');
  stdout.writeln('Beenden mit Strg+C.');
}

void _fail(int code, String message) {
  stderr.writeln(message);
  exitCode = code;
}

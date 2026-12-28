import 'dart:io';
import 'dart:math';

import 'package:args/args.dart';
import 'package:clock/clock.dart';
import 'package:logging/logging.dart';
import 'package:trustnet_server/api/api.dart';
import 'package:trustnet_server/api/client_files.dart';
import 'package:trustnet_server/application/game_service.dart';
import 'package:trustnet_server/infrastructure/browser.dart';
import 'package:trustnet_server/infrastructure/network_addresses.dart';

/// TrustNet's own fixed port (Architektur.md §1).
const _defaultPort = '4211';

/// Where `flutter build web` puts the client, seen from packages/server.
const _defaultClientDir = '../client/build/web';

/// Holds the XCA package (Architektur.md §2).
const _defaultDownloadsDir = 'downloads';

Future<void> main(List<String> arguments) async {
  Logger.root.onRecord.listen(
    (record) => stderr.writeln('${record.level.name}: ${record.message}'),
  );

  final parser = ArgParser()
    ..addOption('port', defaultsTo: _defaultPort, help: 'Port des Servers')
    ..addOption(
      'client-dir',
      defaultsTo: _defaultClientDir,
      help: 'Ordner mit dem gebauten Client',
    )
    ..addOption(
      'downloads-dir',
      defaultsTo: _defaultDownloadsDir,
      help: 'Ordner mit dem XCA-Paket (ZIP)',
    )
    ..addOption(
      'password',
      help: 'Kennwort für den Leitstand (sonst wird eines erzeugt)',
    )
    ..addFlag('open', defaultsTo: true, help: 'Leitstand im Browser öffnen');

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

  final random = Random.secure();
  final password = options.option('password') ?? _newPassword(random);
  if (password.isEmpty) {
    _fail(64, '--password darf nicht leer sein.');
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

  Future<GameAddresses> findAddresses() => findGameAddresses(port);
  final addresses = await findAddresses();
  final service = GameService(
    clock: const Clock(),
    random: random,
    password: password,
    addresses: addresses,
    findAddresses: findAddresses,
  );

  final HttpServer server;
  try {
    server = await serveCompressed(
      trustnetHandler(
        service: service,
        downloadsDir: options.option('downloads-dir')!,
        client: clientFilesHandler(clientDir),
      ),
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

  final console = 'http://localhost:$port/leitstand';
  // The preselected address comes first: it is the one the projection shows.
  final gameAddresses = [
    addresses.preselected,
    ...addresses.all.where((address) => address != addresses.preselected),
  ];
  stdout.writeln('''
TrustNet läuft.

Adresse des Spiels:  ${gameAddresses.join('\n                     ')}
Projektion:          http://localhost:$port/projektion
Leitstand:           $console
Kennwort:            $password

Beenden mit Strg+C.''');

  if (options.flag('open')) {
    try {
      await openInBrowser(console);
    } on ProcessException catch (error) {
      stderr.writeln(
        'Der Browser ließ sich nicht öffnen (${error.message.trim()}). '
        'Bitte selbst aufrufen: $console',
      );
    }
  }

  await ProcessSignal.sigint.watch().first;
  stdout.writeln('TrustNet wird beendet.');
  await service.close();
  await server.close(force: true);
}

/// Easy to read off the screen and to type: two syllable pairs and a number.
String _newPassword(Random random) {
  String pick(String letters) => letters[random.nextInt(letters.length)];
  String word() =>
      List.generate(2, (_) => pick('bdfghkmnprstw') + pick('aeiou')).join();
  return '${word()}-${word()}-${10 + random.nextInt(90)}';
}

void _fail(int code, String message) {
  stderr.writeln(message);
  exitCode = code;
}

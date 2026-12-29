import 'dart:io';
import 'dart:math';

import 'package:args/args.dart';
import 'package:clock/clock.dart';
import 'package:logging/logging.dart';
import 'package:trustnet_server/api/api.dart';
import 'package:trustnet_server/api/client_files.dart';
import 'package:trustnet_server/application/game_service.dart';
import 'package:trustnet_server/application/recorded_game.dart';
import 'package:trustnet_server/domain/game/authorities.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_types.dart';
import 'package:trustnet_server/infrastructure/browser.dart';
import 'package:trustnet_server/infrastructure/config_file.dart';
import 'package:trustnet_server/infrastructure/key_generation.dart';
import 'package:trustnet_server/infrastructure/key_pool.dart';
import 'package:trustnet_server/infrastructure/network_addresses.dart';
import 'package:trustnet_server/infrastructure/persistence/authority_store.dart';
import 'package:trustnet_server/infrastructure/persistence/data_file_lock.dart';
import 'package:trustnet_server/infrastructure/persistence/game_journal_store.dart';
import 'package:trustnet_server/infrastructure/persistence/side_task_draw_store.dart';

/// TrustNet's own fixed port (Architektur.md §1).
const _defaultPort = '4211';

/// Where `flutter build web` puts the client, seen from packages/server.
const _defaultClientDir = '../client/build/web';

/// Root, neighbour companies and the running game (Architektur.md §10).
const _defaultDataFile = 'trustnet.sqlite';

/// The game's numbers (Spielregeln §12).
const _defaultConfigFile = 'trustnet.yaml';

/// From this many steps on it takes a moment to restore a game.
const _longReplay = 2000;

/// Holds the XCA package (Architektur.md §2).
const _defaultDownloadsDir = 'downloads';

Future<void> main(List<String> arguments) async {
  Logger.root.onRecord.listen((record) {
    stderr.writeln('${record.level.name}: ${record.message}');
    if (record.error case final error?) stderr.writeln(error);
    if (record.level >= Level.SEVERE) {
      if (record.stackTrace case final stackTrace?) stderr.writeln(stackTrace);
    }
  });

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
      'data-file',
      defaultsTo: _defaultDataFile,
      help: 'Datei mit Root, Nachbarfirmen und Spielstand',
    )
    ..addOption(
      'config',
      defaultsTo: _defaultConfigFile,
      help: 'Konfigurationsdatei mit den Zahlenwerten',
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

  final configFile = File(options.option('config')!);
  final GameConfig config;
  try {
    config = readConfigFile(
      configFile.path,
      optional: !options.wasParsed('config'),
    );
  } on ConfigFileException catch (error) {
    _fail(error.invalid ? 65 : 74, error.message);
    return;
  }

  final usedConfig = configFile.existsSync()
      ? configFile.absolute.path
      : 'Voreinstellungen (keine Datei "${configFile.path}" vorhanden)';

  // The port comes first: a second start must not get as far as the data file.
  final HttpServer server;
  try {
    server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  } on SocketException catch (error) {
    _fail(
      69,
      'Port $port ist nicht verfügbar (${error.osError?.message.trim()}).\n'
      'Läuft der Server schon? Ein zweiter braucht einen eigenen Port und eine '
      'eigene Datei: --port 4212 --data-file zweites-spiel.sqlite',
    );
    return;
  }

  final dataFile = options.option('data-file')!;
  final RandomAccessFile? lock;
  try {
    lock = await lockDataFile(dataFile);
  } on AuthorityStoreException catch (error) {
    await server.close(force: true);
    _fail(74, error.message);
    return;
  }
  if (lock == null) {
    await server.close(force: true);
    _fail(
      69,
      'Diese Datei benutzt schon ein laufender TrustNet-Server: '
      '"${File(dataFile).absolute.path}".\n'
      'Ein zweiter Server braucht eine eigene, z. B. '
      '--data-file zweites-spiel.sqlite',
    );
    return;
  }
  if (!File(dataFile).existsSync()) {
    stdout.writeln('Erster Start: Root und Nachbarfirmen werden erzeugt …');
  }
  final Authorities authorities;
  final SideTaskDrawStore sideTaskDraws;
  final GameJournalStore journal;
  SideTaskDrawStore? opened;
  try {
    authorities = await openAuthorities(
      dataFile,
      clock: const Clock(),
      random: random,
      newKey: generateKeyInIsolate,
    );
    sideTaskDraws = opened = await openSideTaskDraws(
      dataFile,
      onFailure: (error, stackTrace) => Logger('persistence').warning(
        'Wie oft ein Sonderauftrag schon vorkam, ließ sich nicht speichern.',
        error,
        stackTrace,
      ),
    );
    journal = await openGameJournal(
      dataFile,
      onFailure: (error, stackTrace) => Logger('persistence').severe(
        'DER SPIELSTAND WIRD NICHT MEHR GESPEICHERT. Das Spiel läuft weiter, '
        'nach einem Neustart des Servers fehlt aber alles ab jetzt. '
        'Speicherplatz und Rechte der Datei "$dataFile" prüfen; der Server '
        'versucht es bei jeder Änderung erneut.',
        error,
        stackTrace,
      ),
      onRecovery: () => Logger('persistence')
          .warning('Der Spielstand wird wieder gespeichert, es fehlt nichts.'),
    );
  } on AuthorityStoreException catch (error) {
    // Its isolate would keep the program running.
    await opened?.close();
    await lock.close();
    await server.close(force: true);
    _fail(error.damaged ? 65 : 74, error.message);
    return;
  }

  Future<GameAddresses> findAddresses() => findGameAddresses(port);
  final addresses = await findAddresses();
  final keys = KeyPool(generateKeyInIsolate);
  final surroundings = GameSurroundings(
    clock: const Clock(),
    random: random,
    authorities: authorities,
    keys: keys,
    sideTaskTypes: sideTaskTypes,
    sideTaskDraws: sideTaskDraws,
    journal: journal,
    config: config,
  );
  final (game, restoration) = switch (journal.takeStored()) {
    null => (RecordedGame(surroundings), null),
    final stored => await RecordedGame.restore(
      stored,
      surroundings,
      onProgress: _progressOutput(),
    ),
  };
  final service = GameService(
    record: game,
    random: random,
    password: password,
    addresses: addresses,
    findAddresses: findAddresses,
    keys: keys,
  );

  serveCompressedOn(
    server,
    trustnetHandler(
      service: service,
      downloadsDir: options.option('downloads-dir')!,
      client: clientFilesHandler(clientDir),
    ),
  );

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
Konfiguration:       $usedConfig
${restoration == null ? '' : '\n${restoration.message}\n'}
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
  await server.close(force: true);
  await service.close();
  await keys.close();
  await sideTaskDraws.close();
  await journal.close();
  await lock.close();
}

/// Says at every tenth how far a long replay is.
void Function(int done, int total) _progressOutput() {
  var shown = 0;
  return (done, total) {
    final tenths = done * 10 ~/ total;
    if (total < _longReplay || tenths == shown) return;
    shown = tenths;
    stdout.writeln('Gespeichertes Spiel wird geladen … ${tenths * 10} %');
  };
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

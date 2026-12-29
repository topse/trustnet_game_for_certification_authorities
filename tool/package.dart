import 'dart:io';

import 'package:markdown/markdown.dart';

const _target = 'dist/TrustNet';

/// Builds the folder a teacher copies to their computer and starts without
/// installing anything.
Future<void> main() async {
  if (!Platform.isWindows) {
    stderr.writeln('Der Programmordner lässt sich nur unter Windows bauen.');
    exitCode = 69;
    return;
  }

  // The folder may have been played in: the game state is nobody's to delete.
  if (File('$_target/trustnet.sqlite').existsSync()) {
    stderr.writeln(
      'In "$_target" liegt ein Spielstand (trustnet.sqlite).\n'
      'Zuerst den Ordner verschieben oder umbenennen.',
    );
    exitCode = 73;
    return;
  }
  final target = Directory(_target);
  if (target.existsSync()) target.deleteSync(recursive: true);
  target.createSync(recursive: true);
  final root = target.absolute.path;

  await _run('flutter', [
    'build',
    'web',
    '--release',
    '--no-web-resources-cdn',
    '--output',
    '$root/client',
  ], 'packages/client');
  await _run('dart', [
    'build',
    'cli',
    '--output',
    '$root/build',
  ], 'packages/server');
  Directory('$root/build/bundle').renameSync('$root/server');
  Directory('$root/build').deleteSync(recursive: true);

  File('packages/server/config/trustnet.yaml').copySync('$root/trustnet.yaml');
  Directory('$root/downloads').createSync();
  File('$root/TrustNet starten.cmd').writeAsStringSync(_starter);
  File(
    '$root/Kurzanleitung.html',
  ).writeAsStringSync(_page(File('docs/Kurzanleitung.md').readAsStringSync()));
  stdout.writeln('Fertig: $root');
}

Future<void> _run(String program, List<String> arguments, String folder) async {
  final process = await Process.start(
    program,
    arguments,
    workingDirectory: folder,
    mode: ProcessStartMode.inheritStdio,
    // On Windows flutter and dart are batch files.
    runInShell: true,
  );
  final code = await process.exitCode;
  if (code != 0) {
    throw ProcessException(program, arguments, 'Fehlgeschlagen', code);
  }
}

/// The window stays open after an error, so that the message can be read.
/// ASCII only: cmd reads the file before it knows an encoding.
final _starter = [
  '@echo off',
  'title TrustNet',
  'chcp 65001 >nul',
  'cd /d "%~dp0"',
  r'server\bin\trustnet_server.exe --client-dir client %*',
  // Windows reports a crash as a negative number, which "errorlevel 1" misses.
  'if not %errorlevel%==0 pause',
  '',
].join('\r\n');

String _page(String text) =>
    '''
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<title>TrustNet – Kurzanleitung</title>
<style>
body { max-width: 42rem; margin: 2rem auto; padding: 0 1rem; font: 1rem/1.5 sans-serif; }
code { background: #eee; padding: 0 .2em; }
</style>
</head>
<body>
${markdownToHtml(text, extensionSet: ExtensionSet.gitHubFlavored)}
</body>
</html>
''';

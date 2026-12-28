import 'dart:io';

import 'package:shelf/shelf.dart';

/// The XCA package to offer: the first ZIP file in [directory], if there is one.
///
/// Looked up on every request, so the teacher can add it while the server runs.
File? xcaPackage(String directory) {
  final folder = Directory(directory);
  if (!folder.existsSync()) return null;
  final packages =
      folder
          .listSync()
          .whereType<File>()
          .where((file) => file.path.toLowerCase().endsWith('.zip'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return packages.firstOrNull;
}

Response xcaDownload(String directory) {
  final package = xcaPackage(directory);
  if (package == null) return Response.notFound('Not found');

  final name = package.uri.pathSegments.last;
  // Header values must be ASCII; `filename*` carries the real name.
  final plainName = name.replaceAll(RegExp(r'[^\x20-\x7E]|["\\]'), '_');
  return Response.ok(
    package.openRead(),
    headers: {
      'content-type': 'application/zip',
      'content-length': '${package.lengthSync()}',
      'content-disposition':
          'attachment; filename="$plainName"; '
          "filename*=UTF-8''${Uri.encodeComponent(name)}",
    },
  );
}

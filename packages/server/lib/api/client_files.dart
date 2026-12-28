import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_static/shelf_static.dart';

/// Paths of the client's views besides `/`; the client resolves them itself.
const _viewPaths = ['projektion', 'leitstand', 'pruefseite'];

/// Delivers the built client from [directory], which must contain `index.html`.
Handler clientFilesHandler(String directory) {
  final files = createStaticHandler(directory, defaultDocument: 'index.html');
  final views = {
    for (final path in _viewPaths)
      path: createFileHandler('$directory/index.html', url: path),
  };

  return (request) async {
    final response = await (views[request.url.path] ?? files)(request);
    return response.change(
      headers: {
        // Cached, but revalidated every time: no old client runs after an
        // update.
        'cache-control': 'no-cache',
        // dart:io only compresses responses whose length is not announced.
        'content-length': null,
      },
    );
  };
}

/// Starts an HTTP server for [handler] that compresses with gzip.
Future<HttpServer> serveCompressed(
  Handler handler,
  InternetAddress address,
  int port,
) async {
  final server = await shelf_io.serve(
    handler,
    address,
    port,
    poweredByHeader: null,
  );
  return server..autoCompress = true;
}

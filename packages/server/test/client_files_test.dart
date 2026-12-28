import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/api/client_files.dart';

void main() {
  late Directory root;
  late Directory client;
  late Handler handler;

  // Long enough to be worth compressing.
  final script = 'console.log("trustnet");\n' * 100;
  const index = '<!DOCTYPE html><title>TrustNet</title>';

  setUp(() {
    root = Directory.systemTemp.createTempSync('trustnet_client_files');
    client = Directory('${root.path}/web')..createSync();
    File('${client.path}/index.html').writeAsStringSync(index);
    File('${client.path}/main.dart.js').writeAsStringSync(script);
    File('${root.path}/secret.txt').writeAsStringSync('secret');
    handler = clientFilesHandler(client.path);
  });

  tearDown(() => root.deleteSync(recursive: true));

  Future<Response> get(String path, [Map<String, String>? headers]) async =>
      handler(
        Request(
          'GET',
          Uri.parse('http://localhost:4211$path'),
          headers: headers,
        ),
      );

  for (final path in ['/', '/projektion', '/leitstand', '/pruefseite']) {
    test('$path delivers the client page', () async {
      final response = await get(path);

      expect(response.statusCode, 200);
      expect(response.mimeType, 'text/html');
      expect(await response.readAsString(), index);
    });
  }

  test('an unknown path is not found instead of the client page', () async {
    expect((await get('/gibtsnicht')).statusCode, 404);
  });

  test('a path cannot leave the client directory', () async {
    expect((await get('/%2e%2e%2fsecret.txt')).statusCode, 404);
  });

  test('a browser may cache a file but has to ask before using it', () async {
    final first = await get('/main.dart.js');
    final etag = first.headers['etag']!;
    final second = await get('/main.dart.js', {'if-none-match': etag});

    expect(first.headers['cache-control'], 'no-cache');
    expect(second.statusCode, 304);
    expect(second.headers['cache-control'], 'no-cache');
  });

  test('a file changed by an update is delivered anew', () async {
    final etag = (await get('/main.dart.js')).headers['etag']!;
    File('${client.path}/main.dart.js').writeAsStringSync('new client');

    final response = await get('/main.dart.js', {'if-none-match': etag});

    expect(response.statusCode, 200);
    expect(await response.readAsString(), 'new client');
  });

  group('over the network', () {
    late HttpServer server;
    late HttpClient browser;

    setUp(() async {
      server = await serveCompressed(handler, InternetAddress.loopbackIPv4, 0);
      browser = HttpClient()..autoUncompress = false;
    });

    tearDown(() async {
      browser.close(force: true);
      await server.close(force: true);
    });

    Future<HttpClientResponse> fetch([String? etag]) async {
      final request = await browser.get(
        'localhost',
        server.port,
        '/main.dart.js',
      );
      request.headers.set('accept-encoding', 'gzip');
      if (etag != null) request.headers.set('if-none-match', etag);
      return request.close();
    }

    test('a file is compressed for a browser that accepts gzip', () async {
      final response = await fetch();
      final body = await response.expand((chunk) => chunk).toList();

      expect(response.headers.value('content-encoding'), 'gzip');
      expect(utf8.decode(gzip.decode(body)), script);

      final again = await fetch(response.headers.value('etag'));
      expect(again.statusCode, 304);
    });
  });
}

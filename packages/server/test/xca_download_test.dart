import 'dart:io';

import 'package:test/test.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

void main() {
  late Directory downloads;
  late TestServer server;

  setUp(() {
    downloads = Directory.systemTemp.createTempSync('trustnet_downloads');
    server = TestServer(downloadsDir: downloads.path);
  });

  tearDown(() => downloads.deleteSync(recursive: true));

  Future<bool> offered() async =>
      JoinOptionsMapper.fromJson(await server.get(ApiPaths.joinOptions))
          .xcaAvailable;

  test('without a package there is nothing to download', () async {
    File('${downloads.path}/liesmich.txt').writeAsStringSync('nichts');

    expect(await offered(), isFalse);
    expect((await server.send('GET', ApiPaths.xcaDownload)).statusCode, 404);
  });

  test('without the folder there is nothing to download', () async {
    final server = TestServer(downloadsDir: '${downloads.path}/fehlt');

    final options = JoinOptionsMapper.fromJson(
      await server.get(ApiPaths.joinOptions),
    );

    expect(options.xcaAvailable, isFalse);
    expect((await server.send('GET', ApiPaths.xcaDownload)).statusCode, 404);
  });

  test('the first zip file is offered as an attachment', () async {
    File('${downloads.path}/xca-b.zip').writeAsBytesSync([9]);
    File('${downloads.path}/xca-a.ZIP').writeAsBytesSync([1, 2, 3]);

    final response = await server.send('GET', ApiPaths.xcaDownload);

    expect(await offered(), isTrue);
    expect(response.statusCode, 200);
    expect(response.mimeType, 'application/zip');
    expect(response.contentLength, 3);
    expect(
      response.headers['content-disposition'],
      'attachment; filename="xca-a.ZIP"; filename*=UTF-8\'\'xca-a.ZIP',
    );
    expect(await response.read().expand((chunk) => chunk).toList(), [1, 2, 3]);
  });

  test('a file name outside ASCII is encoded', () async {
    File('${downloads.path}/XCA für alle.zip').createSync();

    final response = await server.send('GET', ApiPaths.xcaDownload);

    expect(
      response.headers['content-disposition'],
      'attachment; filename="XCA f_r alle.zip"; '
      "filename*=UTF-8''XCA%20f%C3%BCr%20alle.zip",
    );
  });
}

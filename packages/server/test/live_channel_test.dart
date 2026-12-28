import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:test/test.dart';
import 'package:trustnet_server/api/live_channel.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'support.dart';

void main() {
  test('a message is also sent every 15 seconds', () {
    fakeAsync((async) {
      final server = TestServer();
      final fromBrowser = StreamController<Object?>();
      final toBrowser = StreamController<Object?>();
      var messages = 0;
      toBrowser.stream.listen((_) => messages++);

      followChanges(server.service, fromBrowser.stream, toBrowser.sink);
      async.flushMicrotasks();
      expect(messages, 1);

      async.elapse(const Duration(seconds: 15));
      expect(messages, 2);
      async.elapse(const Duration(seconds: 30));
      expect(messages, 4);

      fromBrowser.close();
      async.elapse(const Duration(minutes: 1));
      expect(messages, 4);
      expect(async.pendingTimers, isEmpty);
    });
  });

  group('over a socket', overASocket);
}

void overASocket() {
  late TestServer server;
  late HttpServer http;
  late WebSocketChannel channel;
  late StreamIterator<Object?> messages;

  setUp(() async {
    server = TestServer();
    http = await shelf_io.serve(
      server.handler,
      InternetAddress.loopbackIPv4,
      0,
    );
    channel = WebSocketChannel.connect(
      Uri.parse('ws://localhost:${http.port}${ApiPaths.live}'),
    );
    await channel.ready;
    messages = StreamIterator(channel.stream);
  });

  tearDown(() async {
    await channel.sink.close();
    await http.close(force: true);
  });

  Future<void> expectMessage() async => expect(await messages.moveNext(), true);

  test('a message follows the connection and each change', () async {
    await expectMessage();

    await server.found('NordCert');
    await expectMessage();

    final console = await server.login();
    await server.act(console.token, GameAction.skipTutorial);
    await expectMessage();

    await server.post(ApiPaths.consoleAddress, {
      'address': addresses.last,
    }, token: console.token);
    await expectMessage();
  });

  test('the channel closes when the server stops', () async {
    await expectMessage();

    await server.service.close();

    expect(await messages.moveNext(), false);
  });
}

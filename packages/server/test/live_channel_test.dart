import 'dart:async';
import 'dart:io';

import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:test/test.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'support.dart';

void main() {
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

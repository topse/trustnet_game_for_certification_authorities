import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/api/api.dart';
import 'package:trustnet_server/application/game_service.dart';
import 'package:trustnet_server/domain/game/authorities.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

const password = 'kennwort';
const addresses = ['http://192.168.1.20:4211', 'http://10.0.0.5:4211'];

/// One of the committed test keys; generating keys would be slow.
PrivateKey fixtureKey(String name) => _keys[name] ??= readPrivateKey(
  File('test/pki/fixtures/key_$name.pem').readAsBytesSync(),
);

final _keys = <String, PrivateKey>{};

/// Root and neighbour companies as a first start at [now] would make them.
Authorities testAuthorities(DateTime now) => createAuthorities(
  rootKey: fixtureKey('root'),
  neighbourKeys: {
    'alpentrust': fixtureKey('other_ca'),
    'hansesign': fixtureKey('second'),
    'rheincert': fixtureKey('other_root'),
  },
  now: now,
  random: Random(3),
);

/// A service with deterministic clock and randomness behind its interface.
class TestServer {
  TestServer({Clock? clock, String downloadsDir = 'gibtsnicht'}) {
    service = GameService(
      clock: clock ?? Clock(() => now),
      random: Random(7),
      authorities: testAuthorities(now),
      password: password,
      addresses: (all: addresses, preselected: addresses.first),
      findAddresses: () async => inNetwork,
    );
    handler = trustnetHandler(
      service: service,
      downloadsDir: downloadsDir,
      client: (request) => Response.ok('client'),
    );
    addTearDown(service.close);
  }

  DateTime now = DateTime.utc(2027, 1, 11, 8);

  /// What the service finds when it looks for addresses again.
  GameAddresses inNetwork = (all: addresses, preselected: addresses.first);

  late final GameService service;
  late final Handler handler;

  Future<Response> send(
    String method,
    String path, {
    String? body,
    String? token,
    Map<String, String> headers = const {},
  }) async => handler(
    Request(
      method,
      Uri.parse('http://localhost:4211$path'),
      body: body,
      headers: {
        ...headers,
        if (token != null) HttpHeaders.authorizationHeader: 'Bearer $token',
      },
    ),
  );

  Future<Response> handlePostBytes(String path, List<int> body) async =>
      handler(
        Request('POST', Uri.parse('http://localhost:4211$path'), body: body),
      );

  /// The body of an answer that has to be successful.
  Future<String> get(String path, {String? token}) async =>
      _ok(await send('GET', path, token: token));

  Future<String> post(String path, Object body, {String? token}) async =>
      _ok(await send('POST', path, body: jsonEncode(body), token: token));

  Future<CompanySession> found(String name) async =>
      CompanySessionMapper.fromJson(
        await post(ApiPaths.companies, {'name': name}),
      );

  Future<CompanySession> join(String joinCode) async =>
      CompanySessionMapper.fromJson(
        await post(ApiPaths.joinCompany, {'joinCode': joinCode}),
      );

  /// The file is passed as its bytes.
  Future<Response> submit(String token, List<int> file) => send(
    'POST',
    ApiPaths.submitCaRequest,
    body: jsonEncode({'content': base64.encode(file)}),
    token: token,
  );

  Future<CompanyView> submitted(String token, List<int> file) async =>
      CompanyViewMapper.fromJson(await _ok(await submit(token, file)));

  Future<CompanyView> confirm(String token, String fingerprint) async =>
      CompanyViewMapper.fromJson(
        await post(ApiPaths.confirmCaImport, {
          'fingerprint': fingerprint,
        }, token: token),
      );

  Future<DirectoryView> directory(String token) async =>
      DirectoryViewMapper.fromJson(await get(ApiPaths.directory, token: token));

  Future<void> leave(String token) =>
      post(ApiPaths.leaveCompany, const {}, token: token);

  Future<CompanyView> company(String token) async =>
      CompanyViewMapper.fromJson(await get(ApiPaths.company, token: token));

  Future<ProjectionView> projection() async =>
      ProjectionViewMapper.fromJson(await get(ApiPaths.projection));

  Future<ConsoleSession> login() async => ConsoleSessionMapper.fromJson(
    await post(ApiPaths.consoleLogin, {'password': password}),
  );

  Future<ConsoleView> act(String token, GameAction action) async =>
      ConsoleViewMapper.fromJson(
        await post(ApiPaths.consoleAction, {
          'action': action.name,
        }, token: token),
      );

  Future<String> _ok(Response response) async {
    final body = await response.readAsString();
    expect(response.statusCode, 200, reason: body);
    return body;
  }
}

/// Expects a refusal with this status and code.
Future<void> expectRefusal(
  Future<Response> answer,
  int status,
  ApiErrorCode code,
) async {
  final response = await answer;
  final body = await response.readAsString();
  expect(response.statusCode, status, reason: body);
  expect(response.mimeType, 'application/json');
  expect(ApiErrorMapper.fromJson(body).code, code);
}

/// A file of the PKI samples (test/pki/fixtures).
List<int> fixture(String name) =>
    File('test/pki/fixtures/$name').readAsBytesSync();

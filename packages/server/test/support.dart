import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/api/api.dart';
import 'package:trustnet_server/application/game_service.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

const password = 'kennwort';
const addresses = ['http://192.168.1.20:4211', 'http://10.0.0.5:4211'];

/// A service with deterministic clock and randomness behind its interface.
class TestServer {
  TestServer({Clock? clock, String downloadsDir = 'gibtsnicht'}) {
    service = GameService(
      clock: clock ?? Clock(() => now),
      random: Random(7),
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

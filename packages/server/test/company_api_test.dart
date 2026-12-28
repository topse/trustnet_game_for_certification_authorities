import 'dart:convert';

import 'package:test/test.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

void main() {
  late TestServer server;

  setUp(() => server = TestServer());

  test('a founded company gets its namespace and a join code', () async {
    final session = await server.found(' Nord Cert ');

    expect(session.view.name, 'Nord Cert');
    expect(session.view.slug, 'nordcert');
    expect(session.view.namespace, 'nordcert.trustnet.game');
    expect(session.view.joinCode, matches(RegExp(r'^\d{6}$')));
    expect(session.view.game, const GameStatus(state: GameState.lobby));
    expect(await server.company(session.token), session.view);
  });

  test('a second device joins with the code and sees the same', () async {
    final first = await server.found('NordCert');

    final second = CompanySessionMapper.fromJson(
      await server.post(ApiPaths.joinCompany, {
        'joinCode': first.view.joinCode,
      }),
    );

    expect(second.token, isNot(first.token));
    expect(await server.company(second.token), first.view);
    expect(await server.company(first.token), first.view);
  });

  test('a company never sees the join code of another one', () async {
    final nord = await server.found('NordCert');
    final sued = await server.found('SüdCert');

    final seen = await server.get(ApiPaths.company, token: nord.token);

    expect(sued.view.joinCode, isNot(nord.view.joinCode));
    expect(seen, isNot(contains(sued.view.joinCode)));
  });

  test('the projection lists the companies without any join code', () async {
    final nord = await server.found('NordCert');

    final body = await server.get(ApiPaths.projection);

    expect(
      ProjectionViewMapper.fromJson(body),
      ProjectionView(
        gameAddress: addresses.first,
        companies: const [CompanySummary(name: 'NordCert', operational: false)],
        game: const GameStatus(state: GameState.lobby),
      ),
    );
    expect(body, isNot(contains(nord.view.joinCode)));
  });

  test('a refused company name answers with its code', () async {
    await server.found('NordCert');

    for (final (name, code) in [
      ('a', ApiErrorCode.companyNameLength),
      ('TrustNet 2', ApiErrorCode.companyNameReserved),
      ('??', ApiErrorCode.companyNameUnusable),
      ('Nord-Cert', ApiErrorCode.companyNameTaken),
    ]) {
      await expectRefusal(
        server.send(
          'POST',
          ApiPaths.companies,
          body: jsonEncode({'name': name}),
        ),
        400,
        code,
      );
    }
  });

  test('an unknown join code is refused', () async {
    await expectRefusal(
      server.send('POST', ApiPaths.joinCompany, body: '{"joinCode":"000000"}'),
      400,
      ApiErrorCode.unknownJoinCode,
    );
  });

  test('an unreadable body is refused', () async {
    const bodies = [
      null,
      'kein JSON',
      '[1]',
      '"name"',
      'null',
      '{}',
      '{"name":null}',
    ];
    for (final body in bodies) {
      for (final path in [
        ApiPaths.companies,
        ApiPaths.joinCompany,
        ApiPaths.consoleLogin,
      ]) {
        await expectRefusal(
          server.send('POST', path, body: body),
          400,
          ApiErrorCode.invalidRequest,
        );
      }
    }
    await expectRefusal(
      server.handlePostBytes(ApiPaths.companies, [0xff, 0xfe, 0x7b]),
      400,
      ApiErrorCode.invalidRequest,
    );
  });

  test('a company view needs a valid token', () async {
    for (final token in [null, 'falsch']) {
      await expectRefusal(
        server.send('GET', ApiPaths.company, token: token),
        401,
        ApiErrorCode.unauthorized,
      );
    }
  });

  test('answers of the interface are never cached', () async {
    for (final path in [ApiPaths.projection, ApiPaths.company]) {
      final response = await server.send('GET', path);
      expect(response.headers['cache-control'], 'no-store');
    }
  });

  test('an unknown interface path is not the client', () async {
    for (final path in ['/api', '/api/', '/api/nichts', '/api/company/x']) {
      final response = await server.send('GET', path);
      expect(response.statusCode, 404, reason: path);
    }
    expect(await server.get('/leitstand'), 'client');
  });
}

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

    final second = await server.join(first.view.joinCode);

    expect(second.token, isNot(first.token));
    expect(second.view.joinCode, first.view.joinCode);
    expect(await server.company(second.token), second.view);
    expect(await server.company(first.token), second.view);
  });

  group('leaving a company', () {
    test('signs only this device out', () async {
      final first = await server.found('NordCert');
      final second = await server.join(first.view.joinCode);

      await server.leave(first.token);

      await expectRefusal(
        server.send('GET', ApiPaths.company, token: first.token),
        401,
        ApiErrorCode.unauthorized,
      );
      expect((await server.company(second.token)).name, 'NordCert');
      expect((await server.projection()).companies, hasLength(1));
    });

    test('as the last device before the first round removes it', () async {
      final session = await server.found('NordCert');

      await server.leave(session.token);

      expect((await server.projection()).companies, isEmpty);
      await expectRefusal(
        server.send(
          'POST',
          ApiPaths.joinCompany,
          body: jsonEncode({'joinCode': session.view.joinCode}),
        ),
        400,
        ApiErrorCode.unknownJoinCode,
      );
      expect((await server.found('NordCert')).view.slug, 'nordcert');
    });

    test('as the last device after the first start keeps it', () async {
      final session = await server.found('NordCert');
      final console = await server.login();
      await server.act(console.token, GameAction.skipTutorial);
      await server.act(console.token, GameAction.startRound);

      await server.leave(session.token);

      expect((await server.projection()).companies, hasLength(1));
      final back = await server.join(session.view.joinCode);
      expect(back.view.name, 'NordCert');
    });

    test('is announced as the end of the company when it is', () async {
      final first = await server.found('NordCert');
      expect(first.view.vanishesOnLeaving, isTrue);

      final second = await server.join(first.view.joinCode);
      expect(second.view.vanishesOnLeaving, isFalse);
      expect((await server.company(first.token)).vanishesOnLeaving, isFalse);

      await server.leave(second.token);
      expect((await server.company(first.token)).vanishesOnLeaving, isTrue);

      final console = await server.login();
      await server.act(console.token, GameAction.openTutorial);
      await server.act(console.token, GameAction.prepareRounds);
      expect((await server.company(first.token)).vanishesOnLeaving, isTrue);

      await server.act(console.token, GameAction.startRound);
      expect((await server.company(first.token)).vanishesOnLeaving, isFalse);
    });

    test('and joining tell the other views', () async {
      final first = await server.found('NordCert');
      var changes = 0;
      final subscription = server.service.changes.listen((_) => changes++);
      addTearDown(subscription.cancel);

      final second = await server.join(first.view.joinCode);
      await pumpEventQueue();
      expect(changes, 1);

      await server.leave(second.token);
      await pumpEventQueue();
      expect(changes, 2);
    });

    test('needs a valid token', () async {
      await expectRefusal(
        server.send('POST', ApiPaths.leaveCompany, token: 'falsch'),
        401,
        ApiErrorCode.unauthorized,
      );
    });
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
        companies: const [
          CompanySummary(
            name: 'NordCert',
            operational: false,
            tutorialPassed: 0,
          ),
        ],
        game: const GameStatus(state: GameState.lobby),
        trust: 100,
        handledCases: 0,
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

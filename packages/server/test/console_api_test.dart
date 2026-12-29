import 'dart:convert';

import 'package:test/test.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

void main() {
  late TestServer server;

  setUp(() => server = TestServer());

  Future<void> refused(
    String method,
    String path,
    Object? body,
    int status,
    ApiErrorCode code, {
    String? token,
  }) => expectRefusal(
    server.send(
      method,
      path,
      body: body == null ? null : jsonEncode(body),
      token: token,
    ),
    status,
    code,
  );

  test('the password opens the console', () async {
    final company = await server.found('NordCert');

    final session = await server.login();

    expect(
      session.view,
      ConsoleView(
        game: GameStatus(state: GameState.lobby),
        possibleActions: [
          GameAction.openTutorial,
          GameAction.skipTutorial,
          GameAction.newGame,
        ],
        gameAddresses: addresses,
        selectedAddress: 'http://192.168.1.20:4211',
        companies: [
          ConsoleCompany(
            name: 'NordCert',
            slug: 'nordcert',
            joinCode: company.view.joinCode,
            deviceCount: 1,
            operational: false,
            tutorialPassed: 0,
            tutorialStep: TutorialStep.database,
            onboardingResettable: false,
            counter: const CounterRecord(
              open: 0,
              expired: 0,
              issued: [],
              refused: [],
            ),
            gate: const GateRecord(open: 0, expired: 0, verdicts: []),
            counterTally: const DeskTally(
              right: 0,
              wrong: 0,
              expired: 0,
              open: 0,
            ),
            gateTally: const DeskTally(right: 0, wrong: 0, expired: 0, open: 0),
            points: 0,
            sinceLastVerdict: null,
            notice: null,
            held: false,
            hints: 0,
            sideTask: null,
          ),
        ],
        trust: 100,
        runningDamage: 0,
        settings: const GameSettings(
          difficulty: Difficulty.normal,
          roundMinutes: 12,
          sideTasks: SideTaskMode.single,
        ),
        settingsChangeable: true,
      ),
    );
    expect(
      ConsoleViewMapper.fromJson(
        await server.get(ApiPaths.console, token: session.token),
      ),
      session.view,
    );
  });

  test('a wrong password is refused', () async {
    await refused(
      'POST',
      ApiPaths.consoleLogin,
      {'password': 'falsch'},
      401,
      ApiErrorCode.wrongPassword,
    );
  });

  test('the console needs its own token', () async {
    final company = await server.found('NordCert');
    for (final token in [null, 'falsch', company.token]) {
      for (final (method, path, body) in [
        ('GET', ApiPaths.console, null),
        ('POST', ApiPaths.consoleAction, {'action': 'skipTutorial'}),
        ('POST', ApiPaths.consoleAttack, {'id': 'K1'}),
        ('POST', ApiPaths.consoleAddress, {'address': addresses.last}),
        ('POST', ApiPaths.consoleRefreshAddresses, null),
        ('POST', ApiPaths.consoleHold, {'slug': 'nordcert', 'held': true}),
        ('GET', ApiPaths.consoleHistory, null),
        (
          'POST',
          ApiPaths.consoleSettings,
          const GameSettings(
            difficulty: Difficulty.hard,
            roundMinutes: 20,
            sideTasks: SideTaskMode.off,
          ).toMap(),
        ),
      ]) {
        await refused(
          method,
          path,
          body,
          401,
          ApiErrorCode.unauthorized,
          token: token,
        );
      }
    }
    expect((await server.projection()).game.state, GameState.lobby);
  });

  test('an action changes what company and projection see', () async {
    final company = await server.found('NordCert');
    final console = await server.login();
    await server.act(console.token, GameAction.skipTutorial);

    final view = await server.act(console.token, GameAction.startRound);
    server.now = server.now.add(const Duration(minutes: 2));

    const running = GameStatus(
      state: GameState.round,
      round: RoundStatus(
        number: 1,
        topic: 'Kette und Vertrauensanker',
        remaining: Duration(minutes: 10),
        untilHalftime: Duration(minutes: 4),
      ),
    );
    expect(view.game.state, GameState.round);
    expect(view.possibleActions.first, GameAction.pauseRound);
    expect((await server.company(company.token)).game, running);
    expect((await server.projection()).game, running);
  });

  test('a held company knows it, and the console too', () async {
    final company = await server.found('NordCert');
    final console = (await server.login()).token;
    Future<ConsoleView> hold(String slug, {required bool held}) async =>
        ConsoleViewMapper.fromJson(
          await server.post(
            ApiPaths.consoleHold,
            HoldCompanyRequest(slug: slug, held: held).toMap(),
            token: console,
          ),
        );

    final slug = company.view.slug;
    expect((await hold(slug, held: true)).companies.single.held, isTrue);
    expect((await server.company(company.token)).held, isTrue);
    expect((await hold(slug, held: false)).companies.single.held, isFalse);
    expect((await server.company(company.token)).held, isFalse);
    await refused(
      'POST',
      ApiPaths.consoleHold,
      {'slug': 'unbekannt', 'held': true},
      400,
      ApiErrorCode.unknownCompany,
      token: console,
    );
  });

  test('a round whose time is up is over for every view', () async {
    final console = await server.login();
    await server.act(console.token, GameAction.skipTutorial);
    await server.act(console.token, GameAction.startRound);

    server.now = server.now.add(const Duration(minutes: 12));

    expect((await server.projection()).game.state, GameState.settlement);
  });

  test('an action the state does not allow is refused', () async {
    final console = await server.login();

    await refused(
      'POST',
      ApiPaths.consoleAction,
      {'action': 'startRound'},
      409,
      ApiErrorCode.actionNotPossible,
      token: console.token,
    );
  });

  test('an unknown action is an unreadable request', () async {
    final console = await server.login();

    await refused(
      'POST',
      ApiPaths.consoleAction,
      {'action': 'winGame'},
      400,
      ApiErrorCode.invalidRequest,
      token: console.token,
    );
  });

  test('the selected address is what the projection shows', () async {
    final console = await server.login();

    final view = ConsoleViewMapper.fromJson(
      await server.post(ApiPaths.consoleAddress, {
        'address': addresses.last,
      }, token: console.token),
    );

    expect(view.selectedAddress, addresses.last);
    expect((await server.projection()).gameAddress, addresses.last);
  });

  Future<ConsoleView> refresh(String token) async => ConsoleViewMapper.fromJson(
    await server.post(ApiPaths.consoleRefreshAddresses, {}, token: token),
  );

  test('looking again keeps a selected address that still exists', () async {
    final console = await server.login();
    await server.post(ApiPaths.consoleAddress, {
      'address': addresses.last,
    }, token: console.token);
    const found = ['http://172.16.0.9:4211', 'http://10.0.0.5:4211'];
    server.inNetwork = (all: found, preselected: found.first);

    final view = await refresh(console.token);

    expect(view.gameAddresses, found);
    expect(view.selectedAddress, addresses.last);
  });

  test('a vanished selection gives way to the preselected address', () async {
    final console = await server.login();
    const found = ['http://172.16.0.9:4211', 'http://172.16.0.10:4211'];
    server.inNetwork = (all: found, preselected: found.last);

    final view = await refresh(console.token);

    expect(view.selectedAddress, found.last);
    expect((await server.projection()).gameAddress, found.last);
  });

  test('an address the server does not have is refused', () async {
    final console = await server.login();

    await refused(
      'POST',
      ApiPaths.consoleAddress,
      {'address': 'http://example.org'},
      400,
      ApiErrorCode.unknownAddress,
      token: console.token,
    );
    expect((await server.projection()).gameAddress, addresses.first);
  });
}

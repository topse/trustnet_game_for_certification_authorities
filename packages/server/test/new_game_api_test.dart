import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

/// The facilitator begins from scratch without restarting the server
/// (Spielregeln §1).
void main() {
  late TestServer server;
  late String console;

  Future<void> open({TestDraws? draws}) async {
    server = TestServer(
      config: const GameConfig(shares: neighboursAtGate),
      sideTaskTypes: const [
        TestTask(SideTaskKind.keyMatch),
        TestTask(SideTaskKind.chainPuzzle),
      ],
      sideTaskDraws: draws,
    );
    console = (await server.login()).token;
  }

  Future<List<GameAction>> possible() async =>
      (await server.console(console)).possibleActions;

  test('it is the last possible action in every state', () async {
    await open();
    for (final next in [
      GameAction.openTutorial,
      GameAction.prepareRounds,
      GameAction.startRound,
      GameAction.pauseRound,
      GameAction.endRound,
      GameAction.endGame,
      null,
    ]) {
      final actions = await possible();
      expect(actions.last, GameAction.newGame);
      expect(actions.where((a) => a == GameAction.newGame), hasLength(1));
      if (next != null) await server.act(console, next);
    }
    expect(await possible(), [GameAction.newGame]);
  });

  test('companies, scores and settlements are gone, the Root, the settings '
      'and the console stay', () async {
    await open();
    await server.act(console, GameAction.openTutorial);
    final nord = await server.onboarded('NordCert');
    await server.act(console, GameAction.prepareRounds);
    const settings = GameSettings(
      difficulty: Difficulty.hard,
      roundMinutes: 20,
      sideTasks: SideTaskMode.off,
    );
    await server.set(console, settings);
    await server.act(console, GameAction.startRound);
    await server.passBriefing(nord);
    server.now = server.now.add(const Duration(minutes: 5));
    await server.act(console, GameAction.endRound);
    expect((await server.projection()).settlement, isNotNull);
    final root = (await server.directory(nord)).root;

    final view = await server.act(console, GameAction.newGame);

    expect(view.game, const GameStatus(state: GameState.lobby));
    expect(view.companies, isEmpty);
    expect(view.settlement, isNull);
    expect(view.trust, 100);
    expect(view.settings, settings);
    final projection = await server.projection();
    expect(projection.companies, isEmpty);
    expect(projection.settlement, isNull);

    await expectRefusal(
      server.send('GET', ApiPaths.company, token: nord),
      401,
      ApiErrorCode.unauthorized,
    );
    final again = await server.found('NordCert');
    expect(again.view.points, 0);
    expect(again.view.onboarding.state, OnboardingState.open);
    expect((await server.directory(again.token)).root, root);
  });

  test('live clients are told', () async {
    await open();
    await server.found('NordCert');
    final told = server.service.changes.first;
    await server.act(console, GameAction.newGame);
    await told;
  });

  test('a running round is left without a trace', () async {
    await open();
    await server.act(console, GameAction.skipTutorial);
    await server.act(console, GameAction.startRound);
    await server.act(console, GameAction.newGame);
    server.now = server.now.add(const Duration(minutes: 30));
    expect((await server.projection()).game.state, GameState.lobby);
  });

  test('the kinds of side tasks drawn before come later', () async {
    final draws = TestDraws();
    await open(draws: draws);
    final titles = <String?>{};
    for (var game = 0; game < 2; game++) {
      await server.act(console, GameAction.skipTutorial);
      await server.act(console, GameAction.startRound);
      titles.add((await server.console(console)).sideTask);
      await server.act(console, GameAction.newGame);
    }
    expect(titles, {'Probe keyMatch', 'Probe chainPuzzle'});
  });
}

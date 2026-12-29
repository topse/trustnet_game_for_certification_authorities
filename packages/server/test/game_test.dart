import 'dart:math';

import 'package:clock/clock.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

void main() {
  late DateTime now;
  late Game game;

  setUp(() {
    now = DateTime.utc(2027, 1, 11, 8);
    game = Game(
      clock: Clock(() => now),
      random: Random(1),
      authorities: testAuthorities(now),
      keys: TestKeys(),
      sideTaskTypes: const [],
      sideTaskDraws: TestDraws(),
    );
  });

  void wait(Duration duration) => now = now.add(duration);

  test('a new game is in the lobby and has no round', () {
    expect(game.status.state, GameState.lobby);
    expect(game.status.round, isNull);
    expect(game.possibleActions, [
      GameAction.openTutorial,
      GameAction.skipTutorial,
    ]);
  });

  void applyAll(List<GameAction> actions) => actions.forEach(game.apply);

  const toReady = [GameAction.skipTutorial];
  const toRound = [...toReady, GameAction.startRound];
  const toSettlement = [...toRound, GameAction.endRound];

  /// The actions leading to each state and what is possible there.
  final states = <String, (List<GameAction>, GameState, List<GameAction>)>{
    'the tutorial': (
      [GameAction.openTutorial],
      GameState.tutorial,
      [GameAction.prepareRounds],
    ),
    'ready': (toReady, GameState.ready, [GameAction.startRound]),
    'ready after the tutorial': (
      [GameAction.openTutorial, GameAction.prepareRounds],
      GameState.ready,
      [GameAction.startRound],
    ),
    'a running round': (
      toRound,
      GameState.round,
      [GameAction.pauseRound, GameAction.extendRound, GameAction.endRound],
    ),
    'a paused round': (
      [...toRound, GameAction.pauseRound],
      GameState.round,
      [GameAction.resumeRound, GameAction.extendRound, GameAction.endRound],
    ),
    'the settlement': (
      toSettlement,
      GameState.settlement,
      [
        GameAction.showNextStep,
        GameAction.startNextRound,
        GameAction.repeatRound,
        GameAction.endGame,
      ],
    ),
    'the end': (
      [...toSettlement, GameAction.endGame],
      GameState.ended,
      <GameAction>[],
    ),
  };

  for (final MapEntry(key: name, value: (actions, state, possible))
      in states.entries) {
    test('$name allows exactly its own actions', () {
      applyAll(actions);

      expect(game.status.state, state);
      expect(game.possibleActions, possible);
      for (final action in GameAction.values) {
        if (possible.contains(action)) continue;
        expect(
          () => game.apply(action),
          throwsA(
            isA<Refusal>().having(
              (r) => r.code,
              'code',
              ApiErrorCode.actionNotPossible,
            ),
          ),
          reason: action.name,
        );
      }
      expect(game.status.state, state);
    });
  }

  test('ready shows the upcoming round without a time', () {
    applyAll(toReady);

    expect(
      game.status.round,
      const RoundStatus(number: 1, topic: 'Kette und Vertrauensanker'),
    );
  });

  test('a round runs for twelve minutes', () {
    applyAll(toRound);
    wait(const Duration(minutes: 5));

    expect(game.status.round!.remaining, const Duration(minutes: 7));
    expect(game.status.round!.paused, isFalse);
  });

  test('a pause stops the time', () {
    applyAll(toRound);
    wait(const Duration(minutes: 5));
    game.apply(GameAction.pauseRound);
    wait(const Duration(hours: 1));

    expect(game.status.round!.remaining, const Duration(minutes: 7));
    expect(game.status.round!.paused, isTrue);

    game.apply(GameAction.resumeRound);
    wait(const Duration(minutes: 1));

    expect(game.status.round!.remaining, const Duration(minutes: 6));
  });

  test('half time moves with an extension and is over once', () {
    applyAll(toRound);
    expect(game.status.round!.untilHalftime, const Duration(minutes: 6));
    wait(const Duration(minutes: 5));
    expect(game.status.round!.untilHalftime, const Duration(minutes: 1));

    game.apply(GameAction.extendRound);
    expect(game.status.round!.untilHalftime, const Duration(minutes: 2));
    game.apply(GameAction.pauseRound);
    wait(const Duration(hours: 1));
    expect(game.status.round!.untilHalftime, const Duration(minutes: 2));
    game.apply(GameAction.resumeRound);
    wait(const Duration(minutes: 2));
    expect(game.advance(), isTrue);
    expect(game.status.round!.untilHalftime, isNull);

    applyAll([GameAction.extendRound, GameAction.extendRound]);
    expect(game.status.round!.untilHalftime, isNull);
  });

  test('every extension adds two minutes, also while paused', () {
    applyAll(toRound);
    game.apply(GameAction.extendRound);
    expect(game.status.round!.remaining, const Duration(minutes: 14));

    applyAll([GameAction.pauseRound, GameAction.extendRound]);
    expect(game.status.round!.remaining, const Duration(minutes: 16));
  });

  test('a round ends by itself when its time is up', () {
    applyAll(toRound);
    wait(const Duration(minutes: 6));
    // Half time.
    expect(game.advance(), isTrue);
    wait(const Duration(minutes: 6) - const Duration(milliseconds: 1));
    expect(game.advance(), isFalse);
    wait(const Duration(milliseconds: 1));

    expect(game.advance(), isTrue);
    expect(game.status.state, GameState.settlement);
    expect(game.status.round!.number, 1);
    expect(game.status.round!.remaining, isNull);
  });

  test('a paused round does not end by itself', () {
    applyAll([...toRound, GameAction.pauseRound]);
    wait(const Duration(hours: 1));

    expect(game.advance(), isFalse);
  });

  test('a repeated round keeps its number and starts over', () {
    applyAll(toSettlement);
    game.apply(GameAction.repeatRound);

    expect(game.status.round!.number, 1);
    expect(game.status.round!.remaining, const Duration(minutes: 12));
  });

  test(
    'the four rounds have their topics and none is proposed after the fourth',
    () {
      applyAll(toRound);
      final topics = [game.status.round!.topic];
      for (var number = 2; number <= 4; number++) {
        applyAll([GameAction.endRound, GameAction.startNextRound]);
        expect(game.status.round!.number, number);
        topics.add(game.status.round!.topic);
      }
      game.apply(GameAction.endRound);

      expect(topics, [
        'Kette und Vertrauensanker',
        'Verwendungszweck und CA-Recht',
        'Namen',
        'Sperrung',
      ]);
      expect(game.proposedRound, isNull);
      expect(game.possibleActions, [
        GameAction.showNextStep,
        GameAction.startNextRound,
        GameAction.repeatRound,
        GameAction.endGame,
      ]);
    },
  );
}

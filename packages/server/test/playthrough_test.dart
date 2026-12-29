import 'package:test/test.dart';
import 'package:trustnet_server/application/restoration.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/domain/sidetasks/blast_radius.dart';
import 'package:trustnet_server/domain/sidetasks/break_in.dart';
import 'package:trustnet_server/domain/sidetasks/find_original.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_type.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_types.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'playthrough.dart';

/// More certificates of pupils' companies than usual, so that there are
/// complaints with few companies.
const _shares = CaseShares(
  counterAttack: 25,
  gateAttack: 30,
  gateStudent: 50,
  gateNeighbour: 20,
);

/// Restoring the whole game after every single step would take minutes.
const _restoredEvery = 97;

void main() {
  _plays('on their own', SideTaskMode.single, sideTaskTypes, (rounds) {
    expect(
      rounds.map((round) => round.sideTask?.state),
      contains(SideTaskState.solved),
    );
  });

  // One round for each of the kinds whose boards are used in no other way.
  _plays(
    'against each other',
    SideTaskMode.duel,
    const [FindOriginal(), BreakIn(), BlastRadius()],
    (rounds) {
      final tasks = [for (final round in rounds) ?round.sideTask];
      expect(
        {for (final task in tasks) task.kind},
        {
          SideTaskKind.findOriginal,
          SideTaskKind.breakIn,
          SideTaskKind.blastRadius,
        },
      );
      expect(
        tasks.map((task) => task.duel?.outcome),
        containsAll([DuelOutcome.won, DuelOutcome.lost]),
      );
      final reports = [for (final task in tasks) ?task.resolution?.breakIn];
      expect(reports, hasLength(4));
      expect(
        reports.map((report) => report.ownAttack?.gotThrough),
        contains(true),
      );
    },
  );
}

/// The side tasks are played in this [mode]; [expectSideTasks] sees the rounds
/// of all companies.
void _plays(
  String how,
  SideTaskMode mode,
  List<SideTaskType> types,
  void Function(List<RoundSettlement> rounds) expectSideTasks,
) {
  test(
    timeout: const Timeout(Duration(minutes: 3)),
    'four companies play a whole game, the side tasks $how, and a server '
    'started again at any point shows the same',
    () async {
      late final Playthrough play;
      var passed = 0;
      var restored = 0;
      final states = <GameState>{};

      Future<void> compare() async {
        final server = play.server;
        final tokens = [
          for (final player in play.players)
            if (player.token.isNotEmpty) player.token,
        ];
        final again = await server.restarted();
        expect(again.restoration, isA<GameRestored>());
        final console = (await again.login()).token;
        final live = await server.console(play.console);
        final round = live.game.round;
        if (live.game.state == GameState.round && !round!.paused) {
          await again.act(console, GameAction.resumeRound);
        }
        states.add(live.game.state);
        restored++;
        expectSameViews(
          await allViews(again, companies: tokens, console: console),
          await allViews(server, companies: tokens, console: play.console),
        );
      }

      play = Playthrough(
        config: GameConfig(
          shares: const LevelShares(
            easy: _shares,
            normal: _shares,
            hard: _shares,
          ),
          sideTasks: SideTaskRules(mode: mode),
        ),
        types: types,
        checkpoint: () async {
          final state = (await play.server.projection()).game.state;
          if (!states.contains(state) || ++passed % _restoredEvery == 0) {
            await compare();
          }
        },
      );
      await play.run();
      await compare();

      expect(states, GameState.values.toSet());
      expect(restored, greaterThan(15));

      // What the game was meant to contain. The other refusals are those of the
      // console's login, the token and the address.
      expect(
        play.refused,
        ApiErrorCode.values.toSet().difference({
          ApiErrorCode.unauthorized,
          ApiErrorCode.wrongPassword,
          ApiErrorCode.unknownAddress,
        }),
      );
      final server = play.server;
      final cases = [
        for (final player in play.players)
          for (final round in (await server.settlements(player.token)).rounds)
            ...round.cases,
      ];
      for (final desk in Desk.values) {
        expect(
          {
            for (final settled in cases)
              if (settled.desk == desk && !settled.briefing) settled.right,
          },
          {true, false},
          reason: desk.name,
        );
      }
      expect(cases.where((settled) => settled.complaint), isNotEmpty);
      expect(
        cases.where((settled) => settled.notice && settled.points > 0),
        isNotEmpty,
      );
      final rounds = [
        for (final player in play.players)
          ...(await server.settlements(player.token)).rounds,
      ];
      expect(rounds.map((round) => round.round).toSet(), {1, 2, 3, 4});
      expect(rounds.where((round) => round.hints != null), isNotEmpty);
      expectSideTasks(rounds);
      final end = await server.company(play.players.first.token);
      expect(end.game.state, GameState.ended);
      expect(end.standings!.ranking, hasLength(4));
    },
  );
}

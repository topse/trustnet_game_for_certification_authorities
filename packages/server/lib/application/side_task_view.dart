import 'package:trustnet_shared/trustnet_shared.dart';

import '../domain/catalog/break_in_texts.dart';
import '../domain/game/game.dart' hide ConnectionCase;
import '../domain/game/side_task.dart' show SideTaskGroup;
import '../domain/pki/pki.dart' show ChainLink;
import '../domain/sidetasks/break_in.dart';
import '../domain/sidetasks/side_task_type.dart';
import 'case_resolution.dart';
import 'certificate_details.dart';

/// The [task] as its company sees it. The solution is only in it once nothing
/// can be handed in any more, and until then nothing tells whether the others
/// in a duel were right (Architektur §8). [remaining] is the time left for an
/// open one.
SideTaskView sideTaskView(SideTask task, {Duration? remaining}) => SideTaskView(
  id: task.id,
  kind: task.type.kind,
  title: task.type.title,
  task: task.instance.task,
  reward: task.reward,
  board: _board(task.instance.board),
  answer: task.answer,
  state: task.state,
  remaining: task.open ? remaining : null,
  resolution: task.open ? null : _resolution(task),
  duel: switch (task.group) {
    null => null,
    final group => _duel(task, group),
  },
);

SideTaskBoard _board(InstanceBoard board) => switch (board) {
  PlainBoard(:final board) => board,
  ChainCards(:final certificate, :final cards) => ChainBoard(
    certificate: certificateDetails(certificate),
    cards: [for (final card in cards) certificateDetails(card)],
  ),
  SignedContents(:final issuer, :final signature, :final contents) =>
    OriginalBoard(
      issuer: issuer.subject.commonName!,
      signature: hex(signature),
      contents: [for (final (:content, checksum: _) in contents) content],
    ),
  AttackChoices(:final target, :final attacks, :final positions) => AttackBoard(
    target: target.name,
    attacks: [
      for (final attack in attacks)
        BreakInAttack(
          name: attack.shortName,
          appearance: attackAppearance(attack),
        ),
    ],
    positions: positions,
  ),
  ForgedConnection(:final attacker, :final connections, :final reasons) =>
    DefenceBoard(
      attacker: attacker?.name,
      connections: [
        for (final connection in connections)
          DefenceConnection(
            target: connection.target,
            chain: [
              for (final certificate in connection.chain)
                certificateDetails(certificate),
            ],
          ),
      ],
      reasons: reasons,
    ),
};

Duel _duel(SideTask task, SideTaskGroup group) {
  final shown = !task.open && task.type is! BreakIn;
  final winner = group.winners.firstOrNull;
  return Duel(
    opponents: [
      for (final company in group.opponentsOf(task.company))
        DuelOpponent(name: company.name, finished: !group.tasks[company]!.open),
    ],
    bonus: group.bonus,
    outcome: !shown
        ? null
        : task.won
        ? DuelOutcome.won
        : winner != null
        ? DuelOutcome.lost
        : group.open
        ? DuelOutcome.undecided
        : DuelOutcome.noWinner,
    winner: shown && !task.won ? winner?.name : null,
  );
}

SideTaskResolution _resolution(SideTask task) {
  final instance = task.instance;
  final board = instance.board;
  final repelled = _repelled(task);
  return SideTaskResolution(
    points: task.points,
    solution: instance.solutionFor(task.answer),
    notes: instance.notes,
    explanation: switch (board) {
      ForgedConnection() => defenceExplanation(
        instance.explanation,
        repelled: repelled,
      ),
      AttackChoices() when task.cutOff => noDefenceText,
      _ => instance.explanation,
    },
    chain: switch (task.chain) {
      null => null,
      // It is flawless.
      final List<ChainLink> chain => chainPicture(
        chain,
        (_) => const [],
        issuedByPupils: false,
      ),
    },
    breakIn: switch (board) {
      ForgedConnection(:final attack, :final forged) => BreakInReport(
        ownAttack: _ownAttack(task),
        attack: attack.shortName,
        repelled: repelled,
        chain: connectionResolution(forged).chain!,
      ),
      _ => null,
    },
  );
}

/// Null while the company defends itself, and if the round has ended first.
bool? _repelled(SideTask defence) => defence.open || defence.cutOff
    ? null
    : defence.state == SideTaskState.solved;

OwnAttack? _ownAttack(SideTask defence) {
  final group = defence.group;
  if (group == null) return null;
  final target = group.targetOf(defence.company);
  final attacked = group.tasks[target]!;
  final repelled = _repelled(attacked);
  return OwnAttack(
    target: target.name,
    attack: (attacked.instance.board as ForgedConnection).attack.shortName,
    gotThrough: repelled == null ? null : !repelled,
  );
}

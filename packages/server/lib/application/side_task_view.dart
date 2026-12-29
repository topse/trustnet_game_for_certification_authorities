import 'package:trustnet_shared/trustnet_shared.dart';

import '../domain/game/side_tasks.dart';
import '../domain/sidetasks/side_task_type.dart';
import 'case_resolution.dart';
import 'certificate_details.dart';

/// The [task] as its company sees it. The solution is only in it once nothing
/// can be handed in any more (Architektur §8). [remaining] is the time left for
/// an open one.
SideTaskView sideTaskView(SideTask task, {Duration? remaining}) => SideTaskView(
  id: task.id,
  kind: task.type.kind,
  title: task.type.title,
  task: task.instance.task,
  reward: task.reward,
  board: switch (task.instance.board) {
    PlainBoard(:final board) => board,
    ChainCards(:final certificate, :final cards) => ChainBoard(
      certificate: certificateDetails(certificate),
      cards: [for (final card in cards) certificateDetails(card)],
    ),
  },
  answer: task.answer,
  state: task.state,
  remaining: task.open ? remaining : null,
  resolution: task.open ? null : _resolution(task),
);

SideTaskResolution _resolution(SideTask task) => SideTaskResolution(
  points: task.points,
  solution: task.instance.solution,
  notes: task.instance.notes,
  explanation: task.instance.explanation,
  chain: switch (task.chain) {
    null => null,
    // It is flawless.
    final chain => chainPicture(chain, (_) => const [], issuedByPupils: false),
  },
);

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../company/company_model.dart';
import 'boards/assembly_board_view.dart';
import 'boards/attack_board_view.dart';
import 'boards/board_parts.dart';
import 'boards/chain_board_view.dart';
import 'boards/defence_board_view.dart';
import 'boards/original_board_view.dart';
import 'boards/rows_boards.dart';
import 'boards/template_board_view.dart';
import 'boards/timeline_board_view.dart';
import 'boards/tree_board_view.dart';
import 'side_task_model.dart';

/// The board of a side task, to work on or, with a resolution, to read.
class SideTaskBoardView extends StatelessWidget {
  const SideTaskBoardView({
    super.key,
    required this.task,
    required this.company,
    this.model,
  });

  final SideTaskView task;
  final CompanyModel company;

  /// Given while the task is worked on.
  final SideTaskModel? model;

  @override
  Widget build(BuildContext context) {
    final working =
        task.state == SideTaskState.open && !(model?.launched ?? false)
        ? model
        : null;
    final answer = working?.answer ?? task.answer;
    final ChooseRow? onChoose = working?.choose;
    return switch (task.board) {
      final ChoiceBoard board when task.kind == SideTaskKind.certAssembly =>
        AssemblyBoardView(
          task: task,
          board: board,
          answer: answer,
          onChoose: onChoose,
        ),
      final ChoiceBoard board => ChoiceBoardView(
        task: task,
        board: board,
        answer: answer,
        onChoose: onChoose,
      ),
      final ChainBoard board => ChainBoardView(
        task: task,
        board: board,
        answer: answer,
        onChoose: onChoose,
        company: company,
        model: working,
      ),
      final TemplateBoard board => TemplateBoardView(
        task: task,
        board: board,
        answer: answer,
        onChoose: onChoose,
      ),
      final NamesBoard board => NamesBoardView(
        task: task,
        board: board,
        answer: answer,
        onChoose: onChoose,
      ),
      final TimelineBoard board => TimelineBoardView(
        task: task,
        board: board,
        answer: answer,
        onChoose: onChoose,
      ),
      final OriginalBoard board => OriginalBoardView(
        task: task,
        board: board,
        answer: answer,
        onChoose: onChoose,
        checksums: model?.checksums ?? const {},
        model: working,
      ),
      final TreeBoard board => TreeBoardView(
        task: task,
        board: board,
        answer: answer,
        onChoose: onChoose,
      ),
      final AttackBoard board => AttackBoardView(
        board: board,
        answer: answer,
        onChoose: onChoose,
      ),
      final DefenceBoard board => DefenceBoardView(
        task: task,
        board: board,
        answer: answer,
        onChoose: onChoose,
        company: company,
        model: working,
      ),
    };
  }
}

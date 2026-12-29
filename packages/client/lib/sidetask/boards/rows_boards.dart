import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../side_task_texts.dart';
import 'board_parts.dart';

/// Rows of text that get one of the same options each.
class ChoiceBoardView extends StatelessWidget {
  const ChoiceBoardView({
    super.key,
    required this.task,
    required this.board,
    required this.answer,
    required this.onChoose,
  });

  final SideTaskView task;
  final ChoiceBoard board;
  final List<int?> answer;
  final ChooseRow? onChoose;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 2,
    children: [
      for (final (row, text) in board.rows.indexed)
        ChoiceRow(
          task: task,
          row: row,
          chosen: answer[row],
          options: board.options,
          onChoose: onChoose,
          label: Text(text),
          spokenLabel: text,
        ),
    ],
  );
}

/// Pairs of a name in a certificate and a target.
class NamesBoardView extends StatelessWidget {
  const NamesBoardView({
    super.key,
    required this.task,
    required this.board,
    required this.answer,
    required this.onChoose,
  });

  final SideTaskView task;
  final NamesBoard board;
  final List<int?> answer;
  final ChooseRow? onChoose;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      for (final (row, pair) in board.pairs.indexed)
        ChoiceRow(
          task: task,
          row: row,
          chosen: answer[row],
          options: SideTaskTexts.nameChoices,
          onChoose: onChoose,
          label: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BreakableText(
                SideTaskTexts.certificateName(pair.certificateName),
              ),
              BreakableText(SideTaskTexts.target(pair.target)),
            ],
          ),
          spokenLabel: '${pair.certificateName}, ${pair.target}',
        ),
    ],
  );
}

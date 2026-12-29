import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../theme/theme.dart';
import '../side_task_texts.dart';
import 'board_parts.dart';

/// The order and the switches of a certificate template, by group.
class TemplateBoardView extends StatelessWidget {
  const TemplateBoardView({
    super.key,
    required this.task,
    required this.board,
    required this.answer,
    required this.onChoose,
  });

  final SideTaskView task;
  final TemplateBoard board;
  final List<int?> answer;
  final ChooseRow? onChoose;

  static const _on = 1;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      PaperSheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [const Heading(SideTaskTexts.order), Text(board.order)],
        ),
      ),
      for (final group in TemplateGroup.values)
        if (board.switches.any((s) => s.group == group)) ...[
          Heading(SideTaskTexts.group(group)),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (row, item) in board.switches.indexed)
                if (item.group == group) _switch(row, item),
            ],
          ),
        ],
    ],
  );

  Widget _switch(int row, TemplateSwitch item) {
    final on = answer[row] == _on;
    final ca = item.group == TemplateGroup.ca;
    final text = SideTaskTexts.switched(item.label, ca: ca, on: on);
    return WrongFrame(
      wrong: rowIsWrong(task, row),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          if (onChoose case final onChoose?)
            AppButton.secondary(
              label: text,
              icon: on ? Icons.check_box : Icons.check_box_outline_blank,
              selected: on,
              onPressed: () => onChoose(row, on ? 0 : _on),
            )
          else
            Text(text),
          RowResolution(
            task: task,
            row: row,
            choice: (choice) =>
                SideTaskTexts.switched(item.label, ca: ca, on: choice == _on),
          ),
        ],
      ),
    );
  }
}

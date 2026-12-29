import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../theme/theme.dart';
import '../side_task_texts.dart';
import 'board_parts.dart';
import 'card_focus.dart';

/// Cards, one per row of the board, to be put into compartments, one per
/// option: by dragging, or by clicking a card and then a compartment.
class AssemblyBoardView extends WatchingWidget {
  const AssemblyBoardView({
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
  Widget build(BuildContext context) {
    final selection = createOnce(
      () => ValueNotifier<int?>(null),
      dispose: (notifier) => notifier.dispose(),
    );
    final selected = watch(selection).value;
    final focus = createOnce(
      () => CardFocus(board.rows.length),
      dispose: (focus) => focus.dispose(),
    );
    void put(int row, int? compartment) {
      selection.value = null;
      // Back on the pile, the card itself is the next to be placed.
      if (compartment == null) {
        focus.moveTo(row);
      } else {
        focus.moveToNext(row, unassigned: (other) => answer[other] == null);
      }
      if (answer[row] != compartment) onChoose?.call(row, compartment);
    }

    Widget card(int row) {
      final text = board.rows[row];
      if (onChoose == null) {
        return WrongFrame(
          wrong: rowIsWrong(task, row),
          child: PaperSheet(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(text),
                RowResolution(
                  task: task,
                  row: row,
                  choice: (i) => board.options[i],
                ),
              ],
            ),
          ),
        );
      }
      final button = AppButton.secondary(
        label: text,
        icon: row == selected ? Icons.check : Icons.drag_indicator,
        selected: row == selected,
        focusNode: focus[row],
        onPressed: () => selection.value = row == selected ? null : row,
      );
      return Draggable<int>(
        key: ValueKey(row),
        data: row,
        feedback: Material(child: Text(text)),
        child: button,
      );
    }

    Widget compartment(int? option) {
      final rows = [
        for (var row = 0; row < board.rows.length; row++)
          if (answer[row] == option) row,
      ];
      final title = option == null
          ? SideTaskTexts.unassigned
          : board.options[option];
      Widget content(bool hovered) => Bevel(
        edge: AppEdge.sunken,
        color: hovered ? Palette.paper : Palette.surface,
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Heading(title),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final row in rows) card(row)],
            ),
            if (rows.isEmpty) const Text(SideTaskTexts.nothingHere),
            if (onChoose != null && selected != null)
              if (answer[selected] != option)
                AppButton.secondary(
                  label: option == null
                      ? SideTaskTexts.putBack
                      : SideTaskTexts.putInto(title),
                  onPressed: () => put(selected, option),
                ),
          ],
        ),
      );
      if (onChoose == null) return content(false);
      return DragTarget<int>(
        onAcceptWithDetails: (details) => put(details.data, option),
        builder: (context, candidates, _) => content(candidates.isNotEmpty),
      );
    }

    final unassigned = answer.contains(null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (onChoose != null) const Text(SideTaskTexts.chooseCardFirst),
        // Also where a card can be taken back to.
        if (onChoose != null || unassigned) compartment(null),
        SideBySide(
          children: [
            for (var option = 0; option < board.options.length; option++)
              compartment(option),
          ],
        ),
      ],
    );
  }
}

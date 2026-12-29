import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../theme/theme.dart';
import '../side_task_texts.dart';
import 'choice_menu.dart';

/// Enters a choice for a row; null where the board is only to be read.
typedef ChooseRow = void Function(int row, int? choice);

/// A host name that may wrap after a dot; what is read aloud stays the name.
class BreakableText extends StatelessWidget {
  const BreakableText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      Text(text.replaceAll('.', '.\u200B'), semanticsLabel: text, style: style);
}

/// What the resolution says about one row; nothing while the task is open.
class RowResolution extends StatelessWidget {
  const RowResolution({
    super.key,
    required this.task,
    required this.row,
    required this.choice,
  });

  final SideTaskView task;
  final int row;

  /// The words of a choice.
  final String Function(int choice) choice;

  @override
  Widget build(BuildContext context) {
    final resolution = task.resolution;
    if (resolution == null) return const SizedBox.shrink();
    final right = resolution.solution[row];
    // What was not worked on is not marked as wrong.
    final marked = task.state != SideTaskState.notWorked && right != null;
    final wrong = marked && resolution.wrong(task.answer, row);
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (marked)
          if (wrong)
            const Stamp.wrong(SideTaskTexts.wrong)
          else
            const Stamp.right(SideTaskTexts.right),
        if (right != null && (wrong || !marked))
          Text(SideTaskTexts.rightChoice(choice(right))),
        if (resolution.notes[row] case final note?) Text(note),
      ],
    );
  }
}

/// Whether the resolution marks this row as wrong.
bool rowIsWrong(SideTaskView task, int row) =>
    task.state != SideTaskState.notWorked &&
    (task.resolution?.wrong(task.answer, row) ?? false);

/// One row that gets one of a few choices, in one line where there is room.
/// With two choices both stand there, with more a menu.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.task,
    required this.row,
    required this.chosen,
    required this.options,
    required this.onChoose,
    required this.label,
    required this.spokenLabel,
  });

  final SideTaskView task;
  final int row;
  final int? chosen;
  final List<String> options;
  final ChooseRow? onChoose;
  final Widget label;

  /// Names the row where a choice is read aloud on its own.
  final String spokenLabel;

  @override
  Widget build(BuildContext context) {
    final onChoose = this.onChoose;
    return WrongFrame(
      wrong: rowIsWrong(task, row),
      child: Bevel(
        edge: AppEdge.flat,
        color: Palette.paper,
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            _LabelAndChoice(
              label: DefaultTextStyle.merge(
                style: const TextStyle(fontWeight: FontWeight.w700),
                child: label,
              ),
              choice: onChoose == null
                  ? Text(
                      SideTaskTexts.ownAnswer(switch (chosen) {
                        final chosen? => options[chosen],
                        null => null,
                      }),
                    )
                  : options.length > 2
                  ? ChoiceMenu(
                      key: ValueKey('choice $row'),
                      options: options,
                      chosen: chosen,
                      spokenLabel: spokenLabel,
                      onChoose: (index) => onChoose(row, index),
                    )
                  : Wrap(
                      key: ValueKey('choice $row'),
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final (index, option) in options.indexed)
                          AppButton.secondary(
                            label: option,
                            semanticLabel: '$spokenLabel: $option',
                            icon: index == chosen ? Icons.check : null,
                            selected: index == chosen,
                            onPressed: () =>
                                onChoose(row, index == chosen ? null : index),
                          ),
                      ],
                    ),
            ),
            if (task.resolution != null)
              RowResolution(task: task, row: row, choice: (i) => options[i]),
          ],
        ),
      ),
    );
  }
}

/// The choices stand at the right edge in every row, or below the label in
/// every row; decided by the room, not by the length of the label.
class _LabelAndChoice extends StatelessWidget {
  const _LabelAndChoice({required this.label, required this.choice});

  final Widget label;
  final Widget choice;

  static const _leastWidth = 560.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      return constraints.maxWidth >= _leastWidth * scale
          ? Row(
              spacing: 12,
              children: [
                Expanded(child: label),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.6,
                  ),
                  child: choice,
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [label, choice],
            );
    },
  );
}

/// Puts its children side by side where there is room, else one below the
/// other.
class SideBySide extends StatelessWidget {
  const SideBySide({super.key, required this.children, this.leastWidth = 180});

  final List<Widget> children;

  /// The least a child needs at normal text size.
  final double leastWidth;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final fitting =
          (constraints.maxWidth + _gap) ~/ (leastWidth * scale + _gap);
      final columns = fitting.clamp(
        1,
        math.min(3, math.max(1, children.length)),
      );
      final width = (constraints.maxWidth - (columns - 1) * _gap) / columns;
      return Wrap(
        spacing: _gap,
        runSpacing: _gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

/// A card that is chosen or marked by click or keyboard; [icon] says which, so
/// that colour and edge are not all that show it.
class SelectableCard extends StatelessWidget {
  const SelectableCard({
    super.key,
    required this.selected,
    required this.icon,
    required this.onPressed,
    required this.child,
  });

  final bool selected;
  final IconData icon;

  /// Null where the board is only to be read.
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    selected: selected,
    builder: (context, {required hovered, required pressed}) => Bevel(
      edge: selected || pressed
          ? AppEdge.sunken
          : onPressed == null
          ? AppEdge.flat
          : AppEdge.raised,
      color: hovered
          ? Palette.edgeLight
          : selected
          ? Palette.paper
          : Palette.surface,
      padding: const EdgeInsets.all(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Icon(icon),
          Expanded(child: child),
        ],
      ),
    ),
  );
}

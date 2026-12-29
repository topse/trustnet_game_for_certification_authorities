import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../company/company_texts.dart';
import '../../company/desk/workbench_parts.dart';
import '../../theme/theme.dart';
import '../../widgets/copyable_area.dart';
import '../side_task_model.dart';
import '../side_task_texts.dart';
import 'board_parts.dart';

/// A signature and three contents, of which one was signed. The checksums are
/// shown side by side; which of them match is for the player to see.
class OriginalBoardView extends StatelessWidget {
  const OriginalBoardView({
    super.key,
    required this.task,
    required this.board,
    required this.answer,
    required this.onChoose,
    required this.checksums,
    this.model,
  });

  final SideTaskView task;
  final OriginalBoard board;
  final List<int?> answer;
  final ChooseRow? onChoose;

  /// Those computed on this device, null being that of the signature.
  final Map<int?, String> checksums;

  /// Computes them; null where the board is only to be read.
  final SideTaskModel? model;

  /// The least a content needs to stand beside the others.
  static const _leastWidth = 200.0;
  static const _gap = 8.0;

  /// What frames and sheets take from a column, and what four groups of a
  /// checksum need beside each other.
  static const _framing = 80.0;
  static const _fourGroups = 190.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      final count = board.contents.length;
      final gaps = (count - 1) * _gap;
      // All side by side or all below each other, so that they can be
      // compared.
      final wide = constraints.maxWidth >= count * _leastWidth * scale + gaps;
      final column = wide
          ? (constraints.maxWidth - gaps) / count
          : constraints.maxWidth;
      // The same for every checksum, the one of the signature too.
      final groupsInLine = column - _framing >= _fourGroups * scale ? 4 : 2;
      final contents = [
        for (final (index, content) in board.contents.indexed)
          _Content(
            task: task,
            index: index,
            content: content,
            chosen: answer[0] == index,
            onChoose: onChoose,
            checksum: checksums[index],
            groupsInLine: groupsInLine,
            model: model,
          ),
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          WorkbenchBox(
            title: SideTaskTexts.signatureTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                ValueField(value: board.signature),
                Text(SideTaskTexts.keyOf(board.issuer)),
                _Checksum(
                  content: null,
                  label: SideTaskTexts.openSignature,
                  spokenLabel: SideTaskTexts.openSignature,
                  title: SideTaskTexts.fromSignature,
                  checksum: checksums[null],
                  groupsInLine: groupsInLine,
                  model: model,
                ),
              ],
            ),
          ),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _gap,
              children: [
                for (final content in contents) Expanded(child: content),
              ],
            )
          else
            ...contents,
          if (task.resolution case final resolution?)
            if (resolution.notes[0] case final note?) Text(note),
          if (model?.checkFailure case final failure?)
            InlineMessage.error(CompanyTexts.failure(failure)),
        ],
      );
    },
  );
}

class _Content extends StatelessWidget {
  const _Content({
    required this.task,
    required this.index,
    required this.content,
    required this.chosen,
    required this.onChoose,
    required this.checksum,
    required this.groupsInLine,
    required this.model,
  });

  final int groupsInLine;
  final SideTaskView task;
  final int index;
  final SignedContent content;
  final bool chosen;
  final ChooseRow? onChoose;
  final String? checksum;
  final SideTaskModel? model;

  @override
  Widget build(BuildContext context) {
    final signed = task.resolution?.solution[0] == index;
    final wrong = chosen && rowIsWrong(task, 0);
    final name = SideTaskTexts.content(index);
    return WrongFrame(
      wrong: wrong,
      child: WorkbenchBox(
        title: name,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            CopyableArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  for (final field in content.fields)
                    Text('${field.label}: ${field.value}'),
                ],
              ),
            ),
            _Checksum(
              content: index,
              label: SideTaskTexts.computeChecksum,
              spokenLabel: '${SideTaskTexts.computeChecksum}: $name',
              title: SideTaskTexts.checksum,
              checksum: checksum,
              groupsInLine: groupsInLine,
              model: model,
            ),
            if (onChoose case final onChoose?)
              AppButton.secondary(
                label: SideTaskTexts.signedContent,
                semanticLabel: '${SideTaskTexts.signedContent}: $name',
                icon: chosen ? Icons.check : null,
                selected: chosen,
                onPressed: () => onChoose(0, chosen ? null : index),
              )
            else if (chosen)
              Text(SideTaskTexts.ownAnswer(name)),
            if (signed) ...[
              const Stamp.right(SideTaskTexts.right),
              const Text(SideTaskTexts.signedContent),
            ],
            if (wrong) const Stamp.wrong(SideTaskTexts.wrong),
          ],
        ),
      ),
    );
  }
}

/// The button that computes a checksum and, once it has, the value. All values
/// are set alike, in groups of four, so that equal ones look alike.
class _Checksum extends StatelessWidget {
  const _Checksum({
    required this.content,
    required this.label,
    required this.spokenLabel,
    required this.title,
    required this.checksum,
    required this.groupsInLine,
    required this.model,
  });

  final int groupsInLine;
  final int? content;
  final String label;
  final String spokenLabel;
  final String title;
  final String? checksum;
  final SideTaskModel? model;

  static const _group = 4;

  String _grouped(String value) {
    final groups = [
      for (var i = 0; i < value.length; i += _group)
        value.substring(i, (i + _group).clamp(0, value.length)),
    ];
    return [
      for (var i = 0; i < groups.length; i += groupsInLine)
        groups.skip(i).take(groupsInLine).join(' '),
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final checksum = this.checksum;
    final model = this.model;
    if (checksum != null) {
      return Semantics(
        container: true,
        liveRegion: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title),
            CopyableArea(
              child: ScreenField(
                child: Text(_grouped(checksum), semanticsLabel: checksum),
              ),
            ),
          ],
        ),
      );
    }
    if (model == null) return const SizedBox.shrink();
    final computing = model.computing(content);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        AppButton.secondary(
          label: label,
          semanticLabel: spokenLabel,
          onPressed: computing ? null : () => model.computeChecksum(content),
        ),
        if (computing) const Text(SideTaskTexts.computing),
      ],
    );
  }
}

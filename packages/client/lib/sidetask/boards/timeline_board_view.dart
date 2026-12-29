import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../theme/theme.dart';
import '../side_task_texts.dart';
import 'board_parts.dart';

/// A time line with the events and the numbered connection attempts, and the
/// answers for each attempt below it.
class TimelineBoardView extends StatelessWidget {
  const TimelineBoardView({
    super.key,
    required this.task,
    required this.board,
    required this.answer,
    required this.onChoose,
  });

  final SideTaskView task;
  final TimelineBoard board;
  final List<int?> answer;
  final ChooseRow? onChoose;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 2,
    children: [
      const Heading(SideTaskTexts.timeline),
      PaperSheet(child: _TimeLine(board)),
      for (final (row, at) in board.attempts.indexed)
        ChoiceRow(
          task: task,
          row: row,
          chosen: answer[row],
          options: board.options,
          onChoose: onChoose,
          label: Text(SideTaskTexts.attemptAt(row + 1, at)),
          spokenLabel: SideTaskTexts.attempt(row + 1),
        ),
    ],
  );
}

/// Drawn downwards, so that it fits a narrow window: the gaps grow with the
/// time between.
class _TimeLine extends StatelessWidget {
  const _TimeLine(this.board);

  final TimelineBoard board;

  static const _perMinute = 1.5;
  static const _leastGap = 4.0;
  static const _mostGap = 24.0;

  @override
  Widget build(BuildContext context) {
    final entries = [
      for (final event in board.events)
        (at: event.time, text: event.text, event: true),
      for (final (index, at) in board.attempts.indexed)
        (at: at, text: SideTaskTexts.attempt(index + 1), event: false),
    ]..sort((a, b) => a.at.compareTo(b.at));
    final bold = AppText.of(context).data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, entry) in entries.indexed) ...[
          if (index > 0)
            SizedBox(
              height: min(
                _mostGap,
                max(
                  _leastGap,
                  (entry.at - entries[index - 1].at).inMinutes * _perMinute,
                ),
              ),
              child: const CustomPaint(painter: _Rail()),
            ),
          MergeSemantics(
            child: Row(
              spacing: 8,
              children: [
                SizedBox(
                  width: _Rail.width,
                  height: 16,
                  child: CustomPaint(painter: _Rail(event: entry.event)),
                ),
                Expanded(
                  child: Text(
                    '${SideTaskTexts.time(entry.at)} · ${entry.text}',
                    style: entry.event ? bold : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The line, with a filled square for an event and a ring for an attempt.
class _Rail extends CustomPainter {
  const _Rail({this.event});

  /// Null between the entries, where only the line runs.
  final bool? event;

  static const width = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Palette.ink
      ..strokeWidth = 2 * AppEdge.width;
    const x = width / 2;
    canvas.drawLine(const Offset(x, 0), Offset(x, size.height), paint);
    final event = this.event;
    if (event == null) return;
    final centre = Offset(x, size.height / 2);
    if (event) {
      canvas.drawRect(Rect.fromCircle(center: centre, radius: 7), paint);
      return;
    }
    canvas
      ..drawCircle(centre, 6, Paint()..color = Palette.paper)
      ..drawCircle(centre, 6, paint..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(_Rail old) => old.event != event;
}

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../theme/theme.dart';
import '../../widgets/copyable_area.dart';
import '../side_task_texts.dart';
import 'board_parts.dart';

/// The tree of certificates as a drawing, in which every node is marked or
/// unmarked. The branches of the root stand side by side where there is room,
/// else the tree is drawn as an outline.
class TreeBoardView extends StatelessWidget {
  const TreeBoardView({
    super.key,
    required this.task,
    required this.board,
    required this.answer,
    required this.onChoose,
  });

  final SideTaskView task;
  final TreeBoard board;
  final List<int?> answer;
  final ChooseRow? onChoose;

  static const _marked = 1;
  static const _leastBranchWidth = 250.0;
  static const _gap = 12.0;

  List<int> _childrenOf(int parent) => [
    for (final (index, node) in board.nodes.indexed)
      if (node.parent == parent) index,
  ];

  @override
  Widget build(BuildContext context) {
    final branches = _childrenOf(0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        PaperSheet(
          child: CopyableArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Heading(SideTaskTexts.incident),
                Text(board.incident),
              ],
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final count = branches.length;
            final wide =
                count > 1 &&
                constraints.maxWidth >=
                    count * _leastBranchWidth * scale + (count - 1) * _gap;
            if (!wide) return _Branch(view: this, index: 0);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: SizedBox(
                    width: _leastBranchWidth * scale,
                    child: _Node(view: this, row: 0),
                  ),
                ),
                CustomPaint(
                  size: const Size.fromHeight(24),
                  painter: _ForkPainter(count, _gap),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _gap,
                  children: [
                    for (final branch in branches)
                      Expanded(
                        child: _Branch(view: this, index: branch),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// A node with all below it, indented and joined by lines.
class _Branch extends StatelessWidget {
  const _Branch({required this.view, required this.index});

  final TreeBoardView view;
  final int index;

  @override
  Widget build(BuildContext context) {
    final children = view._childrenOf(index);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Node(view: view, row: index),
        for (final child in children)
          CustomPaint(
            painter: _ElbowPainter(last: child == children.last),
            child: Padding(
              padding: const EdgeInsets.only(
                left: _ElbowPainter.indent,
                top: 6,
              ),
              child: _Branch(view: view, index: child),
            ),
          ),
      ],
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.view, required this.row});

  final TreeBoardView view;
  final int row;

  @override
  Widget build(BuildContext context) {
    final task = view.task;
    final onChoose = view.onChoose;
    final resolution = task.resolution;
    final right = resolution?.solution[row];
    final wrong = rowIsWrong(task, row);
    // What was not worked on shows the solution itself.
    final shown = task.state == SideTaskState.notWorked && right != null
        ? right
        : view.answer[row] ?? 0;
    final marked = shown == TreeBoardView._marked;
    return WrongFrame(
      wrong: wrong,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          SelectableCard(
            key: ValueKey('node $row'),
            selected: marked,
            icon: marked ? Icons.gpp_bad : Icons.verified_user,
            onPressed: onChoose == null
                ? null
                : () => onChoose(row, marked ? 0 : TreeBoardView._marked),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BreakableText(
                  view.board.nodes[row].name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(SideTaskTexts.trustStates[shown]),
              ],
            ),
          ),
          if (wrong && right != null)
            Text(
              '${SideTaskTexts.wrong}. '
              '${SideTaskTexts.rightChoice(SideTaskTexts.trustStates[right])}',
            ),
          if (resolution?.notes[row] case final note?) Text(note),
        ],
      ),
    );
  }
}

Paint get _line => Paint()
  ..color = Palette.ink
  ..strokeWidth = 2 * AppEdge.width;

/// The line from a parent down to one of its children.
class _ElbowPainter extends CustomPainter {
  const _ElbowPainter({required this.last});

  final bool last;

  static const indent = 28.0;

  /// Where it turns towards the child, about the middle of its card.
  static const _turn = 32.0;

  @override
  void paint(Canvas canvas, Size size) {
    const x = indent / 2;
    canvas
      ..drawLine(
        const Offset(x, 0),
        Offset(x, last ? _turn : size.height),
        _line,
      )
      ..drawLine(const Offset(x, _turn), const Offset(indent, _turn), _line);
  }

  @override
  bool shouldRepaint(_ElbowPainter old) => old.last != last;
}

/// The lines from the root to the branches standing side by side.
class _ForkPainter extends CustomPainter {
  const _ForkPainter(this.count, this.gap);

  final int count;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final width = (size.width - (count - 1) * gap) / count;
    double centre(int column) => column * (width + gap) + width / 2;
    final middle = size.height / 2;
    canvas
      ..drawLine(
        Offset(size.width / 2, 0),
        Offset(size.width / 2, middle),
        _line,
      )
      ..drawLine(
        Offset(centre(0), middle),
        Offset(centre(count - 1), middle),
        _line,
      );
    for (var column = 0; column < count; column++) {
      canvas.drawLine(
        Offset(centre(column), middle),
        Offset(centre(column), size.height),
        _line,
      );
    }
  }

  @override
  bool shouldRepaint(_ForkPainter old) => old.count != count || old.gap != gap;
}

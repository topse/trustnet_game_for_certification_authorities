import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../theme/theme.dart';
import '../side_task_texts.dart';
import 'board_parts.dart';

/// The first part of a break-in: an attack and the request it hides in.
class AttackBoardView extends StatelessWidget {
  const AttackBoardView({
    super.key,
    required this.board,
    required this.answer,
    required this.onChoose,
  });

  final AttackBoard board;
  final List<int?> answer;
  final ChooseRow? onChoose;

  static const _leastWidth = 280.0;
  static const _leastPositionWidth = 160.0;

  @override
  Widget build(BuildContext context) {
    final onChoose = this.onChoose;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Heading(SideTaskTexts.attackTarget(board.target)),
        const Heading(SideTaskTexts.attacks),
        SideBySide(
          leastWidth: _leastWidth,
          children: [
            for (final (index, attack) in board.attacks.indexed)
              SelectableCard(
                selected: answer[0] == index,
                icon: answer[0] == index
                    ? Icons.check
                    : Icons.radio_button_unchecked,
                onPressed: onChoose == null ? null : () => onChoose(0, index),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attack.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(attack.appearance),
                  ],
                ),
              ),
          ],
        ),
        const Heading(SideTaskTexts.hideWhere),
        // Cards and not buttons: once the attack is started, the choice has
        // to stay marked.
        SideBySide(
          leastWidth: _leastPositionWidth,
          children: [
            for (var position = 0; position < board.positions; position++)
              SelectableCard(
                selected: answer[1] == position,
                icon: answer[1] == position
                    ? Icons.check
                    : Icons.radio_button_unchecked,
                onPressed: onChoose == null
                    ? null
                    : () => onChoose(1, position),
                child: Text(SideTaskTexts.position(position)),
              ),
          ],
        ),
      ],
    );
  }
}

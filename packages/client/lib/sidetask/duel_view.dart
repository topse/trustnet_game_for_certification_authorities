import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'side_task_texts.dart';

/// Against whom, and how far the others are (Bildschirme.md §2.18).
class DuelStanding extends StatelessWidget {
  const DuelStanding({super.key, required this.duel, required this.choosing});

  final Duel duel;

  /// In the first part of a break-in.
  final bool choosing;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          SideTaskTexts.duelAgainst(duel.opponentNames),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        for (final opponent in duel.opponents)
          Text(
            SideTaskTexts.opponentState(
              opponent.name,
              finished: opponent.finished,
              choosing: choosing,
            ),
          ),
      ],
    ),
  );
}

extension DuelWords on Duel {
  List<String> get opponentNames => [
    for (final opponent in opponents) opponent.name,
  ];
}

extension DuelOfTask on SideTaskView {
  /// How the duel went, with the bonus if it was won; null while that is not
  /// said. A break-in says it with what became of the own attack.
  String? get duelResult {
    final duel = this.duel;
    if (duel == null) return null;
    final outcome =
        duel.outcome ??
        (resolution?.breakIn?.ownAttack?.gotThrough ?? false
            ? DuelOutcome.won
            : null);
    if (outcome == null) return null;
    return SideTaskTexts.duelResult(outcome, duel.bonus, duel.winner);
  }
}

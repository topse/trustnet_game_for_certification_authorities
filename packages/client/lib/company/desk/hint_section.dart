import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../theme/theme.dart';
import '../../widgets/copyable_area.dart';
import '../company_texts.dart';
import 'desk_model.dart';
import 'desk_texts.dart';

/// The hints bought on a case and the way to the next level
/// (Spielregeln.md §6.4).
class HintSection extends StatelessWidget {
  const HintSection({
    super.key,
    required this.desk,
    required this.id,
    required this.hints,
  });

  final DeskModel desk;

  /// Of the case or the urgent notice.
  final String id;
  final Hints hints;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      if (hints.texts.isNotEmpty)
        PaperSheet(
          child: CopyableArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                const Heading(DeskTexts.hint),
                for (final (index, text) in hints.texts.indexed)
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: Text(DeskTexts.hintText(index + 1, text)),
                  ),
              ],
            ),
          ),
        ),
      if (hints.nextPrice case final price? when !desk.openCaseGone) ...[
        Wrap(
          children: [
            AppButton.secondary(
              label: DeskTexts.buyHint(price),
              icon: Icons.lightbulb_outline,
              onPressed: desk.blocked || desk.company.busy || desk.hintsLocked
                  ? null
                  : () => desk.buyHint(id, hints),
            ),
          ],
        ),
        if (desk.blocked)
          const ColoredBox(
            color: Palette.surface,
            child: Text(DeskTexts.hintsWait),
          ),
        if (desk.hintFailure(id, hints) case final failure?)
          InlineMessage.error(CompanyTexts.failure(failure)),
      ],
    ],
  );
}

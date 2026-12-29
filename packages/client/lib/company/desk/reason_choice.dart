import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import 'desk_texts.dart';

/// The reasons for turning something down, one of which has to be chosen
/// before the verdict can be sent.
class ReasonChoice<R> extends StatelessWidget {
  const ReasonChoice({
    super.key,
    required this.question,
    required this.reasons,
    required this.label,
    required this.chosen,
    required this.blocked,
    required this.onChoose,
    required this.sendLabel,
    required this.onSend,
  });

  final String question;
  final List<R> reasons;
  final String Function(R reason) label;
  final R? chosen;

  /// Nothing can be chosen or sent right now.
  final bool blocked;
  final ValueChanged<R> onChoose;
  final String sendLabel;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Heading(question),
      for (final reason in reasons)
        AppButton.secondary(
          label: label(reason),
          icon: reason == chosen ? Icons.check : null,
          selected: reason == chosen,
          onPressed: blocked ? null : () => onChoose(reason),
        ),
      if (chosen == null) const Text(DeskTexts.reasonMissing),
      AppButton(
        label: sendLabel,
        onPressed: blocked || chosen == null ? null : onSend,
      ),
    ],
  );
}

/// Scrolls to what has just appeared, once it is laid out. What lies above the
/// window needs [ScrollPositionAlignmentPolicy.keepVisibleAtStart].
void reveal(
  GlobalKey key, {
  ScrollPositionAlignmentPolicy policy =
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
}) => WidgetsBinding.instance.addPostFrameCallback((_) {
  final context = key.currentContext;
  if (context == null) return;
  Scrollable.ensureVisible(context, alignmentPolicy: policy);
});

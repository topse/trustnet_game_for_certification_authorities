import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../theme/theme.dart';
import 'duel_view.dart';
import 'side_task_frame.dart';
import 'side_task_model.dart';
import 'side_task_texts.dart';

/// The side task above the two columns of the desk: a card while it is open,
/// one quiet line with the result afterwards.
class SideTaskCard extends StatefulWidget {
  const SideTaskCard({super.key, required this.model, required this.task});

  final SideTaskModel model;
  final SideTaskView task;

  @override
  State<SideTaskCard> createState() => _SideTaskCardState();
}

class _SideTaskCardState extends State<SideTaskCard> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (!widget.model.takeReturnFocus()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final open = task.state == SideTaskState.open;
    final launched = widget.model.launched;
    final defend = open && task.board is DefenceBoard;
    final duel = task.duel;
    final card = Pressable(
      onPressed: widget.model.open,
      focusNode: _focus,
      builder: (context, {required hovered, required pressed}) => Bevel(
        edge: pressed
            ? AppEdge.sunken
            : open
            ? AppEdge.raised
            : AppEdge.flat,
        color: hovered
            ? Palette.edgeLight
            : open
            ? Palette.paper
            : Palette.surface,
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (defend) const Heading(SideTaskTexts.defendNow),
            if (open)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  Text(
                    SideTaskTexts.card(task.title, task.reward),
                    style: AppText.of(context).button,
                  ),
                  if (launched) const Text(SideTaskTexts.launched),
                  _TimeLeft(widget.model),
                ],
              )
            else
              Text(
                launched
                    ? SideTaskTexts.launchedLine(task.title)
                    : SideTaskTexts.doneLine(
                        task.title,
                        task.state,
                        task.reward,
                      ),
              ),
            if (duel != null)
              Text(SideTaskTexts.duelAgainst(duel.opponentNames)),
            if (task.duelResult case final result?) Text(result),
          ],
        ),
      ),
    );
    return open ? SideTaskFrame(child: card) : card;
  }
}

class _TimeLeft extends WatchingWidget {
  const _TimeLeft(this.model);

  final SideTaskModel model;

  @override
  Widget build(BuildContext context) => switch (watch(model.countdown).value) {
    final left? => Counter(left),
    null => const SizedBox.shrink(),
  };
}

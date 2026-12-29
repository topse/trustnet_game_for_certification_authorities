import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../company/company_texts.dart';
import '../company/desk/desk_texts.dart';
import '../theme/theme.dart';
import '../widgets/confirmation.dart';
import '../widgets/copyable_area.dart';
import 'side_task_board_view.dart';
import 'side_task_frame.dart';
import 'side_task_model.dart';
import 'side_task_resolution_view.dart';
import 'side_task_texts.dart';

/// The side task with its board, in place of the desk (Bildschirme.md §2.18).
class SideTaskWindow extends WatchingWidget {
  const SideTaskWindow({super.key, required this.model});

  final SideTaskModel model;

  @override
  Widget build(BuildContext context) {
    watch(model);
    final task = model.task;
    final company = model.desk.company;
    final back = Wrap(
      children: [
        AppButton.secondary(
          label: DeskTexts.back,
          icon: Icons.arrow_back,
          autofocus: true,
          onPressed: model.close,
        ),
      ],
    );
    if (task == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          back,
          InlineMessage.notice(
            model.gone == SideTaskGone.timeUp
                ? SideTaskTexts.goneTimeUp
                : SideTaskTexts.goneLeft,
          ),
        ],
      );
    }
    final resolution = task.resolution;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        back,
        SideTaskFrame(
          color: Palette.paper,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Heading(SideTaskTexts.heading(task.title)),
              if (task.state == SideTaskState.open)
                Align(alignment: Alignment.centerLeft, child: _Deadline(model)),
              CopyableArea(child: Text(task.task)),
              if (resolution != null)
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Heading(
                    SideTaskTexts.result(task.state, resolution.points),
                  ),
                ),
            ],
          ),
        ),
        AppWindow(
          title: resolution == null
              ? SideTaskTexts.board
              : SideTaskTexts.solution,
          child: SideTaskBoardView(
            key: ValueKey(task.id),
            task: task,
            company: company,
            model: model,
          ),
        ),
        if (resolution != null) ...[
          SideTaskExplanation(resolution: resolution, company: company),
          Wrap(
            children: [
              AppButton(label: SideTaskTexts.close, onPressed: model.close),
            ],
          ),
        ] else
          _Actions(model: model, task: task),
      ],
    );
  }
}

class _Deadline extends WatchingWidget {
  const _Deadline(this.model);

  final SideTaskModel model;

  @override
  Widget build(BuildContext context) => switch (watch(model.countdown).value) {
    final left? => Counter(left),
    null => const SizedBox.shrink(),
  };
}

class _Actions extends StatelessWidget {
  const _Actions({required this.model, required this.task});

  final SideTaskModel model;
  final SideTaskView task;

  Future<void> _dismiss(BuildContext context) async {
    final confirmed = await confirm(
      context,
      caption: SideTaskTexts.dismiss,
      model: model,
      consequence: (model) => model.task?.state == SideTaskState.open
          ? SideTaskTexts.dismissConsequence
          : null,
    );
    if (confirmed) await model.dismiss();
  }

  @override
  Widget build(BuildContext context) {
    final complete = !model.answer.contains(null);
    final blocked = model.desk.blocked;
    final busy = model.desk.company.busy || model.submitting;
    return PaperSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Wrap(
            spacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [_Deadline(model), const Text(SideTaskTexts.onlyOnce)],
          ),
          if (blocked)
            const Text(SideTaskTexts.blocked)
          else if (!complete)
            const Text(SideTaskTexts.incomplete),
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              AppButton(
                label: SideTaskTexts.submit,
                onPressed: complete && !blocked && !busy ? model.submit : null,
              ),
              AppButton.secondary(
                label: SideTaskTexts.dismiss,
                onPressed: busy ? null : () => _dismiss(context),
              ),
            ],
          ),
          if (model.changedMeanwhile)
            const InlineMessage.notice(SideTaskTexts.changedMeanwhile),
          if (model.failure case final failure?)
            InlineMessage.error(CompanyTexts.failure(failure)),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../company/company_texts.dart';
import '../company/desk/desk_texts.dart';
import '../theme/theme.dart';
import '../widgets/confirmation.dart';
import '../widgets/copyable_area.dart';
import 'duel_view.dart';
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
    if (task == null && model.awaitingDefence) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [back, const InlineMessage.notice(SideTaskTexts.choiceOver)],
      );
    }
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
    final launched = model.launched;
    // What the server says about a chosen attack is no result.
    final resolution = launched ? null : task.resolution;
    final duelResult = task.duelResult;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        back,
        if (model.movedOn && task.state == SideTaskState.open)
          _MovedOn(key: ValueKey('moved ${task.id}')),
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
              if (task.duel case final duel?)
                DuelStanding(duel: duel, choosing: task.board is AttackBoard),
              if (resolution != null)
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Heading(SideTaskTexts.result(task.state, task.reward)),
                ),
              if (duelResult != null)
                Semantics(
                  container: true,
                  liveRegion: true,
                  child: Heading(duelResult),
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
        ] else if (launched)
          InlineMessage.done(
            task.resolution?.explanation ?? SideTaskTexts.launchedWaiting,
          )
        else
          _Actions(model: model, task: task),
      ],
    );
  }
}

/// Says that the defence has begun and takes the focus, which the button of
/// the attack held.
class _MovedOn extends StatefulWidget {
  const _MovedOn({super.key});

  @override
  State<_MovedOn> createState() => _MovedOnState();
}

class _MovedOnState extends State<_MovedOn> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focus.requestFocus();
      Scrollable.ensureVisible(context);
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _focus,
    child: const InlineMessage.notice(SideTaskTexts.defenceStarts),
  );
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
      consequence: (model) =>
          model.task?.id == task.id && model.task?.state == SideTaskState.open
          ? switch (task.board) {
              AttackBoard() => SideTaskTexts.dismissAttackConsequence,
              DefenceBoard() => SideTaskTexts.dismissDefenceConsequence,
              _ => SideTaskTexts.dismissConsequence,
            }
          : null,
    );
    if (confirmed) await model.dismiss();
  }

  @override
  Widget build(BuildContext context) {
    final complete = !model.answer.contains(null);
    final blocked = model.desk.blocked;
    final busy = model.desk.company.busy || model.submitting;
    final attack = task.board is AttackBoard;
    final missing = switch (task.board) {
      AttackBoard() => SideTaskTexts.launchIncomplete,
      DefenceBoard() => SideTaskTexts.defenceIncomplete,
      OriginalBoard() => SideTaskTexts.originalIncomplete,
      _ => SideTaskTexts.incomplete,
    };
    return PaperSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Wrap(
            spacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _Deadline(model),
              Text(attack ? SideTaskTexts.launchOnce : SideTaskTexts.onlyOnce),
            ],
          ),
          if (blocked)
            Text(attack ? SideTaskTexts.launchBlocked : SideTaskTexts.blocked)
          else if (!complete)
            Text(missing),
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              AppButton(
                label: attack ? SideTaskTexts.launch : SideTaskTexts.submit,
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

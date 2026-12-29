import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../files/file_input.dart';
import '../../server/api_client.dart';
import '../../theme/theme.dart';
import '../../widgets/copyable_area.dart';
import '../company_texts.dart';
import '../onboarding_step.dart';
import '../onboarding_texts.dart';
import '../xca_language.dart';
import 'station_dialog.dart';
import 'tutorial_model.dart';
import 'tutorial_texts.dart';

/// The steps and stations of the tutorial (Bildschirme.md §2.2).
class TutorialList extends WatchingWidget {
  const TutorialList({
    super.key,
    required this.model,
    required this.company,
    required this.tutorial,
    required this.xca,
    this.embedsOnboarding = true,
    this.children = const [],
  });

  final TutorialModel model;
  final CompanyView company;
  final TutorialView tutorial;
  final XcaLanguageModel xca;

  /// Off where step 0.8 is already on the page below.
  final bool embedsOnboarding;

  /// Stand above the steps.
  final List<Widget> children;

  /// The stations stand after the step whose certificate they take up.
  static const _stationAfter = {
    TutorialStep.subCa: Station.sign,
    TutorialStep.serverCertificate: Station.verify,
  };

  @override
  Widget build(BuildContext context) {
    watch(model);
    watch(model.company);
    final language = watch(xca).language;
    final expanded = model.expanded(tutorial.passed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        AppWindow(
          title: TutorialTexts.title,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              const Text(TutorialTexts.intro),
              XcaLanguageSwitch(xca),
              ...children,
            ],
          ),
        ),
        for (final step in TutorialStep.values) ...[
          _Step(
            key: ValueKey(step),
            list: this,
            step: step,
            expanded: step == expanded,
            language: language,
          ),
          if (_stationAfter[step] case final station?)
            _StationEntry(model: model, tutorial: tutorial, station: station),
        ],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.list,
    required this.step,
    required this.expanded,
    required this.language,
  });

  final TutorialList list;
  final TutorialStep step;
  final bool expanded;
  final XcaLanguage language;

  @override
  Widget build(BuildContext context) {
    final passed = list.tutorial.passed;
    final state = tutorialStepState(step, passed);
    final blocker = state == TutorialStepState.locked
        ? blockedBy(step, passed)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        if (blocker != null)
          _Heading(step: step, state: state, note: blocker)
        else
          Pressable(
            focusNode: list.model.headerFocus(step),
            onPressed: () => list.model.toggle(step),
            builder: (context, {required hovered, required pressed}) =>
                Semantics(
                  expanded: expanded,
                  child: _Heading(
                    step: step,
                    state: state,
                    expanded: expanded,
                    hovered: hovered,
                  ),
                ),
          ),
        if (expanded) _body(context, state),
      ],
    );
  }

  Widget _body(BuildContext context, TutorialStepState state) {
    final passed = state == TutorialStepState.passed;
    if (step != TutorialStep.onboarding) {
      return PaperSheet(
        child: _Submission(
          list: list,
          step: step,
          passed: passed,
          language: language,
        ),
      );
    }
    if (passed) return const InlineMessage.done(TutorialTexts.operational);
    if (!list.embedsOnboarding) {
      return const PaperSheet(child: Text(TutorialTexts.onboardingElsewhere));
    }
    return OnboardingStep(
      key: ValueKey(list.company.slug),
      model: list.model.company,
      company: list.company,
      xca: list.xca,
      onboarding: list.model.onboarding,
      languageSwitch: false,
    );
  }
}

/// Number, title and state of a step; the state in words and with a sign.
class _Heading extends StatelessWidget {
  const _Heading({
    required this.step,
    required this.state,
    this.note,
    this.expanded = false,
    this.hovered = false,
  });

  final TutorialStep step;
  final TutorialStepState state;

  /// The step that comes first, if this one is locked.
  final TutorialStep? note;
  final bool expanded;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    final locked = state == TutorialStepState.locked;
    final title = step == TutorialStep.onboarding
        ? OnboardingTexts.title
        : TutorialTexts.stepTitle(step);
    return Bevel(
      edge: locked ? AppEdge.flat : AppEdge.raised,
      color: hovered ? Palette.paper : Palette.surface,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Icon(switch (state) {
            TutorialStepState.passed => Icons.check,
            TutorialStepState.open => Icons.radio_button_unchecked,
            TutorialStepState.locked => Icons.lock,
          }),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${TutorialTexts.number(step)} $title',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  TutorialTexts.state(
                    passed: state == TutorialStepState.passed,
                    locked: locked,
                  ),
                ),
                if (note case final note?) Text(TutorialTexts.lockedBy(note)),
              ],
            ),
          ),
          if (!locked) Icon(expanded ? Icons.expand_less : Icons.expand_more),
        ],
      ),
    );
  }
}

/// What to do in one of the steps 0.1 to 0.7, and handing in the result.
class _Submission extends StatelessWidget {
  const _Submission({
    required this.list,
    required this.step,
    required this.passed,
    required this.language,
  });

  final TutorialList list;
  final TutorialStep step;
  final bool passed;
  final XcaLanguage language;

  @override
  Widget build(BuildContext context) {
    final model = list.model;
    final feedback = model.feedback(step);
    final replacing = passed && model.replacing(step);
    final busy = model.company.busy;
    final next = TutorialStep.values
        .where(
          (s) =>
              tutorialStepState(s, list.tutorial.passed) ==
              TutorialStepState.open,
        )
        .firstOrNull;
    final error = _error(feedback);
    // The station that takes up the certificate of this step, until it is done.
    final station = TutorialList._stationAfter[step];
    final stationOpen =
        station != null &&
        !list.tutorial.stations.any(
          (view) => view.station == station && view.completed,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CopyableArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              for (final line in TutorialTexts.instructions(
                step,
                list.company.name,
                language,
              ))
                Text(line),
            ],
          ),
        ),
        if (step == TutorialStep.keyPair)
          const InlineMessage.notice(TutorialTexts.privateKeyWarning),
        if (TutorialTexts.help(step, language) case final help?) ...[
          Wrap(
            children: [
              AppButton.secondary(
                label: model.helpShown(step)
                    ? TutorialTexts.hideHelp
                    : TutorialTexts.showHelp,
                onPressed: () => model.toggleHelp(step),
              ),
            ],
          ),
          if (model.helpShown(step)) CopyableArea(child: Text(help)),
        ],
        // Framed, so that it isn't taken to belong to the file below.
        if (TutorialTexts.extra(step, language) case final extra?)
          Bevel(
            edge: AppEdge.flat,
            padding: const EdgeInsets.all(12),
            child: CopyableArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: [
                  const Text(
                    TutorialTexts.extraTask,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(extra),
                ],
              ),
            ),
          ),
        if (passed) ...[
          InlineMessage.done(TutorialTexts.passed(step)),
          if (feedback != null && feedback.accepted)
            for (final note in feedback.notes)
              InlineMessage.notice(TutorialTexts.note(note)),
          // Also where the partner passed the step shown here.
          if (!replacing && (stationOpen || next != null))
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                if (stationOpen)
                  AppButton(
                    label: TutorialTexts.proceedToStation(station),
                    focusNode: model.continueFocus,
                    onPressed: () => model.goTo(station),
                  ),
                if (next != null)
                  if (stationOpen)
                    AppButton.secondary(
                      label: TutorialTexts.proceed(next),
                      onPressed: () => model.proceed(next),
                    )
                  else
                    AppButton(
                      label: TutorialTexts.proceed(next),
                      focusNode: model.continueFocus,
                      onPressed: () => model.proceed(next),
                    ),
              ],
            ),
          if (step != TutorialStep.database && !replacing)
            Wrap(
              children: [
                AppButton.secondary(
                  label: TutorialTexts.replace,
                  onPressed: () => model.replace(step),
                ),
              ],
            ),
          if (replacing)
            InlineMessage.notice(TutorialTexts.replaceConsequence(step)),
        ],
        if (!passed || replacing)
          if (step == TutorialStep.database) ...[
            Wrap(
              children: [
                AppButton(
                  label: TutorialTexts.done,
                  onPressed: busy ? null : () => model.submit(step),
                ),
              ],
            ),
            if (error != null) InlineMessage.error(error),
          ] else
            FileInput(
              key: ValueKey(step),
              chooseFocus: model.inputFocus,
              pasted: model.pasted(step),
              textLabel: TutorialTexts.pasteLabel(step),
              busy: busy,
              error: error,
              onFile: (bytes) => model.submit(step, bytes),
            ),
      ],
    );
  }

  String? _error(StepFeedback? feedback) {
    if (feedback == null || feedback.accepted) return null;
    return [
      if (feedback.tooLarge) TutorialTexts.tooLarge,
      if (feedback.failure case final failure?)
        switch (failure) {
          RefusedException(code: ApiErrorCode.containsPrivateKey) =>
            TutorialTexts.privateKey,
          _ => CompanyTexts.failure(failure),
        },
      for (final fault in feedback.faults) TutorialTexts.fault(step, fault),
    ].join(' ');
  }
}

class _StationEntry extends StatelessWidget {
  const _StationEntry({
    required this.model,
    required this.tutorial,
    required this.station,
  });

  final TutorialModel model;
  final TutorialView tutorial;
  final Station station;

  @override
  Widget build(BuildContext context) {
    final completed = tutorial.stations.any(
      (view) => view.station == station && view.completed,
    );
    return PaperSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            TutorialTexts.stationTitle(station),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          Text(
            completed ? TutorialTexts.stationDone : TutorialTexts.stationNote,
          ),
          AppButton.secondary(
            focusNode: model.stationFocus(station),
            label: TutorialTexts.openStation,
            semanticLabel: TutorialTexts.openStationOf(station),
            onPressed: () => showStation(context, model, station),
          ),
        ],
      ),
    );
  }
}

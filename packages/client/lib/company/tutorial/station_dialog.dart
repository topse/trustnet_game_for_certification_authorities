import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../theme/theme.dart';
import '../../widgets/close_when.dart';
import '../../widgets/connection_lost.dart';
import '../company_texts.dart';
import '../desk/desk_texts.dart';
import 'station_bench.dart';
import 'station_texts.dart';
import 'tutorial_model.dart';
import 'tutorial_texts.dart';

/// Opens the workbench of [station] over the tutorial (Bildschirme.md §2.16).
Future<void> showStation(
  BuildContext context,
  TutorialModel model,
  Station station,
) {
  model.resetStationFailure();
  return showDialog<void>(
    context: context,
    builder: (context) => _StationDialog(model: model, station: station),
  );
}

class _StationDialog extends WatchingWidget {
  const _StationDialog({required this.model, required this.station});

  final TutorialModel model;
  final Station station;

  StationRun? get _run => model.company.feed.data?.company?.tutorial?.stations
      .where((view) => view.station == station)
      .firstOrNull
      ?.run;

  /// Sends a click on what is shown. [next] then takes the focus, as what was
  /// clicked is usually gone.
  Future<void> _act(
    BuildContext context,
    FocusNode next, {
    StationAction? action,
    int? answer,
  }) async {
    final done = await model.act(
      station,
      stage: _run?.stage ?? 0,
      action: action,
      answer: answer,
    );
    if (!done || !context.mounted) return;
    // After a miss the answers are still there; the focus stays.
    if (answer != null && _run?.choice?.right == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = next.context;
      if (target == null || !target.mounted) return;
      next.requestFocus();
      unawaited(
        Scrollable.ensureVisible(
          target,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    watch(model);
    watch(model.company);
    closeRouteWhen(
      model.company,
      (company) => company.feed.data?.company?.tutorial == null,
    );
    final next = createOnce(FocusNode.new, dispose: (node) => node.dispose());
    // Opening a station for the first time starts it.
    createOnce(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && _run == null) {
          unawaited(_act(context, next, action: StationAction.start));
        }
      });
      return true;
    }, dispose: (_) {});
    final run = _run;
    final busy = model.company.busy;
    final midRun =
        run != null &&
        !run.finished &&
        run.possibleActions.contains(StationAction.start);
    return AppDialog(
      title: TutorialTexts.stationTitle(station),
      maxWidth: 960,
      actions: [
        if (midRun)
          AppButton.secondary(
            label: StationTexts.restart,
            onPressed: busy
                ? null
                : () => _act(context, next, action: StationAction.start),
          ),
        AppButton.secondary(
          label: DeskTexts.close,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (model.company.feed.connectionLost) const ConnectionLost(),
          if (model.stationFailure case final failure?)
            InlineMessage.error(CompanyTexts.failure(failure)),
          if (run == null) ...[
            if (model.stationFailure == null) const Text(StationTexts.loading),
            Wrap(
              children: [
                AppButton(
                  label: StationTexts.begin,
                  onPressed: busy
                      ? null
                      : () => _act(context, next, action: StationAction.start),
                ),
              ],
            ),
          ] else
            StationBench(
              run: run,
              station: station,
              company: model.company,
              next: next,
              busy: busy,
              onAction: (action) => _act(context, next, action: action),
              onAnswer: (answer) => _act(context, next, answer: answer),
            ),
        ],
      ),
    );
  }
}

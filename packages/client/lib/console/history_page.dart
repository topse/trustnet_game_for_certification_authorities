import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../files/download.dart';
import '../theme/theme.dart';
import '../widgets/centered_page.dart';
import '../widgets/close_when.dart';
import '../widgets/connection_lost.dart';
import 'console_model.dart';
import 'console_texts.dart';
import 'history_csv.dart';
import 'history_model.dart';
import 'history_rows.dart';

/// The results of all companies over all rounds (Bildschirme.md §4).
class HistoryPage extends WatchingWidget {
  const HistoryPage({super.key, required this.console});

  final ConsoleModel console;

  @override
  Widget build(BuildContext context) {
    final model = createOnce(
      () => HistoryModel(console),
      dispose: (model) => model.dispose(),
    );
    watch(model);
    watch(console);
    // The login is asked for on the page below.
    closeRouteWhen(console, (console) => console.sessionLost);
    final history = model.history;
    return TopAlignedPage(
      maxWidth: 1080,
      header: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (console.feed.connectionLost) const ConnectionLost(),
          Bevel(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                AppButton.secondary(
                  label: ConsoleTexts.back,
                  icon: Icons.arrow_back,
                  autofocus: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                AppButton(
                  label: ConsoleTexts.saveFile,
                  icon: Icons.download,
                  onPressed: history == null
                      ? null
                      : () => downloadCsv(
                          ConsoleTexts.historyFileName,
                          historyCsv(history),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (model.failure case final failure?) ...[
            InlineMessage.error(ConsoleTexts.failure(failure)),
            Wrap(
              children: [
                AppButton.secondary(
                  label: ConsoleTexts.retry,
                  onPressed: model.load,
                ),
              ],
            ),
          ],
          if (history == null)
            const AppWindow(
              title: ConsoleTexts.history,
              child: Text(ConsoleTexts.loading),
            )
          else if (history.companies.isEmpty)
            const AppWindow(
              title: ConsoleTexts.history,
              child: Text(ConsoleTexts.noHistory),
            )
          else
            for (final company in history.companies)
              _Company(key: ValueKey(company.name), company: company),
        ],
      ),
    );
  }
}

class _Company extends StatelessWidget {
  const _Company({super.key, required this.company});

  final CompanyHistory company;

  /// Narrower than this, at normal text size, each round stands on its own, so
  /// that nothing has to be scrolled sideways.
  static const _tableFrom = 900.0;

  static const _columns = [
    ConsoleTexts.roundColumn,
    ConsoleTexts.counterColumn,
    ConsoleTexts.gateColumn,
    ConsoleTexts.reasonsColumn,
    ConsoleTexts.hints,
    ConsoleTexts.complaintsColumn,
    ConsoleTexts.listColumn,
    ConsoleTexts.sideTaskColumn,
    ConsoleTexts.roundPoints,
  ];

  List<String> _cells(CompanyRound round, int time) => [
    ConsoleTexts.roundName(round.round, time, running: round.running),
    ConsoleTexts.deskHistory(round.counter),
    ConsoleTexts.deskHistory(round.gate),
    ConsoleTexts.reasonShare(
      round.counter.reasonsRight + round.gate.reasonsRight,
      round.counter.reasons + round.gate.reasons,
    ),
    '${round.hints}',
    '${round.complaints}',
    switch (round.revokedAfter) {
      final after? => Counter.format(after),
      null => round.notice ? ConsoleTexts.notYetRevoked : '–',
    },
    ConsoleTexts.sideTaskState(round.sideTask),
    '${round.points}',
  ];

  @override
  Widget build(BuildContext context) => AppWindow(
    title: ConsoleTexts.historyOf(
      company.name,
      company.points,
      company.tutorialPassed,
      tutorialLength,
    ),
    child: company.rounds.isEmpty
        ? const Text(ConsoleTexts.noRounds)
        : LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
              return constraints.maxWidth >= _tableFrom * scale
                  ? _table(context)
                  : _list(context);
            },
          ),
  );

  Widget _table(BuildContext context) {
    Widget padded(String text, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.all(4),
      child: Text(text, style: style),
    );
    return Table(
      // No column gets narrower than its longest word.
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: IntrinsicColumnWidth(flex: 1),
        2: IntrinsicColumnWidth(flex: 1),
        3: IntrinsicColumnWidth(flex: 1),
        4: IntrinsicColumnWidth(),
        5: IntrinsicColumnWidth(),
        6: IntrinsicColumnWidth(flex: 1),
        7: IntrinsicColumnWidth(flex: 1),
        8: IntrinsicColumnWidth(),
      },
      border: const TableBorder(
        horizontalInside: BorderSide(
          color: Palette.edgeDark,
          width: AppEdge.width,
        ),
      ),
      children: [
        TableRow(
          children: [
            for (final column in _columns)
              padded(column, style: AppText.of(context).data),
          ],
        ),
        for (final (round, time) in numberedRounds(company))
          TableRow(
            children: [for (final cell in _cells(round, time)) padded(cell)],
          ),
      ],
    );
  }

  Widget _list(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      for (final (round, time) in numberedRounds(company))
        PaperSheet(
          child: Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final (index, cell) in _cells(round, time).indexed)
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_columns[index], style: AppText.of(context).data),
                      Text(cell),
                    ],
                  ),
                ),
            ],
          ),
        ),
    ],
  );
}

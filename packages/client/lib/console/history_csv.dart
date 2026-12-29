import 'package:csv/csv.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'console_texts.dart';
import 'history_rows.dart';

/// The history as a file for a German Excel: semicolons, a byte order mark and
/// decimal commas; one line per company and round.
String historyCsv(HistoryView history) => Csv.excel().encode([
  for (final row in _rows(history))
    [for (final cell in row) cell is String ? _harmless(cell) : cell],
]);

const _header = [
  'Firma',
  'Punktestand',
  'Tutorial',
  'Runde',
  'Durchlauf',
  'Läuft',
  'Schalter richtig',
  'Schalter falsch',
  'Schalter abgelaufen',
  'Pforte richtig',
  'Pforte falsch',
  'Pforte abgelaufen',
  'Richtige Gründe',
  'Gründe',
  'Anteil richtiger Gründe in %',
  'Hinweise',
  'Reklamationen',
  'Minuten bis zur Sperrliste',
  'Sonderauftrag',
  'Punkte der Runde',
];

List<List<Object?>> _rows(HistoryView history) => [
  _header,
  for (final company in history.companies) ...[
    if (company.rounds.isEmpty)
      [
        company.name,
        company.points,
        company.tutorialPassed,
        for (var i = 3; i < _header.length; i++) null,
      ],
    for (final (round, time) in numberedRounds(company))
      [
        company.name,
        company.points,
        company.tutorialPassed,
        round.round,
        time,
        round.running ? 'ja' : 'nein',
        round.counter.right,
        round.counter.wrong,
        round.counter.expired,
        round.gate.right,
        round.gate.wrong,
        round.gate.expired,
        round.counter.reasonsRight + round.gate.reasonsRight,
        round.counter.reasons + round.gate.reasons,
        _share(
          round.counter.reasonsRight + round.gate.reasonsRight,
          round.counter.reasons + round.gate.reasons,
        ),
        round.hints,
        round.complaints,
        switch (round.revokedAfter) {
          final after? => _decimal(after.inSeconds / 60),
          null => round.notice ? ConsoleTexts.notYetRevoked : null,
        },
        round.sideTask == null
            ? null
            : ConsoleTexts.sideTaskState(round.sideTask),
        round.points,
      ],
  ],
];

String? _share(int right, int of) =>
    of == 0 ? null : _decimal(right * 100 / of);

String _decimal(double number) =>
    number.toStringAsFixed(1).replaceAll('.', ',');

/// Keeps a spreadsheet from reading a cell as a formula; pupils choose the
/// names of their companies.
String _harmless(String cell) =>
    cell.startsWith(RegExp('[=+\\-@\t\r]')) ? "'$cell" : cell;

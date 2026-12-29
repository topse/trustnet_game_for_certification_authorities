import 'package:flutter_test/flutter_test.dart';
import 'package:trustnet_client/console/history_csv.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

const _nothing = DeskHistory(
  right: 0,
  wrong: 0,
  expired: 0,
  reasonsRight: 0,
  reasons: 0,
);

CompanyRound _round({
  DeskHistory counter = _nothing,
  bool notice = false,
  Duration? revokedAfter,
  SideTaskState? sideTask,
  int points = 0,
}) => CompanyRound(
  round: 1,
  running: false,
  counter: counter,
  gate: _nothing,
  hints: 0,
  complaints: 0,
  notice: notice,
  revokedAfter: revokedAfter,
  sideTask: sideTask,
  points: points,
);

List<String> _lines(List<CompanyHistory> companies) =>
    historyCsv(HistoryView(companies: companies)).split('\r\n');

void main() {
  test('writes semicolons, a byte order mark and decimal commas', () {
    final lines = _lines([
      CompanyHistory(
        name: 'NordCert',
        tutorialPassed: 8,
        points: 45,
        rounds: [
          _round(
            counter: const DeskHistory(
              right: 4,
              wrong: 1,
              expired: 2,
              reasonsRight: 2,
              reasons: 3,
            ),
            notice: true,
            revokedAfter: const Duration(seconds: 150),
            sideTask: SideTaskState.solved,
            points: -4,
          ),
        ],
      ),
    ]);

    expect(lines.first, startsWith('\uFEFFFirma;Punktestand;Tutorial;'));
    expect(
      lines[1],
      'NordCert;45;8;1;1;nein;4;1;2;0;0;0;2;3;66,7;0;0;2,5;gelöst;-4',
    );
  });

  test('counts which time a round was played', () {
    final lines = _lines([
      CompanyHistory(
        name: 'NordCert',
        tutorialPassed: 8,
        points: 0,
        rounds: [_round(), _round()],
      ),
    ]);

    expect(lines[2], startsWith('NordCert;0;8;1;2;'));
  });

  test('keeps a company that has played no round', () {
    final lines = _lines([
      const CompanyHistory(
        name: 'SüdCert',
        tutorialPassed: 3,
        points: 0,
        rounds: [],
      ),
    ]);

    expect(lines[1], 'SüdCert;0;3${';' * 17}');
  });

  test('turns no company name into a formula', () {
    for (final name in ['=1+1', '+49', '-rf', '@SUM(A1)']) {
      final lines = _lines([
        CompanyHistory(name: name, tutorialPassed: 0, points: 0, rounds: []),
      ]);

      expect(lines[1], startsWith("'$name;"), reason: name);
    }
  });
}

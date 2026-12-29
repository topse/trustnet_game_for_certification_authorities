import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';
import '../support/files.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> signedIn(TestApp app) async {
    setWindow(app.tester, const Size(1100, 1600));
    await app.open('/leitstand');
    await app.enter('Kennwort', password);
    await app.submit();
  }

  testApp('the round length and side tasks can be set', (app) async {
    await signedIn(app);

    await app.tap('+5');
    await app.tap('AUS');

    expect(app.server.settings.roundMinutes, 25);
    expect(app.server.settings.sideTasks, SideTaskMode.off);
    expect(find.text('25 Minuten'), findsOneWidget);
  });

  testApp('the side tasks can be set to duels', (app) async {
    await signedIn(app);

    await app.tap('DUELL');

    expect(app.server.settings.sideTasks, SideTaskMode.duel);
  });

  testApp('shows the drawn side task during a round', (app) async {
    app.server
      ..game = status(GameState.round)
      ..drawnSideTask = 'Namen-Blitz';

    await signedIn(app);

    expect(
      find.text('Sonderauftrag dieser Runde: Namen-Blitz'),
      findsOneWidget,
    );
  });

  testApp('any round can be started, the proposed one first', (app) async {
    app.server
      ..game = status(GameState.settlement, number: 4)
      ..possibleActions = [GameAction.startNextRound, GameAction.endGame]
      ..consoleSettlement = const ConsoleSettlement(
        step: SettlementStep.ranking,
        outage: false,
        trustAfterOutage: 30,
        attacks: [],
        selectedAttack: null,
        nextRounds: [RoundChoice(number: 2, topic: 'Namen', played: true)],
        proposedRound: null,
      );
    await signedIn(app);
    expect(find.textContaining('NÄCHSTE RUNDE'), findsNothing);

    await app.tap('RUNDE 2: NAMEN (SCHON GESPIELT)');

    expect(app.server.actions, [GameAction.startNextRound]);
    expect(app.server.startedRounds, [2]);
  });

  testApp('a new game is asked about and stands apart', (app) async {
    app.server.possibleActions = [GameAction.openTutorial, GameAction.newGame];
    await signedIn(app);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('actions')),
        matching: find.text('NEUES SPIEL'),
      ),
      findsNothing,
    );

    await app.tap('NEUES SPIEL');
    expect(find.textContaining('Nachbarfirmen bleiben'), findsOneWidget);
    expect(app.server.actions, isEmpty);
    await app.tapInDialog('NEUES SPIEL');

    expect(app.server.actions, [GameAction.newGame]);
  });

  testApp('a company is stopped and released in its dialog', (app) async {
    app.server.addCompany('NordCert', operational: true);
    await signedIn(app);

    await app.tap('NORDCERT');
    await app.tapInDialog('FIRMA ANHALTEN');
    expect(app.server.held, {'NordCert'});
    await app.tapInDialog('FIRMA FORTSETZEN');

    expect(app.server.held, isEmpty);
  });

  testApp('the history is shown and saved as a file', (app) async {
    final picker = FakeFilePicker();
    app.server.history = const HistoryView(
      companies: [
        CompanyHistory(
          name: 'NordCert',
          tutorialPassed: 2,
          points: 7,
          rounds: [],
        ),
      ],
    );
    await signedIn(app);

    await app.tap('VERLAUF');
    expect(find.textContaining('NORDCERT · 7 PUNKTE'), findsOneWidget);
    await app.tester.tap(find.widgetWithText(AppButton, 'ALS DATEI SPEICHERN'));
    await app.tester.pumpAndSettle();

    expect(
      utf8.decode(picker.saved['trustnet-verlauf.csv']!),
      contains('NordCert;7;2'),
    );
  });

  for (final width in [1024.0, 1280.0]) {
    testApp('no column head of the companies breaks at $width', (app) async {
      app.server.addCompany('Zertifikate Müller AG', operational: true);
      await signedIn(app);
      setWindow(app.tester, Size(width, 800));
      await app.tester.pumpAndSettle();
      double height(String head) => app.tester
          .getSize(
            find.descendant(of: find.byType(Table), matching: find.text(head)),
          )
          .height;

      for (final head in ['Hinweise', 'Sonderauftrag', 'Punkte', 'Zustand']) {
        expect(height(head), height('Firma'), reason: head);
      }
    });
  }

  testApp('the history stands on the line of the steering buttons', (
    app,
  ) async {
    await signedIn(app);
    setWindow(app.tester, const Size(1280, 800));
    await app.tester.pumpAndSettle();

    expect(
      app.tester.getCenter(find.text('VERLAUF')).dy,
      closeTo(app.tester.getCenter(find.text('TUTORIAL FREIGEBEN')).dy, 1),
    );
  });

  testApp('a narrow history stacks its rounds', (app) async {
    app.server.history = const HistoryView(
      companies: [
        CompanyHistory(
          name: 'NordCert',
          tutorialPassed: 2,
          points: 7,
          rounds: [
            CompanyRound(
              round: 1,
              running: false,
              counter: _desk,
              gate: _desk,
              hints: 0,
              complaints: 0,
              notice: false,
              revokedAfter: null,
              sideTask: null,
              points: 7,
            ),
          ],
        ),
      ],
    );
    await signedIn(app);
    setWindow(app.tester, const Size(600, 900));
    await app.tester.pumpAndSettle();

    await app.tap('VERLAUF');

    expect(find.text('Reklamationen'), findsOneWidget);
    expect(find.byType(Table), findsNothing);
  });

  testApp('the clocks of a held company stand still', (app) async {
    app.server
      ..game = status(GameState.round)
      ..addCompany('NordCert', operational: true)
      ..consoleStats['NordCert'] = const ConsoleStats(
        since: Duration(minutes: 1),
      )
      ..held.add('NordCert');
    await signedIn(app);

    await app.tester.pump(const Duration(seconds: 5));

    expect(find.text('vor 01:00'), findsOneWidget);
  });

  testApp('one minute is said in the singular', (app) async {
    app.server.settings = app.server.settings.copyWith(roundMinutes: 1);
    await signedIn(app);

    expect(find.text('1 Minute'), findsOneWidget);
  });
}

const _desk = DeskHistory(
  right: 1,
  wrong: 0,
  expired: 0,
  reasonsRight: 0,
  reasons: 0,
);

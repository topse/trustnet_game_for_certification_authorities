import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> joined(
    TestApp app, {
    Size size = const Size(1000, 2400),
    double textScale = 1,
  }) async {
    setWindow(app.tester, size, textScale: textScale);
    await app.open('/');
    await app.enter('Firmenname', 'NordCert');
    await app.submit();
    await app.tap('WEITER');
    await app.serverChanges(() => app.server.completeOnboarding('NordCert'));
    await app.tap('VERSTANDEN');
  }

  Future<void> inRound(TestApp app, {Duration? untilHalftime}) =>
      app.serverChanges(
        () => app.server.game = status(
          GameState.round,
          untilHalftime: untilHalftime,
        ),
      );

  group('briefing', () {
    testApp('fills the screen until it is confirmed, with the time in sight', (
      app,
    ) async {
      await joined(app);
      app.server
        ..briefings = [briefing(1)]
        ..unreadBriefings = [1];
      await inRound(app);

      expect(find.text('DIENSTANWEISUNG NR. 1'), findsOneWidget);
      expect(find.text('Regeltext 1.'), findsOneWidget);
      expect(find.text('12:00'), findsOneWidget);
      expect(find.text('FIRMENPULT'), findsNothing);

      await app.tap('VERSTANDEN');

      expect(find.text('DIENSTANWEISUNG NR. 1'), findsNothing);
      expect(find.text('FIRMENPULT'), findsOneWidget);
    });

    testApp('can be read again, the newest first', (app) async {
      await joined(app);
      app.server.briefings = [briefing(1), briefing(2)];
      await inRound(app);

      await app.tap('DIENSTANWEISUNGEN');

      expect(
        app.tester.getTopLeft(find.text('DIENSTANWEISUNG NR. 2')).dy,
        lessThan(app.tester.getTopLeft(find.text('DIENSTANWEISUNG NR. 1')).dy),
      );
      await app.tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await app.tester.pumpAndSettle();
      expect(find.text('FIRMENPULT'), findsOneWidget);
    });

    testApp('says why it could not be confirmed', (app) async {
      await joined(app);
      app.server
        ..briefings = [briefing(1)]
        ..unreadBriefings = [1];
      await inRound(app);

      app.server.refuseNext = ApiErrorCode.actionNotPossible;
      await app.tap('VERSTANDEN');

      expect(find.textContaining('Das geht gerade nicht'), findsOneWidget);

      // It does not belong to what the next round brings.
      await app.serverChanges(() {
        app.server
          ..briefings = [briefing(1), briefing(2)]
          ..unreadBriefings = [1, 2]
          ..game = status(GameState.round, number: 2);
      });
      expect(find.textContaining('Das geht gerade nicht'), findsNothing);

      // Both sheets are confirmed up to the latest one.
      await app.tap('VERSTANDEN');
      expect(app.server.unreadBriefings, isEmpty);
    });
  });

  group('half time', () {
    const notice = 'Halbzeit – tauscht die Plätze';

    testApp('is said for ten seconds when the time is up', (app) async {
      await joined(app);
      // Shorter than the silence after which the client starts to poll.
      await inRound(app, untilHalftime: const Duration(seconds: 30));
      expect(find.textContaining(notice), findsNothing);

      await app.tester.pump(const Duration(seconds: 31));
      // One more frame: the desk has to be in sight first.
      await app.tester.pump();
      expect(find.textContaining(notice), findsOneWidget);
      expect(find.text('FIRMENPULT'), findsOneWidget);

      await app.tester.pump(const Duration(seconds: 10));
      expect(find.textContaining(notice), findsNothing);
    });

    testApp('is not said to a device that comes later', (app) async {
      await joined(app);
      await inRound(app);

      await app.tester.pump(const Duration(minutes: 7));

      expect(find.textContaining(notice), findsNothing);
    });

    testApp('starts its ten seconds once the desk is in sight', (app) async {
      await joined(app);
      app.server.briefings = [briefing(1)];
      await inRound(app, untilHalftime: const Duration(seconds: 30));
      await app.tap('DIENSTANWEISUNGEN');

      await app.tester.pump(const Duration(seconds: 36));
      await app.tap('SCHLIEßEN');
      await app.tester.pump(const Duration(seconds: 9));

      expect(find.textContaining(notice), findsOneWidget);
      await app.tester.pump(const Duration(seconds: 1));
      expect(find.textContaining(notice), findsNothing);
    });

    testApp('is not said once the round is over', (app) async {
      await joined(app);
      app.server.briefings = [briefing(1)];
      await inRound(app, untilHalftime: const Duration(seconds: 30));
      await app.tap('DIENSTANWEISUNGEN');
      await app.tester.pump(const Duration(seconds: 31));

      await app.serverChanges(
        () => app.server.game = status(GameState.settlement),
      );
      await app.tap('SCHLIEßEN');

      expect(find.textContaining(notice), findsNothing);
    });

    testApp('waits while the round is paused', (app) async {
      await joined(app);
      await inRound(app, untilHalftime: const Duration(minutes: 1));
      await app.serverChanges(
        () => app.server.game = status(
          GameState.round,
          untilHalftime: const Duration(minutes: 1),
          paused: true,
        ),
      );

      await app.tester.pump(const Duration(minutes: 2));

      expect(find.textContaining(notice), findsNothing);
    });
  });

  group('briefing case', () {
    JudgedBriefing judged(String id, {bool right = false}) => JudgedBriefing(
      id: id,
      subject: 'shop.$id.trustnet.game',
      verdict: Verdict.trusted,
      reason: null,
      right: right,
      resolution: resolution(chain: chainPicture('shop.$id.trustnet.game')),
      checklist: const [],
    );

    testApp('is marked, has no deadline and is resolved at once', (app) async {
      await joined(app);
      app.server
        ..gate = [
          GateSlot(connection: connectionCase('e', briefing: true)),
          const GateSlot(),
        ]
        ..judgements['e'] = judged('e');
      await inRound(app);

      expect(find.text('EINWEISUNG · VERBINDUNGSANFRAGE'), findsOneWidget);
      expect(find.byType(Counter), findsOneWidget, reason: 'only the round');

      await app.tap('EINWEISUNG · VERBINDUNGSANFRAGE');
      await app.tap('VERTRAUEN');

      expect(find.text('NICHT RICHTIG'), findsOneWidget);
      expect(
        find.text(
          'Richtig wäre: abweisen (Kette führt nicht zur TrustNet Root)',
        ),
        findsOneWidget,
      );
      expect(find.text('Die Kette endet nicht bei der Root.'), findsOneWidget);
      expect(find.text('KETTENBILD'), findsOneWidget);
      expect(find.text('Darauf kommt es an'), findsOneWidget);

      await app.tap('WEITER');

      expect(app.server.closedBriefings, ['e']);
      expect(find.text('NICHT RICHTIG'), findsNothing);
      expect(find.text('FIRMENPULT'), findsOneWidget);
    });

    testApp('shows its result first, however far the case was scrolled', (
      app,
    ) async {
      await joined(app);
      app.server
        ..gate = [
          GateSlot(connection: connectionCase('e', briefing: true)),
          const GateSlot(),
        ]
        ..judgements['e'] = judged('e');
      await inRound(app);
      setWindow(app.tester, const Size(1000, 768));
      await app.tester.pumpAndSettle();
      await app.tap('EINWEISUNG · VERBINDUNGSANFRAGE');

      // The verdict is at the end of the case.
      await app.tap('VERTRAUEN');

      final stamp = app.tester.getRect(find.text('NICHT RICHTIG'));
      final back = app.tester.getRect(find.text('ZURÜCK ZUM PULT'));
      expect(stamp.top, greaterThan(back.bottom));
      expect(stamp.bottom, lessThanOrEqualTo(768));
    });

    testApp('the place next to it waits for it to be closed', (app) async {
      await joined(app);
      app.server
        ..counter = [
          CounterSlot(request: requestCase('a', 'Müller GmbH', briefing: true)),
          const CounterSlot(),
        ]
        ..gate = [const GateSlot(), const GateSlot()];
      await inRound(app);

      expect(
        find.text('Nächster Vorgang kommt nach der Einweisung'),
        findsOneWidget,
      );
      expect(find.text('Nächster Vorgang kommt gleich'), findsNWidgets(2));
    });

    testApp('stays on the desk until it is closed, with its checklist', (
      app,
    ) async {
      await joined(app);
      app.server.counter = [
        const CounterSlot(
          briefing: JudgedBriefing(
            id: 'b',
            subject: 'www.b.trustnet.game',
            verdict: Verdict.issued,
            reason: null,
            right: true,
            resolution: CaseResolution(
              rightVerdict: 'ausstellen',
              explanation: ['Alles stimmt.'],
            ),
            checklist: [
              ChecklistItem(text: 'Name stimmt', passed: true),
              ChecklistItem(text: 'Kein CA-Recht', passed: false),
            ],
          ),
        ),
        const CounterSlot(),
      ];
      await inRound(app);

      await app.tap('Auflösung ansehen');

      expect(find.text('RICHTIG'), findsOneWidget);
      expect(find.text('Ihr habt ausgestellt.'), findsOneWidget);
      expect(find.text('Kein CA-Recht'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });
  });

  testApp('a complaint shows the chain of the rejected certificate', (
    app,
  ) async {
    await joined(app);
    await inRound(app);
    await app.serverChanges(
      () => app.server.complaints = [complaintCase('a', 'Müller GmbH')],
    );

    await app.tap('Müller GmbH · abgewiesen von SüdCert');

    expect(find.text('KETTENBILD'), findsOneWidget);
    expect(find.text('einwandfrei'), findsOneWidget);
  });

  testApp('the end of the round shows the settlement and keeps what was '
      'entered for a complaint', (app) async {
    const pasteLabel = 'Oder füge den PEM-Text des Zertifikats ein (Strg+V)';
    const card = 'Müller GmbH · abgewiesen von SüdCert';
    await joined(app);
    app.server
      ..complaints = [complaintCase('a', 'Müller GmbH')]
      ..settlements = [roundSettlement(1)];
    await inRound(app);
    await app.tap(card);
    await app.enter(pasteLabel, 'halb fertig');

    await app.serverChanges(
      () => app.server.game = status(GameState.settlement),
    );

    expect(find.text('Rang 2 von 5'), findsOneWidget);
    expect(find.textContaining('Die Runde ist vorbei'), findsOneWidget);
    expect(
      find.text(
        'Noch offene Reklamationen (Müller GmbH) könnt ihr in der nächsten '
        'Runde beheben.',
      ),
      findsOneWidget,
    );

    await app.serverChanges(
      () => app.server.game = status(GameState.round, number: 2),
    );
    expect(find.textContaining('Die Runde ist vorbei'), findsNothing);
    await app.tap(card);

    expect(app.entered(pasteLabel), 'halb fertig');
  });

  testApp('after the game nothing is left for a next round', (app) async {
    await joined(app);
    app.server.complaints = [complaintCase('a', 'Müller GmbH')];
    await inRound(app);
    await app.tap('Müller GmbH · abgewiesen von SüdCert');

    await app.serverChanges(() {
      app.server
        ..standings = const FinalStandings(
          result: ClassResult.stable,
          trust: 90,
          ranking: [],
        )
        ..game = status(GameState.ended);
    });

    expect(find.text('DAS NETZ IST STABIL.'), findsOneWidget);
    expect(find.textContaining('nächsten Runde'), findsNothing);
  });

  group('settlement', () {
    Future<void> settled(TestApp app) async {
      app.server.settlements = [
        roundSettlement(
          1,
          cases: [
            settledCase('a'),
            settledCase('b', right: false, points: -5, damage: 8),
            settledCase(
              'c',
              desk: Desk.counter,
              verdict: Verdict.refused,
              refusalReason: RefusalReason.namespace,
              why: resolution(rightVerdict: 'ausstellen'),
            ),
          ],
        ),
      ];
      await app.serverChanges(
        () => app.server.game = status(GameState.settlement),
      );
    }

    testApp('shows the figures and every verdict, wrong ones open', (
      app,
    ) async {
      await joined(app);
      await settled(app);

      expect(find.text('Punkte in dieser Runde: +20'), findsOneWidget);
      expect(find.text('Punktestand: 45'), findsOneWidget);
      expect(find.text('Rang 2 von 5'), findsOneWidget);
      expect(find.text('Netzvertrauen vorher: 100'), findsOneWidget);
      expect(find.text('VERTRAUT'), findsNWidgets(2));
      expect(find.text('ABGELEHNT'), findsOneWidget);
      expect(
        find.text('Euer Grund: Name liegt außerhalb unseres Namensraums'),
        findsOneWidget,
      );
      expect(find.text('FALSCH'), findsOneWidget);
      expect(find.text('Punkte: -5 · Schaden für das Netz: 8'), findsOneWidget);
      // Only the wrong one.
      expect(find.text('KETTENBILD'), findsOneWidget);
      expect(
        find.text(
          'Eure Zertifikate bei anderen Firmen: 3-mal vertraut, 1-mal '
          'abgewiesen.',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Die nächste Runde startet die Spielleitung.'),
        findsOneWidget,
      );
    });

    testApp('does not promise another round after the last one', (app) async {
      await joined(app);
      await app.serverChanges(
        () => app.server.game = const GameStatus(
          state: GameState.settlement,
          round: RoundStatus(number: 4, topic: 'Sperrung', last: true),
        ),
      );

      expect(find.textContaining('nächste'), findsNothing);
      expect(find.textContaining('Das war die letzte Runde.'), findsOneWidget);
    });

    testApp('shows an urgent notice with its list, the number marked', (
      app,
    ) async {
      await joined(app);
      app.server.settlements = [
        roundSettlement(
          1,
          cases: [
            settledCase(
              'n',
              desk: Desk.counter,
              notice: true,
              right: false,
              verdict: Verdict.revoked,
              why: CaseResolution(
                rightVerdict: 'sperren',
                explanation: const ['Die Sperrliste kam spät.'],
                certificate: certificate('shop.x.trustnet.game', isCa: false),
                revocationList: revocationList(['1B:22', '4A:01']),
              ),
            ),
          ],
        ),
      ];

      await app.serverChanges(
        () => app.server.game = status(GameState.settlement),
      );

      expect(find.text('Schalter · Eilmeldung'), findsOneWidget);
      expect(find.text('GESPERRT'), findsOneWidget);
      expect(
        find.ancestor(of: find.text('4A:01'), matching: find.byType(Highlight)),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: find.text('1B:22'), matching: find.byType(Highlight)),
        findsNothing,
      );
    });

    testApp('fits a marked serial number into 480 pixels', (app) async {
      await joined(app, size: const Size(480, 768), textScale: 2);
      app.server.settlements = [
        roundSettlement(
          1,
          cases: [
            settledCase(
              'n',
              desk: Desk.counter,
              notice: true,
              right: false,
              verdict: Verdict.expired,
              why: CaseResolution(
                rightVerdict: 'sperren',
                explanation: const ['Die Sperrliste fehlt.'],
                certificate: certificate('shop.x.trustnet.game', isCa: false),
                revocationList: revocationList(['4A:01']),
              ),
            ),
          ],
        ),
      ];

      await app.serverChanges(
        () => app.server.game = status(GameState.settlement),
      );

      expect(find.text('NOCH OFFEN'), findsOneWidget);
      await app.tester.ensureVisible(find.byType(Highlight));
      await app.tester.pumpAndSettle();
    });

    testApp('opens a right verdict on request', (app) async {
      await joined(app);
      await settled(app);

      await app.tester.ensureVisible(find.text('AUFLÖSUNG ZEIGEN').first);
      await app.tester.tap(find.text('AUFLÖSUNG ZEIGEN').first);
      await app.tester.pumpAndSettle();

      expect(find.text('KETTENBILD'), findsNWidgets(2));
    });

    testApp('says why it could not be fetched and fetches again', (app) async {
      await joined(app);
      app.server
        ..settlements = [roundSettlement(1)]
        ..refuseSettlements = ApiErrorCode.actionNotPossible;
      await app.serverChanges(
        () => app.server.game = status(GameState.settlement),
      );

      expect(find.textContaining('Das geht gerade nicht'), findsOneWidget);
      expect(find.text('Rang 2 von 5'), findsNothing);

      app.server.refuseSettlements = null;
      await app.tap('NOCH EINMAL VERSUCHEN');

      expect(find.text('Rang 2 von 5'), findsOneWidget);
      expect(find.textContaining('Das geht gerade nicht'), findsNothing);
    });

    testApp('leaves the onboarding open to a company without its CA', (
      app,
    ) async {
      await joined(app);
      app.server.onboarding.remove('NordCert');
      await app.serverChanges(
        () => app.server.game = status(GameState.settlement),
      );

      expect(find.text('BETRIEBSAUFNAHME'), findsOneWidget);
    });

    testApp('fits a narrow window with large text', (app) async {
      await joined(app, size: const Size(480, 800), textScale: 2);
      await settled(app);

      expect(app.tester.takeException(), isNull);
      expect(find.text('FALSCH'), findsOneWidget);
    });
  });

  testApp('the final standings give access to every round', (app) async {
    await joined(app);
    app.server
      ..settlements = [
        roundSettlement(1),
        roundSettlement(1, cases: [settledCase('a')]),
      ]
      ..standings = const FinalStandings(
        result: ClassResult.damaged,
        trust: 55,
        ranking: [
          RankedCompany(rank: 1, name: 'HanseKey', points: 60, previousRank: 2),
          RankedCompany(rank: 2, name: 'NordCert', points: 45, previousRank: 1),
        ],
      );
    await app.serverChanges(() => app.server.game = status(GameState.ended));

    expect(find.text('DAS NETZ IST ANGESCHLAGEN.'), findsOneWidget);
    expect(
      find.text('Ihr seid auf Rang 2 von 2 mit 45 Punkten.'),
      findsOneWidget,
    );
    expect(find.text('2. NordCert (ihr)'), findsOneWidget);
    expect(find.text('ABRECHNUNG RUNDE 1'), findsOneWidget);

    await app.tap('ABRECHNUNG RUNDE 1 (2. DURCHLAUF)');

    expect(find.text('EURE URTEILE'), findsOneWidget);
    expect(find.text('VERTRAUT'), findsOneWidget);
  });
}

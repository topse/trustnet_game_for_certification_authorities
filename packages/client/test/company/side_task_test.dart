import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';

void main() {
  setUpAll(loadFonts);

  /// A founded, operational company at its desk in a running round.
  Future<void> atDesk(TestApp app, {SideTaskView? task}) async {
    setWindow(app.tester, const Size(1000, 1600));
    app.server.sideTask = task;
    await app.open('/');
    await app.enter('Firmenname', 'NordCert');
    await app.submit();
    await app.tap('WEITER');
    await app.serverChanges(() {
      app.server
        ..completeOnboarding('NordCert')
        ..game = status(GameState.round);
    });
  }

  testApp('choices are sent at once and the answer can be handed in', (
    app,
  ) async {
    app.server.sideTaskResolution = keyResolution;
    await atDesk(app, task: sideTaskView());
    await app.tap('Sonderauftrag: Schlüsselwahl · +10 Punkte');

    await app.tester.tap(find.text('PRIVATER SCHLÜSSEL').first);
    await app.tester.pumpAndSettle();
    await app.tester.tap(find.text('PRIVATER SCHLÜSSEL').last);
    await app.tester.pumpAndSettle();
    await app.tap('ABGEBEN');

    expect(app.server.sideTaskChoices.map((c) => (c.row, c.choice)), [
      (0, 0),
      (1, 0),
    ]);
    expect(app.server.sideTaskSubmissions.single.answer, [0, 0]);
    expect(find.text('NICHT GELÖST'), findsOneWidget);
    expect(find.text('Richtig ist: öffentlicher Schlüssel'), findsOneWidget);
    expect(find.text('Geprüft wird öffentlich.'), findsOneWidget);
  });

  testApp('leaving it alone is confirmed first', (app) async {
    await atDesk(app, task: sideTaskView());
    await app.tap('Sonderauftrag: Schlüsselwahl · +10 Punkte');

    await app.tap('LIEGEN LASSEN');
    expect(app.server.sideTaskDismissals, isEmpty);
    await app.tapInDialog('LIEGEN LASSEN');

    expect(app.server.sideTaskDismissals, ['task']);
    expect(find.textContaining('Sonderauftrag'), findsNothing);
  });

  testApp('says so when the open task disappears', (app) async {
    await atDesk(app, task: sideTaskView());
    await app.tap('Sonderauftrag: Schlüsselwahl · +10 Punkte');

    await app.serverChanges(() => app.server.sideTask = null);

    expect(
      find.text('Hinweis: Euer Team hat den Sonderauftrag liegen lassen.'),
      findsOneWidget,
    );
  });

  testApp('a held company is told and cannot hand in', (app) async {
    await atDesk(app, task: sideTaskView(answer: const [0, 1]));

    await app.serverChanges(() => app.server.held.add('NordCert'));

    expect(
      find.textContaining('Die Spielleitung hat eure Firma angehalten'),
      findsOneWidget,
    );
    await app.tap('Sonderauftrag: Schlüsselwahl · +10 Punkte');
    await app.tap('ABGEBEN');
    expect(app.server.sideTaskSubmissions, isEmpty);
  });

  testApp('a hint is bought level by level', (app) async {
    app.server.counter = [
      CounterSlot(
        request: requestCase(
          'a',
          'Müller GmbH',
          hints: const Hints(texts: [], nextPrice: 2),
        ),
      ),
      const CounterSlot(),
    ];
    await atDesk(app);
    await app.tap('Müller GmbH · TLS-Server');

    await app.tap('HINWEIS (KOSTET 2 PUNKTE)');

    expect(app.server.boughtHints.single.level, 1);
    expect(find.text('1. Hinweis Stufe 1'), findsOneWidget);
  });
}

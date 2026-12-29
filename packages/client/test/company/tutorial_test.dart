import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';
import '../support/files.dart';

const pem = '-----BEGIN CERTIFICATE-----\nabc\n';
const certificateLabel = 'Oder füge den PEM-Text des Zertifikats ein (Strg+V)';
const opening = 'TUTORIAL UND WERKBANK';

/// A run at a station; [stage] tells the runs of a test apart.
StationRun run({
  int stage = 1,
  int step = 0,
  String? instruction,
  String? remark,
  StationChoice? choice,
  List<StationAction> actions = const [],
  bool contentOrigin = false,
  bool signatureShown = false,
  String? lock,
  String? digestOfContent,
  OpenedSignature? opened,
  bool tampered = false,
  bool finished = false,
  String? lesson,
  int? pointsEarned,
}) => StationRun(
  stage: stage,
  step: step,
  stepCount: 5,
  introduction: 'Einleitung.',
  certificate: certificate('Übungs-CA', isCa: false, issuer: 'Übungs-Root'),
  signatureShown: signatureShown,
  tampered: tampered,
  possibleActions: [...actions, StationAction.start],
  finished: finished,
  instruction: instruction,
  remark: remark,
  choice: choice,
  contentOrigin: contentOrigin,
  signature: signatureShown ? '6b02e19c7f4a11226b02e19c7f4a1122' : null,
  lock: lock,
  digestOfContent: digestOfContent,
  opened: opened,
  lesson: lesson,
  pointsEarned: pointsEarned,
);

void main() {
  setUpAll(loadFonts);
  late FakeFilePicker picker;
  setUp(() => picker = FakeFilePicker());

  const all = [
    TutorialStep.database,
    TutorialStep.keyPair,
    TutorialStep.practiceRoot,
    TutorialStep.subCaRequest,
    TutorialStep.subCa,
    TutorialStep.serverCertificate,
    TutorialStep.revocation,
  ];

  Future<void> founded(
    TestApp app, {
    GameState state = GameState.tutorial,
    int passed = 0,
    Size size = const Size(1000, 2400),
    double textScale = 1,
  }) async {
    setWindow(app.tester, size, textScale: textScale);
    app.server
      ..game = status(state)
      ..tutorialDone['NordCert'] = all.sublist(0, passed);
    await app.open('/');
    await app.enter('Firmenname', 'NordCert');
    await app.submit();
    await app.tap('WEITER');
  }

  Future<void> choose(TestApp app, String content) async {
    picker.choose('datei.pem', utf8.encode(content));
    await app.tap('DATEI AUSWÄHLEN');
  }

  Future<void> openStation(TestApp app, Station station) async {
    final button = find.text('STATION ÖFFNEN').at(station.index);
    await app.tester.ensureVisible(button);
    await app.tester.pumpAndSettle();
    await app.tester.tap(button);
    await app.tester.pumpAndSettle();
  }

  bool hasFocus(Finder finder) {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context == null) return false;
    final target = finder.evaluate().single;
    var found = context == target;
    context.visitAncestorElements((element) {
      found = found || element == target;
      return !found;
    });
    return found;
  }

  Future<void> tabTo(TestApp app, Finder target) async {
    for (var i = 0; i < 40 && !hasFocus(target); i++) {
      await app.tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await app.tester.pump();
    }
    expect(hasFocus(target), isTrue);
  }

  Future<void> enter(TestApp app) async {
    await app.tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await app.tester.pumpAndSettle();
  }

  Finder answer(String text) =>
      find.ancestor(of: find.text(text), matching: find.byType(Pressable));

  group('the steps', () {
    testApp('start with the first one open and the later ones locked', (
      app,
    ) async {
      await founded(app);

      expect(find.textContaining('1. Menü „Datei“'), findsOneWidget);
      expect(find.text('offen'), findsNWidgets(2));
      expect(find.text('gesperrt'), findsNWidgets(6));
      expect(
        find.text('Zuerst kommt Schritt 0.1 „Neue Datenbank anlegen“.'),
        findsNWidgets(6),
      );
      expect(find.text('+5 Punkte ohne Fehlgriff'), findsNWidgets(2));
    });

    testApp('the first is confirmed, and the second warns about the key', (
      app,
    ) async {
      await founded(app);
      await app.tap('ERLEDIGT');

      expect(app.server.handedIn.single.step, TutorialStep.database);
      expect(app.server.handedIn.single.content, isNull);
      expect(find.textContaining('Schritt 0.1 ist bestanden.'), findsOneWidget);
      expect(find.text('bestanden'), findsOneWidget);

      await app.tap('WEITER ZU SCHRITT 0.2');

      expect(
        find.textContaining('Der private Schlüssel verlässt die Stelle nie'),
        findsOneWidget,
      );
    });

    testApp('a rejected file is explained in the words of XCA, then accepted', (
      app,
    ) async {
      await founded(app, passed: 2);
      app.server.tutorialFaults = const [TutorialFault.notACa];
      await choose(app, pem);

      expect(find.textContaining('fehlt „CA:TRUE“'), findsOneWidget);
      expect(
        find.textContaining('„Alles übernehmen“ (Apply all) an.'),
        findsOneWidget,
      );

      expect(find.textContaining('(Apply all)'), findsOneWidget);

      app.server.tutorialFaults = const [];
      await choose(app, pem);

      expect(app.server.handedIn.last.content, base64Encode(utf8.encode(pem)));
      expect(find.textContaining('fehlt „CA:TRUE“'), findsNothing);
      expect(find.textContaining('Schritt 0.3 ist bestanden.'), findsOneWidget);
    });

    testApp('says what is noted about an accepted file', (app) async {
      await founded(app, passed: 5);
      expect(find.text('Zusatzaufgabe (freiwillig)'), findsOneWidget);
      app.server.tutorialNotes = const [TutorialNote.hasFurtherName];
      await choose(app, pem);

      expect(find.textContaining('Zusatzaufgabe erledigt'), findsOneWidget);
    });

    testApp('a private key is not sent', (app) async {
      await founded(app, passed: 1);
      await choose(app, '-----BEGIN PRIVATE KEY-----\nabc\n');

      expect(app.server.handedIn, isEmpty);
      expect(
        find.textContaining('enthält einen privaten Schlüssel'),
        findsOneWidget,
      );
    });

    testApp('shows the help on request', (app) async {
      await founded(app, passed: 2);
      expect(find.textContaining('Fehlt „CA:TRUE“'), findsNothing);

      await app.tap('HILFE ANZEIGEN');
      expect(find.textContaining('Fehlt „CA:TRUE“'), findsOneWidget);
    });

    testApp('a passed one can be handed in again, naming what follows', (
      app,
    ) async {
      await founded(app, passed: 4);
      await app.tap('0.3 Root-Zertifikat (selbstsigniert)');
      expect(find.byType(TextField), findsNothing);

      await app.tap('NEU EINREICHEN');
      expect(
        find.textContaining('die Schritte danach bis 0.7 wieder offen'),
        findsOneWidget,
      );

      await app.enter(certificateLabel, pem);
      await app.tap('TEXT EINREICHEN');

      expect(app.server.handedIn.single.step, TutorialStep.practiceRoot);
      expect(find.text('bestanden'), findsNWidgets(3));
    });

    testApp('keeps what was entered while the game moves on', (app) async {
      await founded(app, passed: 2);
      await app.enter(certificateLabel, pem);
      await app.serverChanges(() => app.server.points = 5);

      expect(app.entered(certificateLabel), pem);
    });

    testApp('works by keyboard', (app) async {
      await founded(app);
      await tabTo(app, find.widgetWithText(AppButton, 'ERLEDIGT'));
      await enter(app);

      expect(app.server.handedIn, hasLength(1));
      expect(
        hasFocus(find.widgetWithText(AppButton, 'WEITER ZU SCHRITT 0.2')),
        isTrue,
      );
    });

    testApp('the one shown stays when the partner passes it', (app) async {
      await founded(app, passed: 2);
      await app.serverChanges(
        () => app.server.tutorialDone['NordCert'] = all.sublist(0, 3),
      );

      expect(find.textContaining('Schritt 0.3 ist bestanden.'), findsOneWidget);
      expect(find.textContaining('„SubCA-Schluessel'), findsNothing);
      expect(find.textContaining('(SubCA-Schluessel)'), findsNothing);
      await app.tap('WEITER ZU SCHRITT 0.4');
      expect(find.textContaining('(SubCA-Schluessel)'), findsOneWidget);
    });

    for (final (passed, station, step, letter) in [
      (5, Station.sign, '0.6', 'A'),
      (6, Station.verify, '0.7', 'B'),
    ]) {
      testApp('after its certificate station $letter comes first', (app) async {
        await founded(app, passed: passed - 1);
        await choose(app, pem);
        final toStation = 'WEITER ZU WERKBANK-STATION $letter';

        AppButton button(String label) =>
            app.tester.widget(find.widgetWithText(AppButton, label));
        expect(button(toStation).primary, isTrue);
        expect(button('WEITER ZU SCHRITT $step').primary, isFalse);
        expect(hasFocus(find.widgetWithText(AppButton, toStation)), isTrue);

        await enter(app);
        expect(
          hasFocus(
            find.widgetWithText(AppButton, 'STATION ÖFFNEN').at(station.index),
          ),
          isTrue,
        );

        await app.serverChanges(
          () => app.server.completedStations.add(station),
        );
        expect(find.text(toStation), findsNothing);
        expect(button('WEITER ZU SCHRITT $step').primary, isTrue);
      });
    }

    testApp('handing in again puts the focus on the file button', (app) async {
      await founded(app, passed: 3);
      await app.tap('0.3 Root-Zertifikat (selbstsigniert)');
      await app.tap('NEU EINREICHEN');

      expect(
        hasFocus(find.widgetWithText(AppButton, 'DATEI AUSWÄHLEN')),
        isTrue,
      );
    });

    testApp('fits 800 pixels with text twice the size', (app) async {
      await founded(app, passed: 2, size: const Size(800, 900), textScale: 2);

      expect(app.tester.takeException(), isNull);
    });
  });

  group('the stations', () {
    const question = 'Welcher Schlüssel steht im Inhalt?';
    const answers = ['der private', 'der öffentliche'];

    testApp('are started by opening them and lead through a miss', (app) async {
      app.server.onStation = (click) => switch (click) {
        StationRequest(action: StationAction.start) => run(
          choice: const StationChoice(question: question, answers: answers),
          contentOrigin: true,
        ),
        StationRequest(answer: 0) => run(
          stage: 2,
          contentOrigin: true,
          choice: const StationChoice(
            question: question,
            answers: answers,
            miss: StationMiss(answer: 0, explanation: 'Der bleibt geheim.'),
          ),
        ),
        StationRequest(answer: 1) => run(
          stage: 3,
          contentOrigin: true,
          choice: const StationChoice(
            question: question,
            answers: answers,
            right: 1,
          ),
          actions: [StationAction.next],
        ),
        _ => run(
          stage: 4,
          step: 4,
          finished: true,
          lesson: 'Merke dir das.',
          pointsEarned: 5,
        ),
      };
      await founded(app);
      await openStation(app, Station.sign);

      expect(app.server.stationRequests.single.action, StationAction.start);
      expect(find.text(question), findsOneWidget);
      expect(find.text('AUS DEM ANTRAG ÜBERNOMMEN'), findsOneWidget);
      expect(find.text('NOCH EINMAL'), findsNothing);
      expect(find.text('VON VORN BEGINNEN'), findsOneWidget);

      await app.tap('der private');
      expect(find.textContaining('Der bleibt geheim.'), findsOneWidget);
      expect(app.server.stationRequests.last.stage, 1);

      await app.tap('der öffentliche');
      expect(find.text('Richtig: der öffentliche'), findsOneWidget);
      expect(find.textContaining('Der bleibt geheim.'), findsNothing);

      await app.tap('WEITER');
      expect(app.server.stationRequests.last.action, StationAction.next);
      expect(app.server.stationRequests.last.stage, 3);
      expect(find.textContaining('Station bestanden'), findsOneWidget);
      expect(find.textContaining('+5 Punkte'), findsWidgets);
      expect(find.text('Merke dir das.'), findsOneWidget);
      expect(find.text('NOCH EINMAL'), findsOneWidget);
      expect(find.text('VON VORN BEGINNEN'), findsNothing);
    });

    testApp('keep the focus over misses and move it on', (app) async {
      const three = ['eins', 'zwei', 'drei'];
      StationChoice choice({int? right, int? miss}) => StationChoice(
        question: question,
        answers: three,
        right: right,
        miss: miss == null
            ? null
            : StationMiss(answer: miss, explanation: 'Nein $miss.'),
      );
      app.server.onStation = (click) => switch (click) {
        StationRequest(action: StationAction.start) => run(choice: choice()),
        StationRequest(answer: 2) => run(
          stage: click.stage + 1,
          choice: choice(right: 2),
          actions: [StationAction.next],
        ),
        StationRequest(answer: final miss?) => run(
          stage: click.stage + 1,
          choice: choice(miss: miss),
        ),
        _ => run(
          stage: click.stage + 1,
          step: 1,
          instruction: 'Ändere den Inhalt.',
          choice: choice(),
          actions: [StationAction.tamper],
        ),
      };
      await founded(app);
      await openStation(app, Station.sign);
      expect(hasFocus(answer('eins')), isTrue);

      await enter(app);
      expect(hasFocus(answer('eins')), isTrue);
      await tabTo(app, answer('zwei'));
      await enter(app);
      expect(find.textContaining('Nein 1.'), findsOneWidget);
      expect(hasFocus(answer('zwei')), isTrue);

      await tabTo(app, answer('drei'));
      await enter(app);
      final next = find.widgetWithText(AppButton, 'WEITER');
      expect(hasFocus(next), isTrue);

      await enter(app);
      expect(hasFocus(answer('eins')), isTrue);
    });

    testApp('fit 800 pixels with text twice the size', (app) async {
      app.server.stationRuns[Station.verify] = run(
        instruction: 'Vergleiche die beiden Prüfsummen miteinander.',
        contentOrigin: true,
        signatureShown: true,
        lock: 'privater Schlüssel der Root, liegt nur in deinem XCA',
        digestOfContent: digest,
        opened: const OpenedSignature(
          keyName: 'Übungs-Root',
          raw: digest,
          digest: digest,
        ),
        tampered: true,
        choice: const StationChoice(question: question, answers: answers),
        actions: [StationAction.restore],
      );
      await founded(app, size: const Size(800, 900), textScale: 2);
      await openStation(app, Station.verify);

      expect(app.tester.takeException(), isNull);
      expect(find.text('ALLE FELDER DES ECHTEN ZERTIFIKATS'), findsOneWidget);
    });

    testApp('introduce only the first step, and A shows the key', (app) async {
      app.server.stationRuns[Station.sign] = run(instruction: 'Los.');
      await founded(app);
      await openStation(app, Station.sign);
      const key = 'Öffentlicher Schlüssel (Kennung)';

      expect(find.text('Einleitung.'), findsOneWidget);
      expect(find.text(key), findsOneWidget);
      SegmentBar bar() => app.tester.widget(find.byType(SegmentBar));
      expect(bar().fill, Palette.green);

      await app.serverChanges(
        () => app.server.stationRuns[Station.sign] = run(
          stage: 2,
          step: 1,
          instruction: 'Weiter.',
        ),
      );

      expect(find.text('Einleitung.'), findsNothing);
      expect(find.text(key), findsOneWidget);
    });

    testApp('B does not show the key in its content', (app) async {
      app.server.stationRuns[Station.verify] = run(instruction: 'Los.');
      await founded(app);
      await openStation(app, Station.verify);

      expect(find.text('Öffentlicher Schlüssel (Kennung)'), findsNothing);
    });

    testApp('open a signature and mark what was tampered with', (app) async {
      app.server.stationRuns[Station.verify] = run(
        instruction: 'Ändere den Inhalt.',
        signatureShown: true,
        opened: const OpenedSignature(keyName: 'Übungs-Root', raw: 'ab12'),
        actions: [StationAction.tamper],
      );
      app.server.onStation = (click) => run(
        stage: 2,
        instruction: 'Bilde die Prüfsumme.',
        signatureShown: true,
        tampered: true,
        digestOfContent: '00$digest',
        opened: const OpenedSignature(
          keyName: 'Übungs-CA',
          raw: digest,
          digest: digest,
        ),
        actions: [StationAction.restore],
      );
      await founded(app);
      await openStation(app, Station.verify);

      expect(app.server.stationRequests, isEmpty);
      expect(find.text('kein lesbares Ergebnis'), findsOneWidget);
      expect(
        find.text('öffentlicher Schlüssel von Übungs-Root'),
        findsOneWidget,
      );

      await app.tap('INHALT VERÄNDERN');

      expect(find.text('verändert'), findsOneWidget);
      expect(find.text('Ja'), findsOneWidget);
      expect(find.text('VERSCHIEDEN'), findsOneWidget);
      expect(find.text('ZURÜCKSETZEN'), findsOneWidget);
    });

    testApp('show the present state after a click that came too late', (
      app,
    ) async {
      app.server.stationRuns[Station.sign] = run(
        instruction: 'Berechne.',
        actions: [StationAction.computeDigest],
      );
      await founded(app);
      await openStation(app, Station.sign);
      // The partner was quicker, and this device has not heard of it yet.
      app.server.stationRuns[Station.sign] = run(
        stage: 2,
        instruction: 'Weiter geht es.',
        digestOfContent: digest,
        actions: [StationAction.next],
      );

      await app.tap('PRÜFSUMME BERECHNEN');

      expect(find.text('Weiter geht es.'), findsOneWidget);
      expect(find.textContaining('Fehler'), findsNothing);
    });

    testApp('are reachable between the rounds and go when one starts', (
      app,
    ) async {
      app.server.completedStations.add(Station.sign);
      app.server.stationRuns[Station.sign] = run(instruction: 'Berechne.');
      app.server.completeOnboarding('NordCert');
      await founded(app, state: GameState.ready);
      await app.tap(opening);

      expect(find.text('erledigt'), findsOneWidget);
      await openStation(app, Station.sign);
      expect(find.text('Berechne.'), findsOneWidget);

      await app.serverChanges(() => app.server.game = status(GameState.round));

      expect(find.byType(AppDialog), findsNothing);
      expect(find.text('ZURÜCK'), findsNothing);
      expect(find.text(opening), findsNothing);
    });

    testApp('lead back to the page they were opened from', (app) async {
      app.server.completeOnboarding('NordCert');
      await founded(app, state: GameState.settlement);
      await app.tap(opening);
      await app.tap('ZURÜCK');

      expect(find.text(opening), findsOneWidget);
      expect(find.text('0.1 Neue Datenbank anlegen'), findsNothing);
    });
  });
}

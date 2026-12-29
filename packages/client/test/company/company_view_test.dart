import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';

const nameField = 'Firmenname';
const codeField = 'Beitrittscode (6 Ziffern)';

void main() {
  setUpAll(loadFonts);

  Future<void> founded(TestApp app) async {
    await app.open('/');
    await app.enter(nameField, 'NordCert');
    await app.submit();
    await app.tap('WEITER');
  }

  testApp('offers to found a company or to join one', (app) async {
    await app.open('/');

    expect(find.byType(TitleLettering), findsOneWidget);
    expect(find.text('NEUE FIRMA GRÜNDEN'), findsOneWidget);
    expect(find.text('EINER FIRMA BEITRETEN'), findsOneWidget);
    expect(find.text('XCA 2.9.0 HERUNTERLADEN'), findsNothing);
  });

  testApp('the joining screen appears in every game state', (app) async {
    for (final state in GameState.values) {
      app.server.game = status(state);
      await app.open('/');

      expect(find.text('NEUE FIRMA GRÜNDEN'), findsOneWidget, reason: '$state');
    }
  });

  testApp('offers XCA when the server has it', (app) async {
    app.server.xcaAvailable = true;
    await app.open('/');

    await app.tap('XCA 2.9.0 HERUNTERLADEN');

    expect(app.browser.xcaDownloads, 1);
  });

  testApp('founding shows what the team needs to know', (app) async {
    await app.open('/');

    await app.enter(nameField, 'NordCert');
    await app.tap('FIRMA GRÜNDEN');

    expect(find.text('NordCert'), findsOneWidget);
    expect(find.text('Kürzel: nordcert'), findsOneWidget);
    expect(find.text('Namensraum: nordcert.trustnet.game'), findsOneWidget);
    expect(find.text('482913'), findsOneWidget);
    expect(
      find.text('Mit diesem Code meldet sich dein Teampartner an.'),
      findsOneWidget,
    );

    await app.tap('WEITER');

    expect(find.text('LOBBY'), findsOneWidget);
    expect(find.text('482913'), findsNothing);
  });

  testApp('the company name in the header opens the join code', (app) async {
    await founded(app);

    await app.tap('NORDCERT');
    expect(find.text('482913'), findsOneWidget);

    await app.tap('NORDCERT');
    expect(find.text('482913'), findsNothing);
  });

  group('leaving the company', () {
    const vanishes =
        'Kein anderes Gerät ist bei „NordCert“ angemeldet. Wenn du die Firma '
        'verlässt, verschwindet sie, und ihr Name wird wieder frei.';

    testApp('is possible right after founding by mistake', (app) async {
      final code = app.server.found('SüdCert');
      await app.open('/');
      await app.enter(nameField, 'NordCert');
      await app.submit();

      await app.tap('FIRMA VERLASSEN');
      expect(find.text(vanishes), findsOneWidget);
      await app.tapInDialog('FIRMA VERLASSEN');

      expect(find.text('NEUE FIRMA GRÜNDEN'), findsOneWidget);
      expect(find.textContaining('Anmeldung nicht mehr'), findsNothing);

      await app.enter(codeField, code);
      await app.submit();
      expect(find.text('SÜDCERT'), findsOneWidget);
    });

    testApp('lasts beyond a reload', (app) async {
      await founded(app);
      await app.tap('NORDCERT');
      await app.tap('FIRMA VERLASSEN');
      await app.tapInDialog('FIRMA VERLASSEN');

      await app.open('/');

      expect(find.text('NEUE FIRMA GRÜNDEN'), findsOneWidget);
      expect(find.textContaining('Anmeldung nicht mehr'), findsNothing);
    });

    testApp('names the code when the company stays', (app) async {
      await founded(app);
      await app.serverChanges(
        () => app.server.companyTokens['partner'] = 'NordCert',
      );
      await app.tap('NORDCERT');

      await app.tap('FIRMA VERLASSEN');

      expect(
        find.text(
          '„NordCert“ bleibt bestehen. Mit dem Beitrittscode 482913 kannst du '
          'wieder beitreten.',
        ),
        findsOneWidget,
      );

      // The partner leaves while the question is open.
      await app.serverChanges(() => app.server.companyTokens.remove('partner'));
      expect(find.text(vanishes), findsOneWidget);
    });

    testApp('can be cancelled with the keyboard', (app) async {
      await founded(app);
      await app.tap('NORDCERT');
      await app.tap('FIRMA VERLASSEN');

      await app.tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await app.tester.pumpAndSettle();

      expect(find.text(vanishes), findsNothing);
      expect(find.text('LOBBY'), findsOneWidget);
      expect(
        app.server.requests,
        isNot(contains('POST ${ApiPaths.leaveCompany}')),
      );
    });

    testApp('without a connection keeps the company and says so', (app) async {
      await founded(app);
      await app.tap('NORDCERT');
      await app.tap('FIRMA VERLASSEN');

      app.server.online = false;
      await app.tapInDialog('FIRMA VERLASSEN');

      expect(find.text('LOBBY'), findsOneWidget);
      expect(find.textContaining('Fehler: Keine Verbindung'), findsOneWidget);
    });
  });

  testApp('a second device joins with the code', (app) async {
    final code = app.server.found('NordCert');
    await app.open('/');

    await app.enter(codeField, code);
    await app.submit();

    expect(find.text('LOBBY'), findsOneWidget);
    expect(find.text('NORDCERT'), findsOneWidget);
  });

  testApp('a refused name is explained at the field and kept', (app) async {
    const texts = {
      ApiErrorCode.companyNameLength:
          'Der Name muss 2 bis 24 Zeichen lang sein.',
      ApiErrorCode.companyNameReserved:
          'Namen, die mit „TrustNet“ beginnen, sind nicht erlaubt. Wähle '
          'einen anderen.',
      ApiErrorCode.companyNameUnusable:
          'Aus diesem Namen lässt sich kein Kürzel bilden. Nimm mindestens '
          'zwei Buchstaben oder Ziffern.',
      ApiErrorCode.companyNameTaken:
          'Diesen Namen gibt es schon. Wähle einen anderen.',
    };
    await app.open('/');
    await app.enter(nameField, 'TrustNet AG');

    for (final MapEntry(key: code, value: text) in texts.entries) {
      app.server.refuseNext = code;
      await app.submit();

      expect(
        find.descendant(
          of: find.ancestor(
            of: app.field(nameField),
            matching: find.byType(AppTextField),
          ),
          matching: find.text('Fehler: $text'),
        ),
        findsOneWidget,
      );
      expect(app.entered(nameField), 'TrustNet AG');
    }
  });

  testApp('an unknown code is explained at the field and kept', (app) async {
    await app.open('/');

    await app.enter(codeField, '111111');
    await app.tap('BEITRETEN');

    expect(
      find.text(
        'Fehler: Zu diesem Code gibt es keine Firma. Frag dein Team nach dem '
        'Code und gib ihn noch einmal ein.',
      ),
      findsOneWidget,
    );
    expect(app.entered(codeField), '111111');
  });

  testApp('a lost connection while joining is explained', (app) async {
    await app.open('/');

    app.server.online = false;
    await app.enter(nameField, 'NordCert');
    await app.submit();

    expect(
      find.text(
        'Fehler: Keine Verbindung zum Server. Prüfe das Netzwerk und versuche '
        'es noch einmal.',
      ),
      findsOneWidget,
    );
  });

  testApp('stays signed in after a restart of the app', (app) async {
    await founded(app);

    await app.open('/');

    expect(find.text('NORDCERT'), findsOneWidget);
    expect(find.text('NEUE FIRMA GRÜNDEN'), findsNothing);
  });

  testApp('a token the server forgot leads back to joining', (app) async {
    await founded(app);

    await app.serverChanges(app.server.restart);

    expect(find.text('NEUE FIRMA GRÜNDEN'), findsOneWidget);
    expect(
      find.text(
        'Hinweis: Der Server kennt deine Anmeldung nicht mehr, vielleicht hat '
        'die Spielleitung ein neues Spiel begonnen. Gründe deine '
        'Firma neu oder tritt ihr mit dem Code bei.',
      ),
      findsOneWidget,
    );

    await app.open('/');
    expect(find.textContaining('Anmeldung nicht mehr'), findsNothing);
  });

  testApp('follows the game without a reload', (app) async {
    await founded(app);
    app.server.completeOnboarding('NordCert');

    final screens = {
      GameState.tutorial: 'TUTORIAL',
      GameState.ready: 'BEREIT',
      GameState.round: 'FIRMENPULT',
      GameState.settlement: 'ABRECHNUNG',
      GameState.ended: 'ENDSTAND',
    };
    for (final MapEntry(key: state, value: title) in screens.entries) {
      await app.serverChanges(() => app.server.game = status(state));

      expect(find.text(title), findsOneWidget, reason: '$state');
    }
  });

  testApp('counts the round down between the server\'s answers', (app) async {
    await founded(app);
    app.server.completeOnboarding('NordCert');

    await app.serverChanges(
      () => app.server.game = status(
        GameState.round,
        remaining: const Duration(minutes: 12),
      ),
    );
    expect(find.text('12:00'), findsOneWidget);
    expect(find.text('Runde 1: Kette und Vertrauensanker'), findsOneWidget);

    await app.tester.pump(const Duration(seconds: 3));

    expect(find.text('11:57'), findsOneWidget);
  });

  testApp('the countdown stands still in a pause', (app) async {
    await founded(app);
    app.server.completeOnboarding('NordCert');
    await app.serverChanges(
      () => app.server.game = status(
        GameState.round,
        remaining: const Duration(minutes: 5),
        paused: true,
      ),
    );

    await app.tester.pump(const Duration(seconds: 30));

    expect(find.text('05:00'), findsOneWidget);
    expect(find.text('PAUSE'), findsOneWidget);
    expect(find.textContaining('Die Runde ist pausiert.'), findsOneWidget);
    expect(find.textContaining('Die Runde läuft'), findsNothing);
  });

  testApp('uses the company another tab has joined meanwhile', (app) async {
    await founded(app);

    app.server
      ..restart()
      ..companyTokens['other-tab'] = 'NordCert';
    await SharedPreferencesAsync().setString('companyToken', 'other-tab');
    await app.serverChanges(() {});

    expect(find.text('NORDCERT'), findsOneWidget);
    expect(
      await SharedPreferencesAsync().getString('companyToken'),
      'other-tab',
    );
  });

  testApp('a lost connection keeps the screen and says so', (app) async {
    await founded(app);

    app.server
      ..online = false
      ..channelsWork = false
      ..dropChannels();
    await app.tester.pumpAndSettle();

    expect(find.textContaining('Keine Verbindung zum Server'), findsOneWidget);
    expect(find.text('LOBBY'), findsOneWidget);

    app.server.online = true;
    await app.tester.pump(const Duration(seconds: 2));
    await app.tester.pumpAndSettle();

    expect(find.textContaining('Keine Verbindung zum Server'), findsNothing);
  });

  testApp('works with the keyboard alone', (app) async {
    await app.open('/');

    // The name field has the focus from the start.
    app.tester.testTextInput.enterText('NordCert');
    await app.submit();
    await app.tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await app.tester.pumpAndSettle();

    expect(find.text('LOBBY'), findsOneWidget);
  });

  testApp('fits half a screen with large text', (app) async {
    setWindow(app.tester, const Size(800, 600), textScale: 2);
    app.server.xcaAvailable = true;
    app.server.game = status(GameState.round);
    final longName = 'W' * 24;

    await app.open('/');
    await app.enter(nameField, longName);
    app.server.refuseNext = ApiErrorCode.companyNameUnusable;
    await app.submit();
    await app.submit();
    await app.tap('WEITER');
    await app.tap(longName);

    for (final state in GameState.values) {
      await app.serverChanges(() => app.server.game = status(state));
    }
    // A RenderFlex overflow would have failed the test.
  });
}

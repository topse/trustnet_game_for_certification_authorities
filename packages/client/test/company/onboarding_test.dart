import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';
import '../support/files.dart';

const pasteLabel = 'Oder füge den PEM-Text des Antrags ein (Strg+V)';
const imported = 'Beide Zertifikate sind in XCA importiert';
// How ß is capitalised differs between the test machine and the browser.
final finish = 'Betriebsaufnahme abschließen'.toUpperCase();
const csr = '-----BEGIN CERTIFICATE REQUEST-----\nabc\n';
const privateKeyText =
    'Fehler: Diese Datei enthält einen privaten Schlüssel. Der private '
    'Schlüssel verlässt deine Firma nie. Exportiere nur den Antrag.';

void main() {
  setUpAll(loadFonts);
  late FakeFilePicker picker;
  setUp(() => picker = FakeFilePicker());

  Future<void> founded(
    TestApp app, {
    GameState state = GameState.tutorial,
    String name = 'NordCert',
  }) async {
    setWindow(app.tester, const Size(1000, 2400));
    app.server.game = status(state);
    // Step 0.8 is then the first one open in the tutorial.
    app.server.tutorialDone[name] = TutorialStep.values.sublist(0, 7);
    await app.open('/');
    await app.enter('Firmenname', name);
    await app.submit();
    await app.tap('WEITER');
  }

  int posts(TestApp app, String path) =>
      app.server.requests.where((r) => r == 'POST $path').length;

  bool enabled(TestApp app, String label) =>
      app.tester
          .widget<AppButton>(
            find.ancestor(
              of: find.text(label),
              matching: find.byType(AppButton),
            ),
          )
          .onPressed !=
      null;

  Future<void> chooseCsr(TestApp app, [String content = csr]) async {
    picker.choose('firma.csr', utf8.encode(content));
    await app.tap('DATEI AUSWÄHLEN');
  }

  testApp('stands in place of the screen from the tutorial on', (app) async {
    await founded(app, state: GameState.lobby);
    expect(find.text('BETRIEBSAUFNAHME'), findsNothing);

    for (final state in GameState.values) {
      await app.serverChanges(() => app.server.game = status(state));
      final shown = const {
        GameState.tutorial,
        GameState.ready,
        GameState.round,
        GameState.settlement,
      }.contains(state);

      expect(
        find.text('BETRIEBSAUFNAHME'),
        shown ? findsOneWidget : findsNothing,
        reason: '$state',
      );
    }
  });

  testApp('names the steps in XCA with the company\'s name', (app) async {
    await founded(app, name: 'SüdCert Öl');

    expect(find.textContaining('CN = „SüdCert Öl CA“'), findsOneWidget);
  });

  testApp('names XCA\'s tabs in the language chosen, also after a reload', (
    app,
  ) async {
    await founded(app);
    expect(find.textContaining('„Zertifikatsanträge“'), findsOneWidget);

    await app.tap('Englisch');
    expect(find.textContaining('„Zertifikatsanträge“'), findsNothing);
    expect(find.textContaining('„Certificate signing requests“'), findsOne);

    await app.open('/');
    expect(find.textContaining('„Certificate signing requests“'), findsOne);
    await chooseCsr(app);
    expect(find.textContaining('Reiter „Certificates“'), findsOne);

    await app.tap('Deutsch');
    expect(find.textContaining('Reiter „Zertifikate“'), findsOne);
  });

  testApp('a chosen file is sent as Base64', (app) async {
    await founded(app);

    await chooseCsr(app);

    expect(app.server.submitted, [base64Encode(utf8.encode(csr))]);
    expect(find.text('ROOT-ZERTIFIKAT HERUNTERLADEN'), findsOneWidget);
  });

  List<int> fixture(String name) =>
      File('test/fixtures/$name').readAsBytesSync();

  testApp('a dropped DER file is sent', (app) async {
    await founded(app);

    await dropFile(app.tester, 'firma.der', fixture('ca_request.der'));

    expect(app.server.submitted, [base64Encode(fixture('ca_request.der'))]);
  });

  testApp('binary files that are no CSR stay in the browser', (app) async {
    await founded(app);

    await dropFile(app.tester, 'schluessel.p12', fixture('private.p12'));
    expect(find.text(privateKeyText), findsOneWidget);

    await dropFile(app.tester, 'bild.png', [0x89, 0x50, 0x00, 0x1a]);
    expect(find.textContaining('kein lesbarer Antrag'), findsOneWidget);

    expect(posts(app, ApiPaths.submitCaRequest), 0);
  });

  testApp('pasted PEM text is sent', (app) async {
    await founded(app);
    expect(enabled(app, 'TEXT EINREICHEN'), isFalse);

    await app.enter(pasteLabel, csr);
    await app.tap('TEXT EINREICHEN');

    expect(app.server.submitted, [base64Encode(utf8.encode(csr))]);
  });

  testApp('a private key never leaves the browser', (app) async {
    await founded(app);

    await chooseCsr(app, '-----BEGIN PRIVATE KEY-----\nabc\n');

    expect(find.text(privateKeyText), findsOneWidget);
    expect(posts(app, ApiPaths.submitCaRequest), 0);
  });

  testApp('a refusal below the window is scrolled to', (app) async {
    await founded(app);
    setWindow(app.tester, const Size(1024, 768));
    await app.enter(pasteLabel, csr);
    app.server.refuseNext = ApiErrorCode.notACsr;

    await app.tap('TEXT EINREICHEN');

    final error = find.textContaining('kein lesbarer Antrag');
    expect(app.tester.getBottomLeft(error).dy, lessThanOrEqualTo(768));
  });

  testApp('a file over 64 KB is not sent', (app) async {
    await founded(app);

    await chooseCsr(app, 'a' * 65537);

    expect(find.textContaining('größer als 64 KB'), findsOneWidget);
    expect(posts(app, ApiPaths.submitCaRequest), 0);
  });

  testApp('every refusal is explained at the input', (app) async {
    await founded(app);
    const texts = {
      ApiErrorCode.notACsr: 'Das ist kein lesbarer Antrag.',
      ApiErrorCode.csrSignatureInvalid: 'Die Signatur des Antrags passt nicht',
      ApiErrorCode.csrKeyUnsuitable: 'nicht RSA mit mindestens 2048 Bit',
      ApiErrorCode.containsPrivateKey: 'einen privaten Schlüssel',
      ApiErrorCode.notDuringRound: 'nicht während einer Runde',
      ApiErrorCode.actionNotPossible: 'der Spielstand hat sich geändert',
      ApiErrorCode.unknownCompany: 'gibt es auf dem Server nicht mehr',
      ApiErrorCode.invalidRequest: 'Das hat nicht geklappt.',
    };
    for (final MapEntry(key: code, value: text) in texts.entries) {
      app.server.refuseNext = code;

      await chooseCsr(app);

      expect(find.textContaining(text), findsOneWidget, reason: '$code');
    }
  });

  testApp('no connection is explained and the text kept', (app) async {
    await founded(app);
    await app.enter(pasteLabel, csr);
    app.server.online = false;

    await app.tap('TEXT EINREICHEN');

    expect(find.textContaining('Keine Verbindung zum Server.'), findsWidgets);
    expect(app.entered(pasteLabel), csr);
  });

  testApp('a second click while sending sends nothing', (app) async {
    await founded(app);
    await app.enter(pasteLabel, csr);
    app.server.hold = Completer<void>();

    await app.tap('TEXT EINREICHEN');
    await dropFile(app.tester, 'firma.csr', utf8.encode(csr));
    app.server.hold!.complete();
    app.server.hold = null;
    await app.tester.pumpAndSettle();

    expect(posts(app, ApiPaths.submitCaRequest), 1);
  });

  testApp('offers both certificates for download and to look at', (app) async {
    await founded(app, name: 'SüdCert');
    await chooseCsr(app);

    await app.tap('ROOT-ZERTIFIKAT HERUNTERLADEN');
    await app.tap('EUER FIRMEN-CA-ZERTIFIKAT HERUNTERLADEN');

    expect(picker.saved.keys, ['TrustNet-Root.crt', 'suedcert-ca.crt']);
    expect(
      utf8.decode(picker.saved['suedcert-ca.crt']!),
      '-----BEGIN CERTIFICATE-----\nSüdCert CA\n-----END CERTIFICATE-----\n',
    );
    expect(find.text('EINSEHEN'), findsNWidgets(2));
  });

  testApp('says that the root has set another name', (app) async {
    app.server.nameChanged = true;
    await founded(app);

    await chooseCsr(app);

    expect(
      find.text(
        'Hinweis: Euer Zertifikat lautet auf NordCert CA. Das hat die Root so '
        'festgelegt.',
      ),
      findsOneWidget,
    );
  });

  testApp('the tick enables finishing and leads to operational', (app) async {
    await founded(app);
    await chooseCsr(app);
    expect(enabled(app, finish), isFalse);

    await app.tap(imported);
    await app.tap(finish);

    expect(app.server.confirmed, ['FP:NordCert CA']);
    expect(find.text('IHR SEID BETRIEBSBEREIT'), findsOneWidget);
    expect(find.textContaining('mit dem Übungs-Root'), findsOneWidget);
  });

  testApp('a certificate replaced unnoticed is not confirmed', (app) async {
    await founded(app);
    await chooseCsr(app);
    await app.tap(imported);
    // The teammate submits another CSR; the live update is still on its way.
    app.server.onboarding['NordCert'] = signed(
      'NordCert',
      fingerprintSuffix: ' neu',
    );

    await app.tap(finish);

    expect(app.server.confirmed, isEmpty);
    expect(
      find.textContaining('ein neues Firmen-CA-Zertifikat angekommen'),
      findsOneWidget,
    );
    expect(app.tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    expect(enabled(app, finish), isFalse);

    await app.tap(imported);
    await app.tap(finish);

    expect(app.server.confirmed, ['FP:NordCert CA neu']);
  });

  testApp('a second click on finishing confirms once', (app) async {
    await founded(app);
    await chooseCsr(app);
    await app.tap(imported);
    app.server.hold = Completer<void>();

    await app.tap(finish);
    await app.tester.tap(find.text(finish), warnIfMissed: false);
    app.server.hold!.complete();
    app.server.hold = null;
    await app.tester.pumpAndSettle();

    expect(posts(app, ApiPaths.confirmCaImport), 1);
  });

  testApp('a new certificate has to be ticked again', (app) async {
    await founded(app);
    await chooseCsr(app);
    await app.tap(imported);

    await app.serverChanges(
      () => app.server.onboarding['NordCert'] = signed(
        'NordCert',
        fingerprintSuffix: ' neu',
      ),
    );

    expect(enabled(app, finish), isFalse);
  });

  testApp('another CSR can be submitted before confirming', (app) async {
    await founded(app);
    await chooseCsr(app);
    expect(find.text('DATEI AUSWÄHLEN'), findsNothing);

    await app.tap('ANDEREN ANTRAG EINREICHEN');
    await chooseCsr(app);

    expect(app.server.submitted, hasLength(2));
    expect(find.text('DATEI AUSWÄHLEN'), findsNothing);
  });

  testApp('says why nothing can be submitted in a round', (app) async {
    await founded(app, state: GameState.round);
    await app.serverChanges(
      () => app.server.onboarding['NordCert'] = signed(
        'NordCert',
        submissionPossible: false,
      ),
    );

    expect(
      find.textContaining('nicht während einer Runde ersetzen'),
      findsOneWidget,
    );
    expect(find.text('ANDEREN ANTRAG EINREICHEN'), findsNothing);
    expect(find.text('ROOT-ZERTIFIKAT HERUNTERLADEN'), findsOneWidget);
  });

  testApp('the first CSR can be submitted during a round', (app) async {
    await founded(app, state: GameState.round);

    await chooseCsr(app);

    expect(app.server.submitted, hasLength(1));
  });

  group('the operational notice', () {
    const title = 'IHR SEID BETRIEBSBEREIT';

    Future<void> finished(TestApp app, GameState state) async {
      await founded(app, state: state);
      await chooseCsr(app);
      await app.tap(imported);
      await app.tap(finish);
    }

    testApp('follows a confirmation in a round, until dismissed', (app) async {
      await finished(app, GameState.round);

      expect(find.text(title), findsOneWidget);
      expect(find.textContaining('mit dem Übungs-Root'), findsOneWidget);
      await app.serverChanges(
        () => app.server.game = status(GameState.settlement),
      );
      expect(find.text(title), findsOneWidget);

      await app.tap('VERSTANDEN');
      expect(find.text(title), findsNothing);
      await app.open('/');
      expect(find.text(title), findsNothing);
    });

    testApp('outlasts a reload until dismissed', (app) async {
      await finished(app, GameState.settlement);

      await app.open('/');

      expect(find.text(title), findsOneWidget);
    });

    testApp('reaches the partner\'s device', (app) async {
      await founded(app, state: GameState.round);

      await app.serverChanges(() => app.server.completeOnboarding('NordCert'));

      expect(find.text(title), findsOneWidget);
    });

    testApp('is not shown to a device that joins later', (app) async {
      final code = app.server.found('NordCert');
      app.server
        ..completeOnboarding('NordCert')
        ..game = status(GameState.round);
      await app.open('/');

      await app.enter('Beitrittscode (6 Ziffern)', code);
      await app.submit();

      expect(find.text('FIRMENPULT'), findsOneWidget);
      expect(find.text(title), findsNothing);
    });

    testApp('comes again after a reset', (app) async {
      await finished(app, GameState.tutorial);
      await app.tap('VERSTANDEN');

      await app.serverChanges(() => app.server.onboarding.remove('NordCert'));
      await chooseCsr(app);
      await app.tap(imported);
      await app.tap(finish);

      expect(find.text(title), findsOneWidget);
    });
  });

  group('in a paused round', () {
    const paused = 'Die Runde ist pausiert, solange';

    Future<void> pausedWith(TestApp app, OnboardingView view) async {
      await founded(app, state: GameState.round);
      await app.serverChanges(() {
        app.server
          ..game = status(GameState.round, paused: true)
          ..onboarding['NordCert'] = view;
      });
    }

    testApp('nothing can be submitted', (app) async {
      await pausedWith(
        app,
        const OnboardingView(
          state: OnboardingState.open,
          submissionPossible: false,
          issued: null,
        ),
      );

      expect(find.textContaining(paused), findsOneWidget);
      expect(find.text('DATEI AUSWÄHLEN'), findsNothing);
    });

    testApp('nothing can be confirmed', (app) async {
      await pausedWith(app, signed('NordCert', submissionPossible: false));

      await app.tap(imported);

      expect(find.textContaining(paused), findsOneWidget);
      expect(enabled(app, finish), isFalse);
    });
  });

  group('a certificate replaced by the teammate is mentioned', () {
    const replaced = 'ein neues Firmen-CA-Zertifikat angekommen';

    Future<void> teammateSubmits(TestApp app) => app.serverChanges(
      () => app.server.onboarding['NordCert'] = signed(
        'NordCert',
        fingerprintSuffix: ' neu',
      ),
    );

    testApp('under a set tick', (app) async {
      await founded(app);
      await chooseCsr(app);
      await app.tap(imported);
      expect(find.textContaining(replaced), findsNothing);

      await teammateSubmits(app);

      expect(find.textContaining(replaced), findsOneWidget);
      await app.tap(imported);
      expect(find.textContaining(replaced), findsNothing);
    });

    testApp('after a download', (app) async {
      await founded(app);
      await chooseCsr(app);
      await app.tap('EUER FIRMEN-CA-ZERTIFIKAT HERUNTERLADEN');

      await teammateSubmits(app);

      expect(find.textContaining(replaced), findsOneWidget);
    });

    testApp('but not when this device submitted it', (app) async {
      await founded(app);
      await chooseCsr(app);
      await app.tap(imported);
      await app.tap('ANDEREN ANTRAG EINREICHEN');
      app.server.fingerprintSuffix = ' neu';

      await chooseCsr(app);

      expect(find.textContaining(replaced), findsNothing);
    });
  });

  group('success is announced and the focus moves on', () {
    bool focused(TestApp app, String label) =>
        Focus.of(app.tester.element(find.text(label))).hasPrimaryFocus;

    bool announced(TestApp app, String text) => find
        .ancestor(
          of: find.textContaining(text),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && widget.properties.liveRegion == true,
          ),
        )
        .evaluate()
        .isNotEmpty;

    testApp('after submitting and after confirming', (app) async {
      await founded(app);

      await chooseCsr(app);

      expect(announced(app, 'hat euren Antrag signiert'), isTrue);
      expect(focused(app, 'ROOT-ZERTIFIKAT HERUNTERLADEN'), isTrue);

      await app.tap(imported);
      await app.tap(finish);

      expect(announced(app, 'mit dem Übungs-Root'), isTrue);
      expect(focused(app, 'VERSTANDEN'), isTrue);
    });
  });

  testApp('the certificate window goes with the session', (app) async {
    await founded(app);
    await chooseCsr(app);
    await app.tester.tap(find.text('EINSEHEN').first);
    await app.tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsOneWidget);

    await app.serverChanges(app.server.restart);

    expect(find.byType(AppDialog), findsNothing);
    expect(find.text('NEUE FIRMA GRÜNDEN'), findsOneWidget);
  });

  testApp('a lost session while sending leads back to joining', (app) async {
    await founded(app);
    app.server.restart();

    await chooseCsr(app);

    expect(find.text('NEUE FIRMA GRÜNDEN'), findsOneWidget);
    expect(find.textContaining('Anmeldung nicht mehr'), findsOneWidget);
  });

  testApp('keeps the pasted text while the game moves on', (app) async {
    await founded(app);
    await app.enter(pasteLabel, csr);

    await app.tap('NORDCERT');
    await app.serverChanges(() => app.server.game = status(GameState.ready));

    expect(app.entered(pasteLabel), csr);
  });

  testApp('a file cannot be dropped through a dialog', (app) async {
    await founded(app);
    await chooseCsr(app);
    await app.tap('ANDEREN ANTRAG EINREICHEN');
    bool accepts() => app.tester
        .widget<DropTarget>(find.byType(DropTarget, skipOffstage: false))
        .enable;
    expect(accepts(), isTrue);

    await app.tester.tap(find.text('EINSEHEN').first);
    await app.tester.pumpAndSettle();

    expect(accepts(), isFalse);
  });

  testApp('works with the keyboard', (app) async {
    await founded(app);
    await chooseCsr(app);

    // The node inside the checkbox, as Tab would focus it.
    Focus.of(
      app.tester.element(
        find.descendant(
          of: find.byType(Checkbox),
          matching: find.byType(CustomPaint),
        ),
      ),
    ).requestFocus();
    await app.tester.pumpAndSettle();
    await app.tester.sendKeyEvent(LogicalKeyboardKey.space);
    await app.tester.pumpAndSettle();

    expect(app.tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  testApp('fits half a screen with large text', (app) async {
    app.server.nameChanged = true;
    await founded(app, name: 'W' * 24);
    setWindow(app.tester, const Size(800, 600), textScale: 2);
    await app.tester.pumpAndSettle();

    app.server.refuseNext = ApiErrorCode.csrKeyUnsuitable;
    await chooseCsr(app);
    await chooseCsr(app);
    await app.tap('ANDEREN ANTRAG EINREICHEN');
    // A RenderFlex overflow would have failed the test.
  });
}

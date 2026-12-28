import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:trustnet_client/theme/theme.dart';

import 'support/app.dart';

void main() {
  testApp('client starts', (app) async {
    await app.open('/');

    expect(find.byType(TitleLettering), findsOneWidget);
  });

  testApp('the projection has its own view', (app) async {
    setWindow(app.tester, const Size(1280, 720));
    await app.open('/projektion');

    expect(find.text('FIRMEN'), findsOneWidget);
  });

  testApp('the console has its own view', (app) async {
    await app.open('/leitstand');

    expect(find.text('LEITSTAND'), findsOneWidget);
  });

  testApp('an unknown address leads back to the start', (app) async {
    await app.open('/gibt-es-nicht');
    expect(find.text('SEITE NICHT GEFUNDEN'), findsOneWidget);

    await app.tap('ZUR STARTSEITE');

    expect(find.byType(TitleLettering), findsOneWidget);
  });
}

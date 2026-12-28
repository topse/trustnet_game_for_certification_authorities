import 'package:flutter_test/flutter_test.dart';
import 'package:trustnet_client/app.dart';
import 'package:trustnet_client/theme/theme.dart';

void main() {
  Future<void> open(WidgetTester tester, String address) async {
    tester.platformDispatcher.defaultRouteNameTestValue = address;
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(const TrustNetApp());
    await tester.pumpAndSettle();
  }

  testWidgets('client starts', (tester) async {
    await open(tester, '/');
    expect(find.byType(TitleLettering), findsOneWidget);
  });

  testWidgets('the projection has its own view', (tester) async {
    await open(tester, '/projektion');
    expect(find.text('PROJEKTION'), findsOneWidget);
  });

  testWidgets('the console has its own view', (tester) async {
    await open(tester, '/leitstand');
    expect(find.text('LEITSTAND'), findsOneWidget);
  });

  testWidgets('an unknown address leads back to the start', (tester) async {
    await open(tester, '/gibt-es-nicht');
    expect(find.text('SEITE NICHT GEFUNDEN'), findsOneWidget);

    await tester.tap(find.text('ZUR STARTSEITE'));
    await tester.pumpAndSettle();

    expect(find.byType(TitleLettering), findsOneWidget);
  });
}

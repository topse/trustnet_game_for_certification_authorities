import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/settlement/chain_picture_view.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> show(
    WidgetTester tester,
    ChainPicture picture, {
    double width = 900,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: appTheme(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: width,
              child: ChainPictureView(picture: picture),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('says of a flawless certificate that it is one', (tester) async {
    await show(tester, chainPicture('shop.a.trustnet.game'));

    expect(find.text('Signatur passt'), findsNWidgets(2));
    expect(find.text('Vertrauensanker'), findsOneWidget);
    expect(find.text('einwandfrei'), findsOneWidget);
  });

  testWidgets('marks a broken link and a missing anchor with words', (
    tester,
  ) async {
    await show(
      tester,
      chainPicture(
        'shop.a.trustnet.game',
        defect: 'Die Signatur passt nicht.',
        missingAnchor: 'selbst signiert',
      ),
    );

    expect(find.text('Signatur passt nicht'), findsOneWidget);
    expect(find.text('kein Vertrauensanker'), findsOneWidget);
    expect(find.text('selbst signiert'), findsOneWidget);
    expect(find.text('Mangel: Die Signatur passt nicht.'), findsOneWidget);
    expect(find.text('einwandfrei'), findsNothing);
  });

  testWidgets('reads each link as a sentence', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, chainPicture('shop.a.trustnet.game'));

    expect(
      find.bySemanticsLabel(
        'Die Signatur von shop.a.trustnet.game passt zum Schlüssel von '
        'NordCert CA.',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  for (final (width, sideBySide) in [(900.0, true), (400.0, false)]) {
    testWidgets('stands ${sideBySide ? 'side by side' : 'stacked'} at $width', (
      tester,
    ) async {
      await show(tester, chainPicture('shop.a.trustnet.game'), width: width);

      final first = tester.getTopLeft(find.text('vorgelegt'));
      final anchor = tester.getTopLeft(find.text('Vertrauensanker'));
      expect(anchor.dx > first.dx + 200, sideBySide);
      expect(tester.takeException(), isNull);
    });
  }
}

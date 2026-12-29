import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/certificate/certificate_view.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';

const labels = [
  'Inhaber (Subject)',
  'Aussteller (Issuer)',
  'Seriennummer',
  'Gültig von / bis',
  'Alternative Namen (Subject Alternative Name)',
  'Basiseinschränkungen (Basic Constraints)',
  'Schlüsselverwendung (Key Usage)',
  'Erweiterte Schlüsselverwendung (Extended Key Usage)',
  'Namensbeschränkung (Name Constraints)',
  'Schlüsselkennung des Inhabers und des Ausstellers (Subject / Authority Key '
      'Identifier)',
  'Fingerabdruck (SHA-256)',
];

void main() {
  setUpAll(loadFonts);

  Future<void> show(WidgetTester tester, CertificateDetails certificate) async {
    setWindow(tester, const Size(800, 2000));
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: CertificateView(certificate: certificate),
          ),
        ),
      ),
    );
  }

  testWidgets('shows every field in the fixed order', (tester) async {
    await show(
      tester,
      certificate('Müller CA', nameConstraints: ['mueller.trustnet.game']),
    );

    final tops = [
      for (final label in labels) tester.getTopLeft(find.text(label)).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(find.text('CN=Müller CA, O=Müller CA'), findsOneWidget);
    expect(find.text('CA: Ja, Pfadlänge: 0'), findsOneWidget);
    expect(find.text('keyCertSign, cRLSign'), findsOneWidget);
    expect(find.text('mueller.trustnet.game'), findsOneWidget);
    expect(find.text('Inhaber: AA:BB'), findsOneWidget);
    expect(find.text('Aussteller: CC:DD'), findsOneWidget);
  });

  testWidgets('shows times in local time', (tester) async {
    await show(tester, certificate('A'));

    expect(find.text('von: 28.12.2026, 14:30 Uhr'), findsOneWidget);
    expect(find.text('bis: 28.12.2028, 09:05 Uhr'), findsOneWidget);
  });

  testWidgets('says which extensions are absent', (tester) async {
    await show(tester, certificate('A', isCa: false));

    // Alternative names and extended key usage; no name constraints row for a
    // certificate that is no CA's.
    expect(find.text('nicht vorhanden'), findsNWidgets(2));
    expect(find.text('CA: Nein'), findsOneWidget);
    expect(find.text('Namensbeschränkung (Name Constraints)'), findsNothing);
  });

  testWidgets('shows the PEM text completely selected', (tester) async {
    final shown = certificate('A');
    await show(tester, shown);

    await tester.tap(find.text('PEM-TEXT ANZEIGEN'));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, shown.pem);
    expect(
      field.controller!.selection,
      TextSelection(baseOffset: 0, extentOffset: shown.pem.length),
    );
    expect(field.focusNode!.hasFocus, isTrue);
  });
}

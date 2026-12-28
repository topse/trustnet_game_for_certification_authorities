import 'package:flutter_test/flutter_test.dart';
import 'package:trustnet_client/app.dart';

void main() {
  testWidgets('client starts', (tester) async {
    await tester.pumpWidget(const TrustNetApp());
    await tester.pumpAndSettle();
    expect(find.text('TrustNet'), findsOneWidget);
  });
}

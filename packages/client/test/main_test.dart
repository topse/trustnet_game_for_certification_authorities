import 'package:flutter_test/flutter_test.dart';
import 'package:trustnet_client/main.dart';

void main() {
  testWidgets('client starts', (tester) async {
    await tester.pumpWidget(const MainApp());
    expect(find.text('TrustNet'), findsOneWidget);
  });
}

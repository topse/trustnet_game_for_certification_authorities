import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_client/widgets/copyable_area.dart';

void main() {
  late List<String> written;

  setUp(() => written = []);

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    void Function(String)? writeText,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: appTheme(),
      home: Scaffold(
        body: Center(
          child: CopyableArea(
            writeText: writeText ?? written.add,
            child: child,
          ),
        ),
      ),
    ),
  );

  Future<void> pressCopy(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  }

  Future<void> selectAll(WidgetTester tester) async {
    final text = tester.getRect(find.text('portal.beispiel.test'));
    final drag = await tester.startGesture(
      text.centerLeft + const Offset(1, 0),
      kind: PointerDeviceKind.mouse,
    );
    await drag.moveTo(text.centerRight - const Offset(1, 0));
    await drag.up();
    await tester.pump();
  }

  testWidgets('Strg+C writes the selected text', (tester) async {
    await pump(tester, const Text('portal.beispiel.test'));

    await selectAll(tester);
    await pressCopy(tester);

    expect(written, ['portal.beispiel.test']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('the selection survives writing that takes the focus', (
    tester,
  ) async {
    // What the hidden text field of the browser implementation does.
    await pump(
      tester,
      const Text('portal.beispiel.test'),
      writeText: (text) {
        written.add(text);
        primaryFocus?.unfocus();
      },
    );

    await selectAll(tester);
    await pressCopy(tester);
    await tester.pump();
    await pressCopy(tester);

    expect(written, ['portal.beispiel.test', 'portal.beispiel.test']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('a text field inside copies its own way', (tester) async {
    final copiedByField = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedByField.add((call.arguments as Map)['text']);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final controller = TextEditingController(text: 'abc');
    addTearDown(controller.dispose);
    await pump(tester, TextField(controller: controller, autofocus: true));
    await tester.pump();

    controller.selection = const TextSelection(baseOffset: 0, extentOffset: 3);
    await pressCopy(tester);

    expect(copiedByField, ['abc']);
    expect(written, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}

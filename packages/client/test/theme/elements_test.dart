import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/theme/theme.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: appTheme(),
      home: Scaffold(body: Center(child: child)),
    ),
  );

  group('button', () {
    testWidgets('is pressed with the mouse', (tester) async {
      var presses = 0;
      await pump(
        tester,
        AppButton(label: 'Ausstellen', onPressed: () => presses++),
      );

      await tester.tap(find.text('AUSSTELLEN'));

      expect(presses, 1);
    });

    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('is pressed with ${key.keyLabel}', (tester) async {
        var presses = 0;
        await pump(
          tester,
          AppButton(label: 'Ausstellen', onPressed: () => presses++),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(key);

        expect(presses, 1);
      });
    }

    testWidgets('disabled is announced so and takes no focus', (tester) async {
      final semantics = tester.ensureSemantics();
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pump(
        tester,
        AppButton(label: 'Gesperrt', onPressed: null, focusNode: focus),
      );

      await tester.tap(find.text('GESPERRT'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(focus.hasFocus, isFalse);
      expect(
        tester.getSemantics(find.byType(AppButton)),
        isSemantics(label: 'Gesperrt', isButton: true, isEnabled: false),
      );
      semantics.dispose();
    });
  });

  testWidgets('input field shows its error with a word', (tester) async {
    await pump(
      tester,
      const AppTextField(label: 'Code', errorText: 'Sechs Stellen.'),
    );

    expect(find.text('Fehler: Sechs Stellen.'), findsOneWidget);
  });

  group('counter', () {
    final cases = {
      Duration.zero: '00:00',
      Duration(seconds: -5): '00:00',
      Duration(milliseconds: 1): '00:01',
      Duration(seconds: 59): '00:59',
      Duration(milliseconds: 59400): '01:00',
      Duration(minutes: 12, seconds: 5): '12:05',
      Duration(minutes: 99, seconds: 59): '99:59',
      Duration(minutes: 100): '100:00',
    };
    for (final MapEntry(key: remaining, value: shown) in cases.entries) {
      testWidgets('shows $remaining as $shown', (tester) async {
        await pump(tester, Counter(remaining));

        expect(find.text(shown), findsOneWidget);
      });
    }
  });

  group('segment bar', () {
    int boxesOf(WidgetTester tester, Color color) => tester
        .widgetList<Container>(
          find.descendant(
            of: find.byType(SegmentBar),
            matching: find.byType(Container),
          ),
        )
        .where((box) => (box.decoration! as BoxDecoration).color == color)
        .length;

    const cases = [
      (value: -5, shown: '0', filled: 0, color: Palette.red),
      (value: 1, shown: '1', filled: 1, color: Palette.red),
      (value: 20, shown: '20', filled: 4, color: Palette.red),
      (value: 21, shown: '21', filled: 5, color: Palette.amber),
      (value: 40, shown: '40', filled: 8, color: Palette.amber),
      (value: 41, shown: '41', filled: 9, color: Palette.green),
      (value: 100, shown: '100', filled: 20, color: Palette.green),
      (value: 130, shown: '100', filled: 20, color: Palette.green),
    ];
    for (final c in cases) {
      testWidgets('shows ${c.value}', (tester) async {
        await pump(tester, SegmentBar(label: 'Netzvertrauen', value: c.value));

        expect(find.text(c.shown), findsOneWidget);
        expect(boxesOf(tester, c.color), c.filled);
        expect(boxesOf(tester, Palette.paper), 20 - c.filled);
      });
    }

    testWidgets('shows progress towards another maximum', (tester) async {
      await pump(tester, const SegmentBar(label: 'Tutorial', value: 3, max: 8));

      expect(find.text('3/8'), findsOneWidget);
      expect(boxesOf(tester, Palette.amber), 8);
    });
  });

  testWidgets('button and input field line up with sheets and labels', (
    tester,
  ) async {
    await pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PaperSheet(child: Text('Blatt')),
          const AppTextField(label: 'Name'),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(label: 'Los', onPressed: () {}),
          ),
        ],
      ),
    );

    final sheet = tester.getRect(find.byType(PaperSheet));
    Rect edgeOf(Type element) => tester.getRect(
      find.descendant(of: find.byType(element), matching: find.byType(Bevel)),
    );

    expect(edgeOf(AppTextField).left, sheet.left);
    expect(edgeOf(AppTextField).right, sheet.right);
    expect(edgeOf(AppButton).left, sheet.left);
  });

  testWidgets('the elements fit 800 px with doubled text', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pump(
      tester,
      const SingleChildScrollView(
        child: AppWindow(
          title: 'Ein recht langer Titel eines Fensters in der Firmenansicht',
          child: Column(
            children: [
              TitleLettering(),
              AppButton(
                label: 'Eine Schaltfläche mit ziemlich langer Beschriftung',
                onPressed: null,
              ),
              AppTextField(label: 'Name deiner Firma', errorText: 'Zu kurz.'),
              SegmentBar(label: 'Netzvertrauen', value: 50),
            ],
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}

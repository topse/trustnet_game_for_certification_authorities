import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meta/meta.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:trustnet_client/app.dart';
import 'package:trustnet_client/services.dart';
import 'package:trustnet_client/theme/theme.dart';

import 'fake_server.dart';

/// What the app asked the browser to do.
class BrowserLog {
  int projectionWindows = 0;
  int xcaDownloads = 0;
}

/// The whole app in a browser window on a [FakeServer].
class TestApp {
  TestApp(this.tester) {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  }

  final WidgetTester tester;
  final server = FakeServer();
  final browser = BrowserLog();

  /// Loads the app at [address], as after entering it or reloading the page.
  Future<void> open(String address) async {
    await close();
    await resetServices();
    setUpServices(
      httpClient: server.client,
      origin: origin,
      openChannel: server.openChannel,
      clock: tester.binding.clock,
      preferences: SharedPreferencesAsync(),
      browser: BrowserActions(
        openProjection: () => browser.projectionWindows++,
        downloadXca: () => browser.xcaDownloads++,
      ),
    );
    tester.platformDispatcher.defaultRouteNameTestValue = address;
    await tester.pumpWidget(const TrustNetApp());
    await tester.pumpAndSettle();
  }

  Future<void> close() async {
    await tester.pumpWidget(const SizedBox());
  }

  /// Changes something on the server and lets it tell the browser.
  Future<void> serverChanges(void Function() change) async {
    change();
    server.change();
    await tester.pumpAndSettle();
  }

  Future<void> tap(String text) async {
    final finder = find.text(text);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Taps a button of the open dialog, whose title may bear the same text.
  Future<void> tapInDialog(String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AppDialog),
        matching: find.widgetWithText(AppButton, label),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> enter(String label, String text) async {
    await tester.enterText(field(label), text);
    await tester.pumpAndSettle();
  }

  Future<void> submit() async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is AppTextField && widget.label == label,
    ),
    matching: find.byType(TextField),
  );

  String entered(String label) =>
      tester.widget<TextField>(field(label)).controller!.text;
}

@isTest
void testApp(String description, Future<void> Function(TestApp app) body) {
  testWidgets(description, (tester) async {
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    addTearDown(resetServices);
    final app = TestApp(tester);
    await body(app);
    // Ends the views' timers.
    await app.close();
  });
}

/// The window the app is in, in logical pixels.
void setWindow(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Replaces the test font, whose every character is a square, with the bundled
/// ones, so that layout tests measure what the browser shows.
Future<void> loadFonts() async {
  const families = {
    'Roboto': ['Roboto-Regular.ttf', 'Roboto-Bold.ttf'],
    'RobotoMono': ['RobotoMono-Regular.ttf', 'RobotoMono-Bold.ttf'],
  };
  for (final MapEntry(:key, :value) in families.entries) {
    final loader = FontLoader(key);
    for (final file in value) {
      loader.addFont(
        File('fonts/$file').readAsBytes().then(ByteData.sublistView),
      );
    }
    await loader.load();
  }
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_client/probe/probe_page.dart';
import 'package:trustnet_client/theme/theme.dart';

void main() {
  late _FakeFilePicker picker;

  setUp(() => FilePickerPlatform.instance = picker = _FakeFilePicker());

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: appTheme(), home: const ProbePage()),
    );
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) => widget is AppTextField && widget.label == label,
    ),
    matching: find.byType(TextField),
  );

  final pasteField = field('Füge hier mit Strg+V deinen PEM-Text ein');

  testWidgets('a chosen file is shown', (tester) async {
    picker.next = _FakeFile('kunde.pem', utf8.encode('erster Inhalt'));
    await pumpPage(tester);

    await tap(tester, 'DATEI AUSWÄHLEN');

    expect(find.text('Datei: kunde.pem'), findsOneWidget);
    expect(find.text('Größe: 13 Byte'), findsOneWidget);
    expect(find.text('erster Inhalt'), findsOneWidget);
  });

  testWidgets('cancelling the file selection changes nothing', (tester) async {
    picker.next = _FakeFile('kunde.pem', utf8.encode('erster Inhalt'));
    await pumpPage(tester);
    await tap(tester, 'DATEI AUSWÄHLEN');

    picker.next = null;
    await tap(tester, 'DATEI AUSWÄHLEN');

    expect(find.text('Datei: kunde.pem'), findsOneWidget);
  });

  testWidgets('a dropped file is shown', (tester) async {
    await pumpPage(tester);

    tester.widget<DropTarget>(find.byType(DropTarget)).onDragDone!(
      DropDoneDetails(
        files: [DropItemFile.fromData(utf8.encode('abc'), path: 'antrag.csr')],
        localPosition: Offset.zero,
        globalPosition: Offset.zero,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Datei: antrag.csr'), findsOneWidget);
    expect(find.text('Größe: 3 Byte'), findsOneWidget);
    expect(find.text('abc'), findsOneWidget);
  });

  testWidgets('pasted text is counted', (tester) async {
    await pumpPage(tester);

    await tester.enterText(pasteField, '-----BEGIN-----\nabc\n-----END-----\n');
    await tester.pump();

    expect(find.text('34 Zeichen, 3 Zeilen'), findsOneWidget);
  });

  testWidgets('the PEM text is downloaded as probe.pem', (tester) async {
    await pumpPage(tester);
    await tester.enterText(pasteField, 'mein Text');

    await tap(tester, 'DATEI HERUNTERLADEN');

    expect(picker.savedName, 'probe.pem');
    expect(utf8.decode(picker.savedBytes!), 'mein Text');
  });

  testWidgets('without PEM text a sample is downloaded', (tester) async {
    await pumpPage(tester);

    await tap(tester, 'DATEI HERUNTERLADEN');

    expect(
      utf8.decode(picker.savedBytes!),
      startsWith('-----BEGIN TRUSTNET PROBE-----\n'),
    );
  });

  testWidgets('"PEM-Text anzeigen" selects the whole text', (tester) async {
    await pumpPage(tester);
    await tester.enterText(pasteField, 'mein Text');

    await tap(tester, 'PEM-TEXT ANZEIGEN');

    final shown = tester.widget<TextField>(
      field('Kopiere den markierten Text mit Strg+C'),
    );
    expect(shown.readOnly, isTrue);
    expect(shown.controller!.text, 'mein Text');
    expect(
      shown.controller!.selection,
      const TextSelection(baseOffset: 0, extentOffset: 9),
    );
    expect(shown.focusNode!.hasFocus, isTrue);
  });
}

class _FakeFilePicker extends FilePickerPlatform {
  PlatformFile? next;
  String? savedName;
  Uint8List? savedBytes;

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => next;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    savedName = fileName;
    savedBytes = bytes;
    return null;
  }
}

final class _FakeFile extends PlatformFile {
  _FakeFile(this.name, this._bytes);

  @override
  final String name;
  final Uint8List _bytes;

  @override
  Future<Uint8List> readAsBytes() async => _bytes;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

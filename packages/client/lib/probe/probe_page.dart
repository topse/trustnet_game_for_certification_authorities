import 'dart:convert';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

const _mono = TextStyle(fontFamily: 'RobotoMono');

/// Deliberately not a certificate or key, only something to carry around.
const _sample =
    '-----BEGIN TRUSTNET PROBE-----\n'
    'RGFzIGlzdCBrZWluIFplcnRpZmlrYXQsIG51ciBlaW4gUHJvYmV0ZXh0Lg==\n'
    '-----END TRUSTNET PROBE-----\n';

const _previewLength = 200;

/// Lets a person check what the browser allows: selecting, copying, pasting and
/// exchanging files.
class ProbePage extends StatefulWidget {
  const ProbePage({super.key});

  @override
  State<ProbePage> createState() => _ProbePageState();
}

class _ProbePageState extends State<ProbePage> {
  final _pasted = TextEditingController();
  final _shown = TextEditingController();
  final _shownFocus = FocusNode();

  ({String name, Uint8List bytes})? _file;
  bool _readFailed = false;
  bool _dragging = false;

  @override
  void dispose() {
    _pasted.dispose();
    _shown.dispose();
    _shownFocus.dispose();
    super.dispose();
  }

  String get _pemText => _pasted.text.isEmpty ? _sample : _pasted.text;

  Future<void> _chooseFile() async {
    final file = await FilePicker.pickFile();
    if (file != null) await _show(file.name, file.readAsBytes);
  }

  Future<void> _show(String name, Future<Uint8List> Function() read) async {
    try {
      final bytes = await read();
      if (!mounted) return;
      setState(() {
        _file = (name: name, bytes: bytes);
        _readFailed = false;
      });
    } on Exception catch (error) {
      debugPrint('Reading "$name" failed: $error');
      if (mounted) setState(() => _readFailed = true);
    }
  }

  Future<void> _download() => FilePicker.saveFile(
    fileName: 'probe.pem',
    bytes: utf8.encode(_pemText),
    mimeType: 'application/x-pem-file',
  );

  void _showPemText() {
    final text = _pemText;
    setState(() {
      _shown.value = TextEditingValue(
        text: text,
        selection: TextSelection(baseOffset: 0, extentOffset: text.length),
      );
    });
    _shownFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final headline = Theme.of(context).textTheme.titleLarge;
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(
              'Prüfseite',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text('Text markieren und kopieren', style: headline),
            const SelectionArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Markiere diese Zeilen mit der Maus, kopiere sie mit '
                    'Strg+C und füge sie unten ein.',
                  ),
                  Text('portal.beispiel.test', style: _mono),
                  Text('3A:7F:09:C2:5E:B1:84:D6:0F:AA:13:6B', style: _mono),
                ],
              ),
            ),
            Text('PEM-Text einfügen', style: headline),
            TextField(
              controller: _pasted,
              minLines: 4,
              maxLines: 10,
              style: _mono,
              decoration: const InputDecoration(
                labelText: 'Füge hier mit Strg+V deinen PEM-Text ein',
                border: OutlineInputBorder(),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: _pasted,
              builder: (context, value, _) => Text(
                '${value.text.length} Zeichen, '
                '${const LineSplitter().convert(value.text).length} Zeilen',
              ),
            ),
            Text('Dateien', style: headline),
            FilledButton(
              onPressed: _chooseFile,
              child: const Text('Datei auswählen'),
            ),
            _dropArea(context),
            if (_readFailed)
              Text(
                'Die Datei konnte nicht gelesen werden. Versuche es noch '
                'einmal.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (_file case final file?) _fileInfo(file.name, file.bytes),
            OutlinedButton(
              onPressed: _download,
              child: const Text('Datei herunterladen'),
            ),
            OutlinedButton(
              onPressed: _showPemText,
              child: const Text('PEM-Text anzeigen'),
            ),
            if (_shown.text.isNotEmpty)
              TextField(
                controller: _shown,
                focusNode: _shownFocus,
                autofocus: true,
                readOnly: true,
                maxLines: null,
                style: _mono,
                decoration: const InputDecoration(
                  labelText: 'Kopiere den markierten Text mit Strg+C',
                  border: OutlineInputBorder(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _dropArea(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DropTarget(
      onDragEntered: (_) => setState(() => _dragging = true),
      onDragExited: (_) => setState(() => _dragging = false),
      onDragDone: (details) {
        final file = details.files.firstOrNull;
        if (file != null) _show(file.name, file.readAsBytes);
      },
      child: Container(
        width: double.infinity,
        height: 120,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _dragging ? colors.primaryContainer : null,
          border: Border.all(color: colors.primary, width: 2),
        ),
        child: const Text('Oder zieh eine Datei auf dieses Feld.'),
      ),
    );
  }

  Widget _fileInfo(String name, Uint8List bytes) {
    final content = utf8.decode(bytes, allowMalformed: true);
    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Datei: $name'),
          Text('Größe: ${bytes.length} Byte'),
          const Text('Anfang des Inhalts:'),
          Text(
            content.length > _previewLength
                ? content.substring(0, _previewLength)
                : content,
            style: _mono,
          ),
        ],
      ),
    );
  }
}

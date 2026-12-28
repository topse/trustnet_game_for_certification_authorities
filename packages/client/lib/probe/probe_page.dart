import 'dart:convert';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../widgets/copyable_area.dart';
import 'elements_section.dart';

/// Deliberately not a certificate or key, only something to carry around.
const _sample =
    '-----BEGIN TRUSTNET PROBE-----\n'
    'RGFzIGlzdCBrZWluIFplcnRpZmlrYXQsIG51ciBlaW4gUHJvYmV0ZXh0Lg==\n'
    '-----END TRUSTNET PROBE-----\n';

const _previewLength = 200;

/// Lets a person check what the browser allows (selecting, copying, pasting and
/// exchanging files) and how the basic elements look.
class ProbePage extends StatefulWidget {
  const ProbePage({super.key});

  @override
  State<ProbePage> createState() => _ProbePageState();
}

class _ProbePageState extends State<ProbePage> {
  final _pasted = TextEditingController();

  @override
  void dispose() {
    _pasted.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          const _CopySection(),
          _PasteSection(controller: _pasted),
          _FileSection(pasted: _pasted),
          const ElementsSection(),
        ],
      ),
    ),
  );
}

class _CopySection extends StatelessWidget {
  const _CopySection();

  @override
  Widget build(BuildContext context) {
    final data = AppText.of(context).data;
    return AppWindow(
      title: 'Prüfseite: Text markieren und kopieren',
      child: CopyableArea(
        child: PaperSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Markiere diese Zeilen mit der Maus, kopiere sie mit Strg+C '
                'und füge sie unten ein.',
              ),
              Text('portal.beispiel.test', style: data),
              Text('3A:7F:09:C2:5E:B1:84:D6:0F:AA:13:6B', style: data),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasteSection extends StatelessWidget {
  const _PasteSection({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => AppWindow(
    title: 'PEM-Text einfügen',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        AppTextField(
          label: 'Füge hier mit Strg+V deinen PEM-Text ein',
          controller: controller,
          data: true,
          minLines: 4,
          maxLines: 10,
        ),
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => Text(
            '${value.text.length} Zeichen, '
            '${const LineSplitter().convert(value.text).length} Zeilen',
          ),
        ),
      ],
    ),
  );
}

class _FileSection extends StatefulWidget {
  const _FileSection({required this.pasted});

  final TextEditingController pasted;

  @override
  State<_FileSection> createState() => _FileSectionState();
}

class _FileSectionState extends State<_FileSection> {
  final _shown = TextEditingController();
  final _shownFocus = FocusNode();

  ({String name, Uint8List bytes})? _file;
  bool _readFailed = false;

  @override
  void dispose() {
    _shown.dispose();
    _shownFocus.dispose();
    super.dispose();
  }

  String get _pemText =>
      widget.pasted.text.isEmpty ? _sample : widget.pasted.text;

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
  Widget build(BuildContext context) => AppWindow(
    title: 'Dateien',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AppButton(label: 'Datei auswählen', onPressed: _chooseFile),
            AppButton.secondary(
              label: 'Datei herunterladen',
              onPressed: _download,
            ),
            AppButton.secondary(
              label: 'PEM-Text anzeigen',
              onPressed: _showPemText,
            ),
          ],
        ),
        _DropArea(onFile: _show),
        if (_readFailed)
          const InlineMessage.error(
            'Die Datei konnte nicht gelesen werden. Versuche es noch einmal.',
          ),
        if (_file case final file?)
          _FileInfo(name: file.name, bytes: file.bytes),
        if (_shown.text.isNotEmpty)
          AppTextField(
            label: 'Kopiere den markierten Text mit Strg+C',
            controller: _shown,
            focusNode: _shownFocus,
            autofocus: true,
            readOnly: true,
            maxLines: null,
            data: true,
          ),
      ],
    ),
  );
}

class _DropArea extends StatefulWidget {
  const _DropArea({required this.onFile});

  final void Function(String name, Future<Uint8List> Function() read) onFile;

  @override
  State<_DropArea> createState() => _DropAreaState();
}

class _DropAreaState extends State<_DropArea> {
  bool _dragging = false;

  @override
  Widget build(BuildContext context) => DropTarget(
    onDragEntered: (_) => setState(() => _dragging = true),
    onDragExited: (_) => setState(() => _dragging = false),
    onDragDone: (details) {
      final file = details.files.firstOrNull;
      if (file != null) widget.onFile(file.name, file.readAsBytes);
    },
    child: Bevel(
      edge: _dragging ? AppEdge.sunken : AppEdge.flat,
      color: _dragging ? Palette.paper : Palette.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      child: Text(
        _dragging
            ? 'Lass die Datei jetzt los.'
            : 'Oder zieh eine Datei auf dieses Feld.',
        textAlign: TextAlign.center,
      ),
    ),
  );
}

class _FileInfo extends StatelessWidget {
  const _FileInfo({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  @override
  Widget build(BuildContext context) {
    final content = utf8.decode(bytes, allowMalformed: true);
    return CopyableArea(
      child: PaperSheet(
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
              style: AppText.of(context).data,
            ),
          ],
        ),
      ),
    );
  }
}

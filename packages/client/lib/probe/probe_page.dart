import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../files/download.dart';
import '../files/drop_area.dart';
import '../files/file_texts.dart';
import '../files/pem_text.dart';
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
  /// The text on display, and a number that changes with every request for it.
  ({int request, String text})? _shown;

  ({String name, Uint8List bytes})? _file;
  bool _readFailed = false;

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

  void _showPemText() => setState(
    () => _shown = (request: (_shown?.request ?? 0) + 1, text: _pemText),
  );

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
            AppButton(label: FileTexts.choose, onPressed: _chooseFile),
            AppButton.secondary(
              label: 'Datei herunterladen',
              onPressed: () => downloadPem('probe.pem', _pemText),
            ),
            AppButton.secondary(
              label: FileTexts.showPem,
              onPressed: _showPemText,
            ),
          ],
        ),
        DropArea(onFile: _show),
        if (_readFailed) const InlineMessage.error(FileTexts.readFailed),
        if (_file case final file?)
          _FileInfo(name: file.name, bytes: file.bytes),
        if (_shown case final shown?)
          PemText(key: ValueKey(shown.request), pem: shown.text),
      ],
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

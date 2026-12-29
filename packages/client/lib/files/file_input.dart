import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'drop_area.dart';
import 'file_texts.dart';

/// The three ways to hand in a file: choosing it, dropping it and pasting its
/// PEM text. What is wrong with it is said right below.
class FileInput extends StatefulWidget {
  const FileInput({
    super.key,
    required this.pasted,
    required this.textLabel,
    required this.busy,
    required this.error,
    required this.onFile,
  });

  /// The text field's content; the caller keeps it.
  final TextEditingController pasted;
  final String textLabel;

  /// Something is on its way.
  final bool busy;

  /// Why the last file was not accepted.
  final String? error;

  final void Function(Uint8List bytes) onFile;

  @override
  State<FileInput> createState() => _FileInputState();
}

class _FileInputState extends State<FileInput> {
  bool _readFailed = false;

  Future<void> _choose() async {
    final file = await FilePicker.pickFile();
    if (file != null) await _read(file.name, file.readAsBytes);
  }

  Future<void> _read(String name, Future<Uint8List> Function() read) async {
    try {
      final bytes = await read();
      if (!mounted) return;
      setState(() => _readFailed = false);
      widget.onFile(bytes);
    } on Exception catch (error) {
      debugPrint('Reading "$name" failed: $error');
      if (mounted) setState(() => _readFailed = true);
    }
  }

  void _submitText() {
    setState(() => _readFailed = false);
    widget.onFile(utf8.encode(widget.pasted.text));
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Wrap(
        children: [
          AppButton(
            label: FileTexts.choose,
            onPressed: widget.busy ? null : _choose,
          ),
        ],
      ),
      DropArea(onFile: _read),
      AppTextField(
        label: widget.textLabel,
        controller: widget.pasted,
        data: true,
        minLines: 3,
        maxLines: 8,
      ),
      Wrap(
        children: [
          ValueListenableBuilder(
            valueListenable: widget.pasted,
            builder: (context, value, _) => AppButton.secondary(
              label: FileTexts.submitText,
              onPressed: widget.busy || value.text.trim().isEmpty
                  ? null
                  : _submitText,
            ),
          ),
        ],
      ),
      if (_readFailed)
        const InlineMessage.error(FileTexts.readFailed)
      else if (widget.error case final error?)
        InlineMessage.error(error),
    ],
  );
}

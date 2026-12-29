import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'file_texts.dart';

/// Takes a file that is dragged into the view.
class DropArea extends StatefulWidget {
  const DropArea({super.key, required this.onFile});

  final void Function(String name, Future<Uint8List> Function() read) onFile;

  @override
  State<DropArea> createState() => _DropAreaState();
}

class _DropAreaState extends State<DropArea> {
  bool _dragging = false;

  @override
  Widget build(BuildContext context) => DropTarget(
    // The plugin only knows positions: a page or dialog above would not keep a
    // file from arriving here.
    enable: ModalRoute.isCurrentOf(context) ?? true,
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
        _dragging ? FileTexts.dropNow : FileTexts.drop,
        textAlign: TextAlign.center,
      ),
    ),
  );
}

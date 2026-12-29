import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'download.dart';
import 'file_texts.dart';
import 'pem_text.dart';

/// Saving a PEM file and showing its text (Bildschirme.md §1).
class PemActions extends StatefulWidget {
  const PemActions({
    super.key,
    required this.pem,
    this.download,
    this.actions = const [],
  });

  final String pem;

  /// Further actions on the same file, after these.
  final List<Widget> actions;

  /// The button that saves the file; none without it.
  final ({String label, String fileName})? download;

  @override
  State<PemActions> createState() => _PemActionsState();
}

class _PemActionsState extends State<PemActions> {
  /// How often the PEM text was asked for; each request selects it anew.
  int _pemRequests = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          if (widget.download case final download?)
            AppButton.secondary(
              label: download.label,
              icon: Icons.download,
              onPressed: () => downloadPem(download.fileName, widget.pem),
            ),
          AppButton.secondary(
            label: FileTexts.showPem,
            onPressed: () => setState(() => _pemRequests++),
          ),
          ...widget.actions,
        ],
      ),
      if (_pemRequests > 0)
        PemText(key: ValueKey(_pemRequests), pem: widget.pem),
    ],
  );
}

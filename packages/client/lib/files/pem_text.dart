import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'file_texts.dart';

/// PEM text, completely selected, to be copied with the keyboard
/// (Bildschirme.md §1). A new [key] selects it again.
class PemText extends StatefulWidget {
  const PemText({super.key, required this.pem});

  final String pem;

  @override
  State<PemText> createState() => _PemTextState();
}

class _PemTextState extends State<PemText> {
  late final _text = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.pem,
      selection: TextSelection(baseOffset: 0, extentOffset: widget.pem.length),
    ),
  );
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Autofocus alone gives way to the button that was just pressed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextField(
    label: FileTexts.copyPem,
    controller: _text,
    focusNode: _focus,
    autofocus: true,
    readOnly: true,
    maxLines: null,
    data: true,
  );
}

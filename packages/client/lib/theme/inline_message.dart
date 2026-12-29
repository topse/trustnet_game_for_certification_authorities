import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// A message next to its cause, marked by sign, word and colour.
class InlineMessage extends StatelessWidget {
  const InlineMessage.error(this.text, {super.key})
    : _word = 'Fehler',
      _icon = Icons.close,
      _color = Palette.red;

  const InlineMessage.done(this.text, {super.key})
    : _word = 'Erledigt',
      _icon = Icons.check,
      _color = Palette.green;

  const InlineMessage.notice(this.text, {super.key})
    : _word = 'Hinweis',
      _icon = Icons.info_outline,
      _color = Palette.blue;

  final String text;
  final String _word;
  final IconData _icon;
  final Color _color;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: ColoredBox(
      color: _color,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: DefaultSelectionStyle.merge(
          selectionColor: Palette.ink,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Icon(_icon, color: Palette.edgeLight),
              Expanded(
                child: Text(
                  '$_word: $text',
                  style: const TextStyle(color: Palette.edgeLight),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

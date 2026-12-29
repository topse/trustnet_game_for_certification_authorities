import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../side_task_texts.dart';

/// One choice out of a few in one line: it shows the current one and opens a
/// menu of all.
class ChoiceMenu extends StatefulWidget {
  const ChoiceMenu({
    super.key,
    required this.options,
    required this.chosen,
    required this.spokenLabel,
    required this.onChoose,
  });

  final List<String> options;
  final int? chosen;

  /// What is being chosen, as the control is read aloud on its own.
  final String spokenLabel;
  final ValueChanged<int> onChoose;

  @override
  State<ChoiceMenu> createState() => _ChoiceMenuState();
}

class _ChoiceMenuState extends State<ChoiceMenu> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = switch (widget.chosen) {
      final chosen? => widget.options[chosen],
      null => SideTaskTexts.pleaseChoose,
    };
    return MenuAnchor(
      childFocusNode: _focus,
      menuChildren: [
        for (final (index, option) in widget.options.indexed)
          MenuItemButton(
            autofocus: index == (widget.chosen ?? 0),
            leadingIcon: Icon(index == widget.chosen ? Icons.check : null),
            onPressed: () => widget.onChoose(index),
            child: Text(option),
          ),
      ],
      builder: (context, menu, _) => Semantics(
        label: '${widget.spokenLabel}: $shown',
        excludeSemantics: true,
        button: true,
        onTap: menu.open,
        child: Pressable(
          onPressed: menu.isOpen ? menu.close : menu.open,
          focusNode: _focus,
          builder: (context, {required hovered, required pressed}) => Bevel(
            edge: pressed ? AppEdge.sunken : AppEdge.raised,
            color: hovered ? Palette.paper : Palette.surface,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Flexible(child: Text(shown)),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

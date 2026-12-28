import 'package:material_ui/material_ui.dart';
import 'package:pasteboard/pasteboard.dart';

/// A [SelectionArea] whose text can also be copied over plain HTTP, where the
/// browser offers no `navigator.clipboard` and Flutter's own copying does
/// nothing. Text fields inside copy as they always do.
class CopyableArea extends StatefulWidget {
  const CopyableArea({
    super.key,
    this.writeText = Pasteboard.writeText,
    required this.child,
  });

  /// Writes to the clipboard. It has to do so before it returns: the browser
  /// only allows it while it handles the key press.
  final void Function(String text) writeText;

  final Widget child;

  @override
  State<CopyableArea> createState() => _CopyableAreaState();
}

class _CopyableAreaState extends State<CopyableArea> {
  String _selected = '';

  late final _copy = _CopyAction(() {
    if (_selected.isEmpty) return;
    final focus = primaryFocus;
    widget.writeText(_selected);
    // In the browser, writing takes the focus away for a moment, and a
    // SelectionArea without focus drops its selection.
    focus?.requestFocus();
  });

  @override
  Widget build(BuildContext context) => Actions(
    // Takes the place of the copy action of the SelectionArea below.
    actions: {CopySelectionTextIntent: _copy},
    child: SelectionArea(
      onSelectionChanged: (content) => _selected = content?.plainText ?? '',
      child: widget.child,
    ),
  );
}

class _CopyAction extends ContextAction<CopySelectionTextIntent> {
  _CopyAction(this.copy);

  final VoidCallback copy;

  @override
  void invoke(CopySelectionTextIntent intent, [BuildContext? context]) {
    // Text fields below also find this action; theirs has to run instead.
    final inTextField =
        primaryFocus?.context?.findAncestorStateOfType<EditableTextState>() !=
        null;
    if (!inTextField) return copy();
    final own = callingAction;
    if (own is ContextAction<CopySelectionTextIntent>) {
      own.invoke(intent, context);
    } else {
      own?.invoke(intent);
    }
  }
}

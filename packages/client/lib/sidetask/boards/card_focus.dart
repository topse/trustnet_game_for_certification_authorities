import 'package:material_ui/material_ui.dart';

/// The focus of the cards of a board, which goes on to the next one to be
/// placed when a card is laid.
class CardFocus {
  CardFocus(int count) : _nodes = List.generate(count, (_) => FocusNode());

  final List<FocusNode> _nodes;
  bool _disposed = false;

  FocusNode operator [](int card) => _nodes[card];

  /// Once the board shows the new state.
  void moveTo(int card) => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!_disposed) _nodes[card].requestFocus();
  });

  /// To the first [unassigned] card after [card], or [card] itself if there is
  /// none.
  void moveToNext(int card, {required bool Function(int card) unassigned}) {
    for (var step = 1; step < _nodes.length; step++) {
      final next = (card + step) % _nodes.length;
      if (unassigned(next)) return moveTo(next);
    }
    moveTo(card);
  }

  void dispose() {
    _disposed = true;
    for (final node in _nodes) {
      node.dispose();
    }
  }
}

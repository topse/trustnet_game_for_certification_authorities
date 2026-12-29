import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../certificate/certificate_texts.dart';
import '../directory/directory_texts.dart';
import '../settlement/settlement_texts.dart';
import '../theme/theme.dart';
import '../widgets/copyable_area.dart';

/// A published revocation list with its time and serial numbers. It states
/// facts only; the number [highlighted] is marked, which is for resolutions.
class RevocationListView extends StatelessWidget {
  const RevocationListView({
    super.key,
    required this.list,
    this.highlighted,
    this.excerpt = false,
  });

  final PublishedRevocationList list;

  /// Marked and named first, if it is on the list.
  final String? highlighted;

  /// Only the [highlighted] number, or how many there are if it is not on the
  /// list, without anything to operate: for the projection, under a heading
  /// that names the list.
  final bool excerpt;

  @override
  Widget build(BuildContext context) {
    final serials = list.serialNumbers;
    final marked = serials.contains(highlighted) ? highlighted : null;
    Widget serial(String number) {
      final text = Text(number, style: AppText.of(context).data);
      return number == marked
          ? IntrinsicWidth(
              child: Highlight(
                label: SettlementTexts.decisive,
                compact: excerpt,
                child: text,
              ),
            )
          : text;
    }

    if (excerpt && marked != null) return serial(marked);

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (!excerpt)
          Text(
            DirectoryTexts.publishedAt(CertificateTexts.time(list.publishedAt)),
          ),
        if (serials.isEmpty)
          const Text(DirectoryTexts.noSerialNumbers)
        else if (excerpt)
          Text(DirectoryTexts.serialCount(serials.length))
        else ...[
          const Text(DirectoryTexts.serialNumbers),
          _Scrolled(
            child: Wrap(
              spacing: 24,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (marked != null) serial(marked),
                for (final number in serials)
                  if (number != marked) serial(number),
              ],
            ),
          ),
        ],
      ],
    );
    return excerpt ? content : CopyableArea(child: content);
  }
}

/// Keeps a long list from pushing what follows out of reach: it scrolls in
/// itself, also with the arrow keys.
class _Scrolled extends StatefulWidget {
  const _Scrolled({required this.child});

  final Widget child;

  @override
  State<_Scrolled> createState() => _ScrolledState();
}

class _ScrolledState extends State<_Scrolled> {
  /// At normal text size.
  static const _maxHeight = 160.0;
  static const _step = 48.0;

  final _controller = ScrollController();
  bool _focused = false;

  /// Only then there is a reason to stop here with Tab.
  bool _scrollable = false;

  bool _measured(ScrollMetricsNotification notification) {
    final scrollable = notification.metrics.maxScrollExtent > 0;
    if (scrollable != _scrollable) setState(() => _scrollable = scrollable);
    return true;
  }

  void _scroll(double by) {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    _controller.jumpTo(
      (position.pixels + by).clamp(0, position.maxScrollExtent),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.arrowDown): () => _scroll(_step),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () => _scroll(-_step),
    },
    child: Semantics(
      container: true,
      explicitChildNodes: true,
      label: DirectoryTexts.serialList,
      child: Focus(
        canRequestFocus: _scrollable,
        skipTraversal: !_scrollable,
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: FocusRing(
          visible: _focused,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.textScalerOf(context).scale(_maxHeight),
            ),
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: _measured,
              child: Scrollbar(
                controller: _controller,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _controller,
                  padding: const EdgeInsets.only(right: 16),
                  child: SizedBox(width: double.infinity, child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

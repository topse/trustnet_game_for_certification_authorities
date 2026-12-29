import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../server/api_client.dart';
import '../../theme/theme.dart';
import 'desk_model.dart';
import 'desk_texts.dart';

/// The desk with its two stations (Bildschirme.md §2.4).
class DeskWindow extends StatelessWidget {
  const DeskWindow({super.key, required this.desk});

  final DeskModel desk;

  /// Below this width, at normal text size, the stations become tabs.
  static const _columnsFrom = 560.0;

  @override
  Widget build(BuildContext context) => AppWindow(
    title: DeskTexts.title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (desk.paused) const InlineMessage.notice(DeskTexts.paused),
        if (desk.delivered case (:final id, :final customer))
          // A new node per case, so that each one is announced.
          _ReturnTarget(
            key: ValueKey(id),
            desk: desk,
            target: DeskModel.deliveredTarget,
            builder: (context, focusNode) => _Focusable(
              focusNode: focusNode,
              child: InlineMessage.done(DeskTexts.delivered(customer)),
            ),
          ),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            return constraints.maxWidth >= _columnsFrom * scale
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Expanded(child: _Counter(desk: desk)),
                      const Expanded(child: _Gate()),
                    ],
                  )
                : _Tabs(desk: desk);
          },
        ),
      ],
    ),
  );
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.desk});

  final DeskModel desk;

  @override
  Widget build(BuildContext context) {
    final open = desk.counter.where((slot) => slot.request != null).length;
    Widget tab(String station, int count, {required bool gate}) {
      final selected = desk.gateShown == gate;
      return AppButton.secondary(
        label: DeskTexts.tab(station, count),
        icon: selected ? Icons.check : null,
        selected: selected,
        onPressed: () => desk.showGate(value: gate),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            tab(DeskTexts.counter, open, gate: false),
            tab(DeskTexts.gate, 0, gate: true),
          ],
        ),
        if (desk.gateShown) const _Gate() else _Counter(desk: desk),
      ],
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.desk});

  final DeskModel desk;

  @override
  Widget build(BuildContext context) => _ReturnTarget(
    desk: desk,
    target: DeskModel.deskTarget,
    builder: (context, focusNode) => _Focusable(
      focusNode: focusNode,
      child: AppWindow(
        title: DeskTexts.counter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            for (final slot in desk.counter)
              if (slot.request case final request?)
                _ReturnTarget(
                  key: ValueKey(request.id),
                  desk: desk,
                  target: request.id,
                  builder: (context, focusNode) => _CaseCard(
                    desk: desk,
                    request: request,
                    focusNode: focusNode,
                  ),
                )
              else
                _EmptySlot(slot.lastClosed),
          ],
        ),
      ),
    ),
  );
}

/// Takes the focus when the desk is shown again and this is where it returns.
class _ReturnTarget extends StatefulWidget {
  const _ReturnTarget({
    super.key,
    required this.desk,
    required this.target,
    required this.builder,
  });

  final DeskModel desk;
  final String target;
  final Widget Function(BuildContext context, FocusNode focusNode) builder;

  @override
  State<_ReturnTarget> createState() => _ReturnTargetState();
}

class _ReturnTargetState extends State<_ReturnTarget> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (!widget.desk.takeReturnFocus(widget.target)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _focus);
}

/// Something that can be given the focus but is not reached with Tab.
class _Focusable extends StatefulWidget {
  const _Focusable({required this.focusNode, required this.child});

  final FocusNode focusNode;
  final Widget child;

  @override
  State<_Focusable> createState() => _FocusableState();
}

class _FocusableState extends State<_Focusable> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: widget.focusNode,
    skipTraversal: true,
    onFocusChange: (_) =>
        setState(() => _focused = widget.focusNode.hasPrimaryFocus),
    child: FocusRing(visible: _focused, child: widget.child),
  );
}

class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) => const AppWindow(
    title: DeskTexts.gate,
    titleColor: Palette.green,
    child: Text(DeskTexts.gateClosed),
  );
}

class _CaseCard extends WatchingWidget {
  const _CaseCard({
    required this.desk,
    required this.request,
    required this.focusNode,
  });

  final DeskModel desk;
  final RequestCase request;
  final FocusNode focusNode;

  @override
  Widget build(BuildContext context) {
    final remaining = watch(desk.countdown(request.id)!).value!;
    final failure = desk.failure(request.id);
    final refused = failure != null || desk.tooLarge(request.id);
    final urgent = desk.urgent.containsKey(request.id);
    return Pressable(
      onPressed: () => desk.open(request),
      focusNode: focusNode,
      builder: (context, {required hovered, required pressed}) => UrgentFrame(
        urgent: urgent,
        child: Bevel(
          edge: pressed ? AppEdge.sunken : AppEdge.raised,
          color: hovered ? Palette.edgeLight : Palette.paper,
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                children: [
                  UrgentMark(
                    urgent: urgent,
                    label: DeskTexts.lastMinute,
                    otherwise: CapsText(
                      DeskTexts.kind,
                      style: AppText.of(context).button,
                    ),
                  ),
                  Counter(remaining),
                ],
              ),
              Text(DeskTexts.summary(request)),
              if (refused)
                ColoredBox(
                  color: Palette.red,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      failure is NoConnectionException
                          ? DeskTexts.noAnswer
                          : DeskTexts.notAccepted,
                      style: const TextStyle(color: Palette.edgeLight),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot(this.closed);

  final ClosedCase? closed;

  @override
  Widget build(BuildContext context) => Bevel(
    edge: AppEdge.flat,
    padding: const EdgeInsets.all(8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (closed case final closed?) ...[
          Text(closed.customerName),
          switch (closed.outcome) {
            CaseOutcome.issued => const Stamp(DeskTexts.issuedStamp),
            CaseOutcome.expired => const Text(DeskTexts.expired),
          },
        ],
        const Text(DeskTexts.nextSoon),
      ],
    ),
  );
}

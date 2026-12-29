import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../server/api_client.dart';
import '../../server/countdown.dart';
import '../../sidetask/side_task_card.dart';
import '../../sidetask/side_task_model.dart';
import '../../theme/theme.dart';
import 'desk_model.dart';
import 'desk_texts.dart';
import 'notice_view.dart';

/// The desk with its two stations (Bildschirme.md §2.4).
class DeskWindow extends StatelessWidget {
  const DeskWindow({super.key, required this.desk, required this.sideTask});

  final DeskModel desk;
  final SideTaskModel sideTask;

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
        if (desk.done case (:final closed, :final decision, :final refused))
          // A new node per case, so that each one is announced.
          _ReturnTarget(
            key: ValueKey(closed.id),
            desk: desk,
            target: DeskModel.deliveredTarget,
            builder: (context, focusNode) => _Focusable(
              focusNode: focusNode,
              child: _Done(
                closed: closed,
                decision: decision,
                refused: refused,
              ),
            ),
          ),
        if (sideTask.task case final task?)
          SideTaskCard(key: ValueKey(task.id), model: sideTask, task: task),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            return constraints.maxWidth >= _columnsFrom * scale
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Expanded(child: _Counter(desk: desk)),
                      Expanded(child: _Gate(desk: desk)),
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
    final atCounter =
        (switch (desk.notice) {
          UrgentNotice(revoked: false) => 1,
          _ => 0,
        }) +
        desk.complaints.length +
        desk.counter
            .where((slot) => slot.request != null || slot.briefing != null)
            .length;
    final atGate = desk.gate
        .where((slot) => slot.connection != null || slot.briefing != null)
        .length;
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
            tab(DeskTexts.counter, atCounter, gate: false),
            tab(DeskTexts.gate, atGate, gate: true),
          ],
        ),
        if (desk.gateShown) _Gate(desk: desk) else _Counter(desk: desk),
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
            if (desk.notice case final notice?)
              _NoticeCard(key: ValueKey(notice.id), desk: desk, notice: notice),
            for (final complaint in desk.complaints)
              _Card(desk: desk, item: DeskComplaint(complaint)),
            for (final slot in desk.counter)
              if (slot.briefing case final judged?)
                _Card(desk: desk, item: DeskJudged(judged, atGate: false))
              else if (slot.request case final request?)
                _Card(desk: desk, item: DeskRequest(request))
              else
                _EmptySlot(
                  afterBriefing: desk.counter.any(
                    (s) => s.briefing != null || (s.request?.briefing ?? false),
                  ),
                  name: slot.lastClosed?.customerName,
                  outcome: switch (slot.lastClosed?.outcome) {
                    CaseOutcome.issued => const Stamp(DeskTexts.issuedStamp),
                    CaseOutcome.refused => const Stamp(DeskTexts.refusedStamp),
                    CaseOutcome.expired => const Text(DeskTexts.expired),
                    null => null,
                  },
                ),
          ],
        ),
      ),
    ),
  );
}

class _Gate extends StatelessWidget {
  const _Gate({required this.desk});

  final DeskModel desk;

  @override
  Widget build(BuildContext context) => AppWindow(
    title: DeskTexts.gate,
    titleColor: Palette.green,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final slot in desk.gate)
          if (slot.briefing case final judged?)
            _Card(desk: desk, item: DeskJudged(judged, atGate: true))
          else if (slot.connection case final connection?)
            _Card(desk: desk, item: DeskConnection(connection))
          else
            _EmptySlot(
              afterBriefing: desk.gate.any(
                (s) => s.briefing != null || (s.connection?.briefing ?? false),
              ),
              name: slot.lastClosed?.target,
              isHost: true,
              outcome: switch (slot.lastClosed?.outcome) {
                GateOutcome.trusted => const Stamp(DeskTexts.trustedStamp),
                GateOutcome.rejected => const Stamp(DeskTexts.rejectedStamp),
                GateOutcome.expired => const Text(DeskTexts.expired),
                null => null,
              },
            ),
      ],
    ),
  );
}

/// What was just done.
class _Done extends StatelessWidget {
  const _Done({
    required this.closed,
    required this.decision,
    required this.refused,
  });

  final DeskCase closed;
  final Decision? decision;
  final bool refused;

  @override
  Widget build(BuildContext context) => switch (closed) {
    // Neutral, as at the gate.
    DeskRequest() when refused => InlineMessage.notice(
      DeskTexts.refused(closed.subject),
    ),
    DeskRequest() => InlineMessage.done(DeskTexts.delivered(closed.subject)),
    DeskComplaint() => InlineMessage.done(DeskTexts.resolved(closed.subject)),
    // A judged case is closed with its resolution, not reported here; an
    // urgent notice is never handed in.
    DeskJudged() || DeskNotice() => const SizedBox.shrink(),
    // Neutral: it must not look like a verdict on the verdict.
    DeskConnection() => InlineMessage.notice(
      DeskTexts.judged(closed.subject, decision!),
    ),
  };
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

/// A case that can be opened.
class _Card extends StatelessWidget {
  _Card({required this.desk, required this.item})
    : super(key: ValueKey(item.id));

  final DeskModel desk;
  final DeskCase item;

  @override
  Widget build(BuildContext context) => _ReturnTarget(
    desk: desk,
    target: item.id,
    builder: (context, focusNode) {
      final failure = desk.failure(item.id);
      final refused =
          failure != null ||
          desk.tooLarge(item.id) ||
          switch (item) {
            DeskComplaint(:final data) => data.retryDefects.isNotEmpty,
            DeskRequest() ||
            DeskConnection() ||
            DeskJudged() ||
            DeskNotice() => false,
          };
      final urgent = desk.urgent.containsKey(item.id);
      final (kind, summary) = switch (item) {
        DeskJudged() => (DeskTexts.briefingCase, DeskTexts.readResolution),
        DeskRequest(:final data) when data.briefing => (
          '${DeskTexts.briefingCase} · ${DeskTexts.kind}',
          DeskTexts.summary(data.request),
        ),
        DeskConnection(:final data) when data.briefing => (
          '${DeskTexts.briefingCase} · ${DeskTexts.connection}',
          data.target,
        ),
        DeskRequest(:final data) => (
          DeskTexts.kind,
          DeskTexts.summary(data.request),
        ),
        DeskComplaint(:final data) => (
          DeskTexts.complaint,
          DeskTexts.complaintSummary(data),
        ),
        DeskConnection(:final data) => (DeskTexts.connection, data.target),
        // Has its own card.
        DeskNotice() => (DeskTexts.notice, item.subject),
      };
      return Pressable(
        onPressed: () => desk.open(item),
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
                        kind,
                        style: AppText.of(context).button,
                      ),
                    ),
                    if (desk.countdown(item.id) case final countdown?)
                      _TimeLeft(countdown),
                  ],
                ),
                if (item is DeskConnection)
                  _HostName(summary)
                else
                  Text(summary),
                if (item case DeskJudged(:final data)) _HostName(data.subject),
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
    },
  );
}

/// The urgent notice, on top of the counter and unlike any other card.
class _NoticeCard extends StatelessWidget {
  const _NoticeCard({super.key, required this.desk, required this.notice});

  final DeskModel desk;
  final UrgentNotice notice;

  @override
  Widget build(BuildContext context) => _ReturnTarget(
    desk: desk,
    target: notice.id,
    builder: (context, focusNode) => Pressable(
      onPressed: () => desk.open(DeskNotice(notice)),
      focusNode: focusNode,
      builder: (context, {required hovered, required pressed}) => WrongFrame(
        wrong: !notice.revoked,
        child: Bevel(
          edge: pressed ? AppEdge.sunken : AppEdge.raised,
          color: hovered ? Palette.edgeLight : Palette.paper,
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(DeskTexts.noticeHead, style: AppText.of(context).data),
              Text(DeskTexts.noticeSummary(notice.customerName)),
              if (notice.revokedAfter case final after?)
                if (notice.revoked)
                  Text(DeskTexts.revokedAfter(Counter.format(after)))
                else
                  const MissingAgain(),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TimeLeft extends WatchingWidget {
  const _TimeLeft(this.countdown);

  final Countdown countdown;

  @override
  Widget build(BuildContext context) => Counter(watch(countdown).value!);
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot({
    required this.name,
    required this.outcome,
    required this.afterBriefing,
    this.isHost = false,
  });

  /// The place stays free until the briefing case next to it is closed.
  final bool afterBriefing;

  /// [name] is a host name.
  final bool isHost;

  /// Of the case that stood here; null if there was none.
  final String? name;
  final Widget? outcome;

  @override
  Widget build(BuildContext context) => Bevel(
    edge: AppEdge.flat,
    padding: const EdgeInsets.all(8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (name case final name?) isHost ? _HostName(name) : Text(name),
        ?outcome,
        Text(afterBriefing ? DeskTexts.afterBriefing : DeskTexts.nextSoon),
      ],
    ),
  );
}

/// A host name that may wrap after a dot rather than within a word. What is
/// read aloud stays the plain name.
class _HostName extends StatelessWidget {
  const _HostName(this.name);

  final String name;

  /// A zero-width space: a place to break that shows no glyph.
  static const _breakHere = '\u200B';

  @override
  Widget build(BuildContext context) =>
      Text(name.replaceAll('.', '.$_breakHere'), semanticsLabel: name);
}

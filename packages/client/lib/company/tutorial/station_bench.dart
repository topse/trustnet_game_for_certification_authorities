import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../theme/theme.dart';
import '../company_model.dart';
import '../desk/desk_texts.dart';
import '../desk/workbench_parts.dart';
import 'station_texts.dart';

/// A run of a station as the server describes it: the order, the answers and
/// the certificate on the workbench. It knows nothing about which answer is
/// right.
class StationBench extends StatelessWidget {
  const StationBench({
    super.key,
    required this.run,
    required this.station,
    required this.company,
    required this.next,
    required this.busy,
    required this.onAction,
    required this.onAnswer,
  });

  final StationRun run;
  final Station station;
  final CompanyModel company;

  /// Attached to what is to be done next.
  final FocusNode next;
  final bool busy;
  final ValueChanged<StationAction> onAction;
  final ValueChanged<int> onAnswer;

  bool _possible(StationAction action) => run.possibleActions.contains(action);

  bool get _asking => run.choice != null && run.choice!.right == null;

  /// What the focus goes to after a click.
  Object? get _target {
    if (run.finished) return StationAction.start;
    for (final action in const [
      StationAction.computeDigest,
      StationAction.openSignature,
    ]) {
      if (_possible(action)) return action;
    }
    // A question and the way on count for more than tampering once again.
    if (_asking) return 0;
    for (final action in const [StationAction.next, StationAction.tamper]) {
      if (_possible(action)) return action;
    }
    return null;
  }

  FocusNode? _focusFor(Object what) => _target == what ? next : null;

  VoidCallback? _trigger(StationAction action) =>
      busy ? null : () => onAction(action);

  @override
  Widget build(BuildContext context) {
    // A step that is only a question has its order there.
    final order = run.instruction ?? run.choice?.question;
    final question = run.instruction == null ? null : run.choice?.question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        SegmentBar(
          label: StationTexts.step,
          value: run.finished ? run.stepCount : run.step + 1,
          max: run.stepCount,
          progress: true,
        ),
        // Only at the beginning, to leave the room to the workbench.
        if (run.step == 0) Text(run.introduction),
        if (!run.finished && order != null)
          Semantics(
            container: true,
            liveRegion: true,
            child: Text(
              order,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        if (!run.finished && question != null) Text(question),
        if (!run.finished && run.choice != null)
          // Kept when lines above come and go, and with it the focus.
          KeyedSubtree(
            key: const ValueKey('answers'),
            child: _answers(run.choice!),
          ),
        if (!run.finished && _possible(StationAction.next))
          Wrap(
            children: [
              AppButton(
                label: StationTexts.next,
                focusNode: _focusFor(StationAction.next),
                onPressed: _trigger(StationAction.next),
              ),
            ],
          ),
        LayoutBuilder(builder: _workbench),
        if (run.remark case final remark?)
          Semantics(container: true, liveRegion: true, child: Text(remark)),
        if (run.finished) ...[
          InlineMessage.done(
            [
              StationTexts.passed,
              if (run.pointsEarned case final points? when points > 0)
                StationTexts.points(points),
            ].join(' · '),
          ),
          if (run.lesson case final lesson?) PaperSheet(child: Text(lesson)),
          Wrap(
            children: [
              AppButton(
                label: StationTexts.again,
                focusNode: _focusFor(StationAction.start),
                onPressed: _trigger(StationAction.start),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _answers(StationChoice choice) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      for (final (index, answer) in choice.answers.indexed)
        if (choice.right == index)
          Semantics(
            container: true,
            liveRegion: true,
            child: _AnswerField(
              icon: Icons.check,
              text: StationTexts.right(answer),
              color: Palette.paper,
              edge: AppEdge.flat,
            ),
          )
        else if (choice.right != null)
          _AnswerField(
            icon: Icons.remove,
            text: answer,
            color: Palette.surface,
            edge: AppEdge.flat,
          )
        else ...[
          Pressable(
            key: ValueKey(index),
            focusNode: index == 0 ? _focusFor(0) : null,
            onPressed: busy ? null : () => onAnswer(index),
            builder: (context, {required hovered, required pressed}) {
              final missed = choice.miss?.answer == index;
              return _AnswerField(
                icon: missed ? Icons.close : Icons.arrow_forward,
                iconLabel: missed ? StationTexts.wrong : null,
                text: answer,
                color: hovered ? Palette.paper : Palette.surface,
                edge: pressed ? AppEdge.sunken : AppEdge.raised,
              );
            },
          ),
          if (choice.miss case final miss? when miss.answer == index)
            InlineMessage.error(
              miss.explanation,
              key: const ValueKey('explanation'),
            ),
        ],
    ],
  );

  Widget _workbench(BuildContext context, BoxConstraints constraints) {
    final wide = workbenchSideBySide(context, constraints);
    final arrow = wide ? Icons.arrow_forward : Icons.arrow_downward;
    final digest = run.digestOfContent;
    final opened = run.opened;
    Widget step(StationAction action, String label) => TriggerStep(
      label: label,
      waiting: null,
      icon: arrow,
      focusNode: _focusFor(action),
      onPressed: _trigger(action),
    );
    final content = ContentBox(
      certificate: run.certificate,
      company: company,
      tampered: run.tampered,
      contentOrigin: run.contentOrigin,
      // A question of this station asks about the key in the content.
      showsPublicKey: station == Station.sign,
      gone: (company) => company.feed.data?.company?.tutorial == null,
      actions: [
        for (final (action, label) in const [
          (StationAction.tamper, StationTexts.tamper),
          (StationAction.restore, StationTexts.restore),
        ])
          if (_possible(action))
            AppButton.secondary(
              label: label,
              focusNode: _focusFor(action),
              onPressed: _trigger(action),
            ),
      ],
    );
    final signature = run.signatureShown
        ? WorkbenchBox(
            title: DeskTexts.signature,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                if (run.lock case final lock?)
                  Row(
                    spacing: 8,
                    children: [
                      const Icon(Icons.lock),
                      Expanded(child: Text(lock)),
                    ],
                  ),
                if (run.signature case final signature?)
                  ValueField(key: ValueKey(signature), value: signature),
              ],
            ),
          )
        : null;
    final key = opened == null
        ? null
        : WorkbenchBox(
            title: DeskTexts.key,
            child: Text(StationTexts.publicKeyOf(opened.keyName)),
          );
    final digestBox = digest == null && !_possible(StationAction.computeDigest)
        ? null
        : WorkbenchBox(
            title: DeskTexts.digestOfContent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                if (digest != null)
                  Arriving(
                    key: ValueKey(digest),
                    wide: wide,
                    child: ValueField(value: digest),
                  ),
                if (_possible(StationAction.computeDigest))
                  step(StationAction.computeDigest, DeskTexts.computeDigest),
              ],
            ),
          );
    final openedBox = opened == null && !_possible(StationAction.openSignature)
        ? null
        : WorkbenchBox(
            title: DeskTexts.digestFromSignature,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                if (opened != null)
                  Arriving(
                    key: ValueKey(opened.raw),
                    wide: wide,
                    child: OpenedValue(digest: opened.digest, raw: opened.raw),
                  ),
                if (_possible(StationAction.openSignature))
                  step(StationAction.openSignature, DeskTexts.openSignature),
              ],
            ),
          );
    final comparison = digest != null && opened?.digest != null
        ? DigestComparison(
            content: digest,
            signature: opened!.digest,
            matches: digest == opened.digest,
          )
        : null;
    Widget column(List<Widget> boxes) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: boxes,
    );
    final left = [content, ?signature, ?key];
    final right = [?digestBox, ?openedBox];
    return column([
      if (wide && right.isNotEmpty)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(child: column(left)),
            Expanded(child: column(right)),
          ],
        )
      else ...[
        content,
        ?digestBox,
        ?signature,
        ?key,
        ?openedBox,
      ],
      ?comparison,
    ]);
  }
}

/// One answer, as long as it is: in normal type, unlike a button.
class _AnswerField extends StatelessWidget {
  const _AnswerField({
    required this.icon,
    required this.text,
    required this.color,
    required this.edge,
    this.iconLabel,
  });

  final IconData icon;

  /// Read aloud with the answer.
  final String? iconLabel;
  final String text;
  final Color color;
  final Border edge;

  @override
  Widget build(BuildContext context) => Bevel(
    edge: edge,
    color: color,
    padding: const EdgeInsets.all(12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Icon(icon, semanticLabel: iconLabel),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

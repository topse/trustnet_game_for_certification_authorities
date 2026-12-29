import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../certificate/certificate_actions.dart';
import '../../certificate/certificate_names.dart';
import '../../theme/theme.dart';
import '../../widgets/close_when.dart';
import '../company_model.dart';
import 'check_sentence.dart';
import 'desk_model.dart';
import 'desk_texts.dart';
import 'workbench_model.dart';

export 'workbench_model.dart' show WorkbenchMode;

/// Opens the workbench over the case. Closing it leads back to the case; the
/// answer says whether a result was put into its list.
Future<bool> showWorkbench(
  BuildContext context, {
  required DeskModel desk,
  required SignatureCheckRequest request,
  required CertificateDetails certificate,
  required String keyName,
  required WorkbenchMode mode,
}) async {
  var recorded = false;
  await showDialog<void>(
    context: context,
    builder: (context) => _WorkbenchDialog(
      desk: desk,
      request: request,
      certificate: certificate,
      keyName: keyName,
      mode: mode,
      onResult: () => recorded = true,
    ),
  );
  return recorded;
}

class _WorkbenchDialog extends WatchingWidget {
  const _WorkbenchDialog({
    required this.desk,
    required this.request,
    required this.certificate,
    required this.keyName,
    required this.mode,
    required this.onResult,
  });

  final VoidCallback onResult;
  final DeskModel desk;
  final SignatureCheckRequest request;
  final CertificateDetails certificate;
  final String keyName;
  final WorkbenchMode mode;

  @override
  Widget build(BuildContext context) {
    final model = createOnce(
      () => WorkbenchModel(
        company: desk.company,
        request: request,
        mode: mode,
        onResult: onResult,
      ),
      dispose: (model) => model.dispose(),
    );
    watch(model);
    watch(desk);
    final closeFocus = createOnce(
      FocusNode.new,
      dispose: (node) => node.dispose(),
    );
    closeRouteWhen(desk.company, (company) => !company.joined);
    final blocked = desk.paused
        ? DeskTexts.gatePaused
        : desk.openCase == null
        ? DeskTexts.goneRoundOver
        : desk.openCaseGone
        ? DeskTexts.gone
        : null;
    return AppDialog(
      title: DeskTexts.workbench,
      maxWidth: 960,
      actions: [
        AppButton(
          label: DeskTexts.close,
          focusNode: closeFocus,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Workbench(
        model: model,
        certificate: certificate,
        keyName: keyName,
        company: desk.company,
        blocked: blocked,
        gone: desk.openCase == null || desk.openCaseGone,
        focusWhenDone: closeFocus,
      ),
    );
  }
}

/// A certificate in its two parts, the key and the two digests
/// (Spielregeln.md §13.2). It states facts and never judges.
class Workbench extends WatchingWidget {
  const Workbench({
    super.key,
    required this.model,
    required this.certificate,
    required this.keyName,
    required this.company,
    required this.blocked,
    required this.gone,
    required this.focusWhenDone,
  });

  /// Takes the focus when no step is left to trigger.
  final FocusNode focusWhenDone;

  final WorkbenchModel model;
  final CertificateDetails certificate;
  final String keyName;
  final CompanyModel company;

  /// Why nothing can be triggered at the moment.
  final String? blocked;

  /// The case is not open any more, so trying again is of no use.
  final bool gone;

  /// From this width on, at normal text size, it reads from left to right.
  static const _sideBySideFrom = 720.0;

  @override
  Widget build(BuildContext context) {
    watch(model);
    final computeFocus = createOnce(
      FocusNode.new,
      dispose: (node) => node.dispose(),
    );
    final openFocus = createOnce(
      FocusNode.new,
      dispose: (node) => node.dispose(),
    );
    final comparison = createOnce(GlobalKey.new);
    final steps = model.steps;
    if (steps == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (blocked case final blocked?) InlineMessage.notice(blocked),
          // Once the case is gone, the notice says the rest.
          if (!gone)
            if (model.failure case final failure?) ...[
              InlineMessage.error(DeskTexts.failure(failure)),
              AppButton.secondary(
                label: DeskTexts.retry,
                onPressed: blocked == null ? model.load : null,
              ),
            ] else
              const Text(DeskTexts.loading),
        ],
      );
    }
    final sentence = CheckSentence(
      certificate: commonName(certificate.subject),
      keyName: keyName,
      keyOrigin: model.request.keyOrigin,
      matches: steps.matches,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (blocked case final blocked?) InlineMessage.notice(blocked),
        if (!steps.available) ...[
          Semantics(container: true, liveRegion: true, child: sentence),
          const Text(DeskTexts.noSteps),
        ] else
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
              final wide = constraints.maxWidth >= _sideBySideFrom * scale;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  _layout(
                    steps,
                    wide: wide,
                    comparison: comparison,
                    computeFocus: computeFocus,
                    openFocus: openFocus,
                  ),
                  if (model.complete)
                    Column(
                      key: comparison,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        _Comparison(steps: steps),
                        Semantics(
                          container: true,
                          liveRegion: true,
                          child: sentence,
                        ),
                      ],
                    ),
                ],
              );
            },
          ),
        if (model.recordFailure case final failure? when !gone) ...[
          InlineMessage.error(
            '${DeskTexts.failure(failure)} ${DeskTexts.notRecorded}',
          ),
          AppButton.secondary(
            label: DeskTexts.retry,
            onPressed: blocked == null ? model.record : null,
          ),
        ],
      ],
    );
  }

  Widget _layout(
    SignatureSteps steps, {
    required bool wide,
    required FocusNode computeFocus,
    required FocusNode openFocus,
    required GlobalKey comparison,
  }) {
    // The button just used disappears; the focus goes on to what is left.
    void trigger(VoidCallback step, {required FocusNode other}) {
      step();
      if (!model.complete) return other.requestFocus();
      focusWhenDone.requestFocus();
      // They appear below what is in view. At once, so nothing moves with
      // reduced motion either.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = comparison.currentContext;
        if (context == null) return;
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      });
    }

    final arrow = wide ? Icons.arrow_forward : Icons.arrow_downward;
    final content = _Content(certificate: certificate, company: company);
    final signature = _Box(
      title: DeskTexts.signature,
      child: _Value(value: steps.signature),
    );
    final key = _Box(
      title: DeskTexts.key,
      child: Text(DeskTexts.publicKeyOf(keyName, model.request.keyOrigin)),
    );
    final digest = _Box(
      title: DeskTexts.digestOfContent,
      child: model.digestShown
          ? _Arriving(
              wide: wide,
              child: _Value(value: steps.digestOfContent),
            )
          : _Step(
              label: DeskTexts.computeDigest,
              waiting: DeskTexts.notComputed,
              icon: arrow,
              focusNode: computeFocus,
              onPressed: blocked == null
                  ? () => trigger(model.computeDigest, other: openFocus)
                  : null,
            ),
    );
    final opened = _Box(
      title: DeskTexts.digestFromSignature,
      child: model.openedShown
          ? _Arriving(
              wide: wide,
              child: _Opened(steps: steps),
            )
          : _Step(
              label: DeskTexts.openSignature,
              waiting: DeskTexts.notOpened,
              icon: arrow,
              focusNode: openFocus,
              onPressed: blocked == null
                  ? () => trigger(model.openSignature, other: computeFocus)
                  : null,
            ),
    );
    const gap = SizedBox.square(dimension: 12);
    return wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [content, gap, signature, gap, key],
                ),
              ),
              gap,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [digest, gap, opened],
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              content,
              gap,
              digest,
              gap,
              signature,
              gap,
              key,
              gap,
              opened,
            ],
          );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: PaperSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: CapsText(title, style: AppText.of(context).button),
          ),
          child,
        ],
      ),
    ),
  );
}

/// The content part of the certificate with its most important fields.
class _Content extends StatelessWidget {
  const _Content({required this.certificate, required this.company});

  final CertificateDetails certificate;
  final CompanyModel company;

  @override
  Widget build(BuildContext context) {
    final ca = certificate.basicConstraints?.isCa ?? false;
    final names = certificate.subjectAltNames;
    Widget field(String label, String value) => MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          Text(value, style: AppText.of(context).data),
        ],
      ),
    );
    return _Box(
      title: DeskTexts.content,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          field(DeskTexts.subject, commonName(certificate.subject)),
          field(DeskTexts.issuerField, commonName(certificate.issuer)),
          field(DeskTexts.serialNumber, certificate.serialNumber),
          field(DeskTexts.ca, ca ? DeskTexts.yes : DeskTexts.no),
          field(
            DeskTexts.names,
            names == null || names.isEmpty ? DeskTexts.none : names.join(', '),
          ),
          AppButton.secondary(
            label: DeskTexts.allFields,
            onPressed: () => showCertificate(context, certificate, company),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    required this.waiting,
    required this.icon,
    required this.focusNode,
    required this.onPressed,
  });

  final FocusNode focusNode;
  final String label;
  final String waiting;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      AppButton.secondary(
        label: label,
        icon: icon,
        focusNode: focusNode,
        onPressed: onPressed,
      ),
      Text(waiting),
    ],
  );
}

/// Moves a result a short way from where it comes, in a few hard steps; not at
/// all with reduced motion.
class _Arriving extends StatelessWidget {
  const _Arriving({required this.wide, required this.child});

  final bool wide;
  final Widget child;

  static const _way = 24.0;
  static const _steps = 4;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 240),
      builder: (context, left, child) {
        final step = (left * _steps).ceil() / _steps * _way;
        return Transform.translate(
          offset: wide ? Offset(-step, 0) : Offset(0, -step),
          child: child,
        );
      },
      child: child,
    );
  }
}

const _short = 16;

String _shortened(String value) =>
    value.length <= _short ? value : '${value.substring(0, _short)}…';

/// A value on a screen field, shortened until clicked.
class _Value extends StatefulWidget {
  const _Value({required this.value});

  final String value;

  @override
  State<_Value> createState() => _ValueState();
}

class _ValueState extends State<_Value> {
  bool _whole = false;

  @override
  Widget build(BuildContext context) {
    final long = widget.value.length > _short;
    final text = _whole ? widget.value : _shortened(widget.value);
    final field = ScreenField(child: Text(text));
    if (!long) return field;
    return Tooltip(
      message: _whole ? DeskTexts.showLess : DeskTexts.showAll,
      child: Pressable(
        onPressed: () => setState(() => _whole = !_whole),
        builder: (context, {required hovered, required pressed}) => field,
      ),
    );
  }
}

/// What the key makes of the signature.
class _Opened extends StatelessWidget {
  const _Opened({required this.steps});

  final SignatureSteps steps;

  @override
  Widget build(BuildContext context) => switch (steps.digestFromSignature) {
    final digest? => _Value(value: digest),
    null => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        ScreenField(child: Text(_shortened(steps.rawOpened))),
        const Text(DeskTexts.unreadable),
      ],
    ),
  };
}

/// Both digests one below the other. Differing characters stand out and carry a
/// sign below, so that colour is not all that shows them.
class _Comparison extends StatefulWidget {
  const _Comparison({required this.steps});

  final SignatureSteps steps;

  @override
  State<_Comparison> createState() => _ComparisonState();
}

class _ComparisonState extends State<_Comparison> {
  bool _whole = false;

  /// Characters that stay together when the lines wrap.
  static const _group = 4;

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    final content = steps.digestOfContent;
    final signature = steps.digestFromSignature;
    final word = steps.matches ? DeskTexts.same : DeskTexts.different;
    return _Box(
      title: DeskTexts.compare,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (signature != null) ...[
            const Text(DeskTexts.compareHint),
            _lines(content, signature),
            if (content.length > _short)
              AppButton.secondary(
                label: _whole ? DeskTexts.showLess : DeskTexts.showAll,
                onPressed: () => setState(() => _whole = !_whole),
              ),
          ],
          CapsText(word, style: AppText.of(context).number),
        ],
      ),
    );
  }

  Widget _lines(String content, String signature) {
    final length = max(content.length, signature.length);
    final shown = _whole ? length : min(length, _short);
    String at(String value, int i) => i < value.length ? value[i] : ' ';
    Widget group(int start) {
      final end = min(start + _group, shown);
      final differs = [
        for (var i = start; i < end; i++) at(content, i) != at(signature, i),
      ];
      TextSpan line(String value) => TextSpan(
        children: [
          for (var i = start; i < end; i++)
            TextSpan(
              text: at(value, i),
              style: differs[i - start]
                  ? const TextStyle(
                      color: Palette.ink,
                      backgroundColor: Palette.amber,
                    )
                  : null,
            ),
        ],
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(line(content)),
          Text.rich(line(signature)),
          Text([for (final d in differs) d ? '^' : ' '].join()),
        ],
      );
    }

    return Semantics(
      label: DeskTexts.compared(
        _whole ? content : _shortened(content),
        _whole ? signature : _shortened(signature),
      ),
      excludeSemantics: true,
      child: ScreenField(
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var start = 0; start < shown; start += _group) group(start),
            if (!_whole && length > _short) const Text('…'),
          ],
        ),
      ),
    );
  }
}

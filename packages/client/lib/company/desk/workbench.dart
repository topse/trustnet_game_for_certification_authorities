import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../certificate/certificate_names.dart';
import '../../theme/theme.dart';
import '../../widgets/close_when.dart';
import '../company_model.dart';
import 'check_sentence.dart';
import 'desk_model.dart';
import 'desk_texts.dart';
import 'workbench_model.dart';
import 'workbench_parts.dart';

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
              final wide = workbenchSideBySide(context, constraints);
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
                        DigestComparison(
                          content: steps.digestOfContent,
                          signature: steps.digestFromSignature,
                          matches: steps.matches,
                        ),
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
    final content = ContentBox(certificate: certificate, company: company);
    final signature = WorkbenchBox(
      title: DeskTexts.signature,
      child: ValueField(value: steps.signature),
    );
    final key = WorkbenchBox(
      title: DeskTexts.key,
      child: Text(DeskTexts.publicKeyOf(keyName, model.request.keyOrigin)),
    );
    final digest = WorkbenchBox(
      title: DeskTexts.digestOfContent,
      child: model.digestShown
          ? Arriving(
              wide: wide,
              child: ValueField(value: steps.digestOfContent),
            )
          : TriggerStep(
              label: DeskTexts.computeDigest,
              waiting: DeskTexts.notComputed,
              icon: arrow,
              focusNode: computeFocus,
              onPressed: blocked == null
                  ? () => trigger(model.computeDigest, other: openFocus)
                  : null,
            ),
    );
    final opened = WorkbenchBox(
      title: DeskTexts.digestFromSignature,
      child: model.openedShown
          ? Arriving(
              wide: wide,
              child: OpenedValue(
                digest: steps.digestFromSignature,
                raw: steps.rawOpened,
              ),
            )
          : TriggerStep(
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

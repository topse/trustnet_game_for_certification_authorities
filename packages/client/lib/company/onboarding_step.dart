import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../certificate/certificate_actions.dart';
import '../files/download.dart';
import '../files/file_input.dart';
import '../server/api_client.dart';
import '../theme/theme.dart';
import '../widgets/copyable_area.dart';
import 'company_model.dart';
import 'company_texts.dart';
import 'onboarding_model.dart';
import 'onboarding_texts.dart';
import 'xca_language.dart';

/// Where a company gets its CA certificate (Spielregeln.md §2). [children]
/// stand below it.
class OnboardingStep extends WatchingWidget {
  const OnboardingStep({
    super.key,
    required this.model,
    required this.company,
    required this.xca,
    required this.onboarding,
    this.languageSwitch = true,
    this.children = const [],
  });

  /// Kept by the caller, so that what was entered outlasts this widget.
  final OnboardingModel onboarding;

  /// Off where the page around it already offers the choice.
  final bool languageSwitch;

  final CompanyModel model;
  final CompanyView company;
  final XcaLanguageModel xca;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    watch(onboarding);
    final language = watch(xca).language;
    final view = company.onboarding;
    final possible = view.submissionPossible;

    final input = FileInput(
      pasted: onboarding.pasted,
      textLabel: OnboardingTexts.pasteLabel,
      busy: model.busy,
      error: onboarding.fileTooLarge
          ? OnboardingTexts.fileTooLarge
          : switch (onboarding.submitFailure) {
              final failure? => CompanyTexts.failure(failure),
              null => null,
            },
      onFile: onboarding.submit,
    );

    return AppWindow(
      title: OnboardingTexts.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (!possible) InlineMessage.notice(_whyNot(company.game)),
          if (languageSwitch) XcaLanguageSwitch(xca),
          if (view.issued case final issued?) ...[
            _Issued(
              onboarding: onboarding,
              company: company,
              issued: issued,
              language: language,
            ),
            if (onboarding.replacing && possible) ...[
              _Steps(OnboardingTexts.requestSteps(company.name, language)),
              input,
            ] else if (possible)
              Wrap(
                children: [
                  AppButton.secondary(
                    label: OnboardingTexts.submitAnother,
                    onPressed: onboarding.replace,
                  ),
                ],
              ),
          ] else ...[
            const Text(OnboardingTexts.intro),
            _Steps(OnboardingTexts.requestSteps(company.name, language)),
            if (possible) input,
          ],
          ...children,
        ],
      ),
    );
  }

  String _whyNot(GameStatus game) => switch (game) {
    GameStatus(state: GameState.round, round: RoundStatus(paused: true)) =>
      OnboardingTexts.paused,
    GameStatus(state: GameState.round) => CompanyTexts.failure(
      const RefusedException(ApiErrorCode.notDuringRound),
    ),
    _ => OnboardingTexts.notNow,
  };
}

class _Steps extends StatelessWidget {
  const _Steps(this.steps);

  final List<String> steps;

  @override
  Widget build(BuildContext context) => CopyableArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [for (final step in steps) Text(step)],
    ),
  );
}

/// The two signed certificates and the confirmation of their import.
class _Issued extends StatelessWidget {
  const _Issued({
    required this.onboarding,
    required this.company,
    required this.issued,
    required this.language,
  });

  final OnboardingModel onboarding;
  final CompanyView company;
  final IssuedCa issued;
  final XcaLanguage language;

  @override
  Widget build(BuildContext context) {
    final ticked = onboarding.imported(issued.certificate);
    final refusedAsOutdated = switch (onboarding.confirmFailure) {
      RefusedException(code: ApiErrorCode.actionNotPossible) => true,
      _ => false,
    };
    final possible = company.onboarding.submissionPossible;
    final busy = onboarding.company.busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        // A new node per certificate, so that each one is announced.
        Semantics(
          key: ValueKey(issued.certificate.fingerprint),
          container: true,
          liveRegion: true,
          child: const Text(OnboardingTexts.signed),
        ),
        if (issued.nameChanged)
          InlineMessage.notice(OnboardingTexts.nameSet('${company.name} CA')),
        _Certificate(
          heading: OnboardingTexts.root,
          certificate: issued.root,
          fileName: rootFileName,
          downloadLabel: OnboardingTexts.downloadRoot,
          model: onboarding.company,
          downloadFocus: onboarding.downloadFocus,
        ),
        _Certificate(
          heading: OnboardingTexts.ownCa,
          certificate: issued.certificate,
          fileName: caFileName(company.namespace),
          downloadLabel: OnboardingTexts.downloadCa,
          model: onboarding.company,
          onDownload: () => onboarding.downloaded(issued.certificate),
        ),
        if (onboarding.replaced(issued.certificate) && !refusedAsOutdated)
          const InlineMessage.notice(OnboardingTexts.newCertificate),
        _Steps(OnboardingTexts.importSteps(language)),
        const Text(OnboardingTexts.importHelp),
        MergeSemantics(
          child: Row(
            spacing: 8,
            children: [
              Checkbox(
                value: ticked,
                onChanged: (value) => onboarding.tickImported(
                  issued.certificate,
                  value: value ?? false,
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => onboarding.tickImported(
                    issued.certificate,
                    value: !ticked,
                  ),
                  child: const Text(OnboardingTexts.imported),
                ),
              ),
            ],
          ),
        ),
        if (!ticked) const Text(OnboardingTexts.tickFirst),
        Wrap(
          children: [
            AppButton(
              label: OnboardingTexts.finish,
              onPressed: ticked && possible && !busy
                  ? onboarding.confirmImport
                  : null,
            ),
          ],
        ),
        if (onboarding.confirmFailure case final failure?)
          InlineMessage.error(switch (failure) {
            // The server refuses this way when the certificate is outdated.
            RefusedException(code: ApiErrorCode.actionNotPossible) =>
              OnboardingTexts.newCertificate,
            _ => CompanyTexts.failure(failure),
          }),
      ],
    );
  }
}

class _Certificate extends StatelessWidget {
  const _Certificate({
    required this.heading,
    required this.certificate,
    required this.fileName,
    required this.downloadLabel,
    required this.model,
    this.downloadFocus,
    this.onDownload,
  });

  final CompanyModel model;
  final FocusNode? downloadFocus;
  final VoidCallback? onDownload;
  final String heading;
  final CertificateDetails certificate;
  final String fileName;
  final String downloadLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(heading, style: AppText.of(context).number),
        CertificateActions(
          certificate: certificate,
          fileName: fileName,
          downloadLabel: downloadLabel,
          company: model,
          downloadFocus: downloadFocus,
          onDownload: onDownload,
        ),
      ],
    ),
  );
}

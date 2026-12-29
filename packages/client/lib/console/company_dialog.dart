import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../theme/theme.dart';
import '../widgets/close_when.dart';
import '../widgets/company_status.dart';
import '../widgets/confirmation.dart';
import '../widgets/copyable_area.dart';
import 'console_model.dart';
import 'console_texts.dart';
import 'notice_state.dart';

/// What the facilitator sees and can do about one company. It follows the
/// [model] and goes away with the company.
class CompanyDialog extends WatchingWidget {
  const CompanyDialog({super.key, required this.model, required this.slug});

  final ConsoleModel model;
  final String slug;

  ConsoleCompany? _company(ConsoleModel model) => model
      .feed
      .data
      ?.view
      ?.companies
      .where((company) => company.slug == slug)
      .firstOrNull;

  /// True of what the console knows: the server offers the reset for an
  /// operational company outside of rounds, until the game ends.
  String? _whyNotResettable(ConsoleCompany company, GameState state) =>
      switch (state) {
        _ when company.onboardingResettable => null,
        GameState.round => ConsoleTexts.notResettableInRound,
        GameState.ended => ConsoleTexts.notResettableAfterGame,
        _ => ConsoleTexts.notResettableYet,
      };

  @override
  Widget build(BuildContext context) {
    final codeShown = createOnce(
      () => ValueNotifier(false),
      dispose: (notifier) => notifier.dispose(),
    );
    final showCode = watch(codeShown).value;
    watch(model);
    closeRouteWhen(model, (model) => _company(model) == null);
    final company = _company(model);
    // Still built while the route leaves.
    if (company == null) return const SizedBox.shrink();
    final game = model.feed.data!.view!.game;

    return AppDialog(
      title: company.name,
      maxWidth: 640,
      actions: [
        AppButton(
          label: ConsoleTexts.close,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(ConsoleTexts.devices(company.deviceCount)),
          Text(
            ConsoleTexts.companyState(operationalStatus(company.operational)),
          ),
          AppButton.secondary(
            label: company.held
                ? ConsoleTexts.release
                : ConsoleTexts.holdCompany,
            icon: company.held ? Icons.play_arrow : Icons.pause,
            onPressed: model.busy
                ? null
                : () => model.holdCompany(slug, held: !company.held),
          ),
          Text(company.held ? ConsoleTexts.isHeld : ConsoleTexts.holdHint),
          AppButton.secondary(
            label: ConsoleTexts.showJoinCode,
            onPressed: () => codeShown.value = true,
          ),
          if (showCode)
            CopyableArea(
              child: Text(
                ConsoleTexts.joinCode(company.joinCode),
                style: AppText.of(context).data,
              ),
            ),
          AppButton.secondary(
            label: ConsoleTexts.resetOnboarding,
            onPressed: company.onboardingResettable && !model.busy
                ? () => _reset(context)
                : null,
          ),
          if (_whyNotResettable(company, game.state) case final reason?)
            Text(reason),
          if (model.companyFailure case (slug: final failed, :final failure)
              when failed == slug)
            InlineMessage.error(ConsoleTexts.failure(failure)),
          const Heading(ConsoleTexts.issuedCertificates),
          Text(ConsoleTexts.counterLine(company.counter)),
          if (company.counter.issued.isEmpty)
            const Text(ConsoleTexts.nothingIssued),
          for (final record in company.counter.issued) _Issued(record),
          const Heading(ConsoleTexts.refusedRequests),
          if (company.counter.refused.isEmpty)
            const Text(ConsoleTexts.nothingRefused),
          for (final record in company.counter.refused) _Refused(record),
          const Heading(ConsoleTexts.notice),
          if (company.notice case final notice?) ...[
            Text(ConsoleTexts.noticeAbout(notice)),
            NoticeState(
              model: model,
              view: model.feed.data!.view!,
              notice: notice,
              held: company.held,
            ),
            Text(ConsoleTexts.noticeUses(notice.uses)),
          ] else
            const Text(ConsoleTexts.noNotice),
          const Heading(ConsoleTexts.gate),
          Text(ConsoleTexts.gateCounts(company.gate)),
          if (company.gate.verdicts.isEmpty)
            const Text(ConsoleTexts.noVerdicts),
          for (final record in company.gate.verdicts) _Verdict(record),
        ],
      ),
    );
  }

  Future<void> _reset(BuildContext context) async {
    final confirmed = await confirm(
      context,
      caption: ConsoleTexts.resetOnboarding,
      model: model,
      consequence: (model) => switch (_company(model)) {
        ConsoleCompany(onboardingResettable: true, :final name) =>
          ConsoleTexts.resetConsequence(name),
        _ => null,
      },
    );
    if (confirmed) await model.resetOnboarding(slug);
  }
}

/// One certificate the company has issued.
class _Issued extends StatelessWidget {
  const _Issued(this.record);

  final IssuedRecord record;

  @override
  Widget build(BuildContext context) => PaperSheet(
    child: CopyableArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text(ConsoleTexts.issued(record)),
          Text(record.hostName, style: AppText.of(context).data),
          if (record.attack case final attack?)
            Text(ConsoleTexts.attackSigned(attack)),
          if (record.defects.isEmpty) const Text(ConsoleTexts.flawless),
          for (final defect in record.defects)
            Text(ConsoleTexts.defect(defect, round: record.round)),
          if (record.complaint case final state?)
            Text(ConsoleTexts.complaint(state)),
        ],
      ),
    ),
  );
}

/// One request the company has refused.
class _Refused extends StatelessWidget {
  const _Refused(this.record);

  final RefusedRecord record;

  @override
  Widget build(BuildContext context) => PaperSheet(
    child: CopyableArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text(ConsoleTexts.refused(record)),
          Text(record.hostName, style: AppText.of(context).data),
          Text(ConsoleTexts.refusalReason(record.reason)),
          Text(ConsoleTexts.requestWas(record.attack)),
          if (record.reasonRight case final right?)
            Text(ConsoleTexts.reasonRight(right)),
        ],
      ),
    ),
  );
}

/// One verdict the company has given at the gate.
class _Verdict extends StatelessWidget {
  const _Verdict(this.record);

  final GateVerdictRecord record;

  @override
  Widget build(BuildContext context) => PaperSheet(
    child: CopyableArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Text(ConsoleTexts.verdict(record)),
          Text(record.source),
          Text(ConsoleTexts.decision(record)),
          if (record.reasonRight case final right?)
            Text(ConsoleTexts.reasonRight(right)),
        ],
      ),
    ),
  );
}

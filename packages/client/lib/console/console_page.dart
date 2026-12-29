import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../services.dart';
import '../theme/theme.dart';
import '../widgets/centered_page.dart';
import '../widgets/company_status.dart';
import '../widgets/confirmation.dart';
import '../widgets/connection_lost.dart';
import '../widgets/copyable_area.dart';
import 'company_dialog.dart';
import 'console_model.dart';
import 'console_texts.dart';
import 'info_dialog.dart';

/// The facilitator's view under `/leitstand`.
class ConsolePage extends WatchingWidget {
  const ConsolePage({super.key});

  @override
  Widget build(BuildContext context) {
    final model = createOnce(
      ConsoleModel.new,
      dispose: (model) => model.dispose(),
    );
    watch(model);
    final data = model.feed.data;
    final view = data?.view;
    return TopAlignedPage(
      header: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (model.feed.connectionLost) const ConnectionLost(),
          if (data == null)
            const AppWindow(
              title: ConsoleTexts.title,
              child: Text(ConsoleTexts.loading),
            )
          else if (view != null)
            _Control(model: model, view: view)
          else
            _Login(model: model),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (view != null) ...[
            _Projection(model: model, view: view),
            _Companies(model: model, companies: view.companies),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton.secondary(
                label: ConsoleTexts.info,
                icon: Icons.info_outline,
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => const InfoDialog(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Login extends WatchingWidget {
  const _Login({required this.model});

  final ConsoleModel model;

  @override
  Widget build(BuildContext context) {
    final password = createOnce(
      TextEditingController.new,
      dispose: (controller) => controller.dispose(),
    );
    void logIn() => model.logIn(password.text);
    return AppWindow(
      title: ConsoleTexts.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (model.sessionLost)
            const InlineMessage.notice(ConsoleTexts.sessionLost),
          AppTextField(
            label: ConsoleTexts.passwordLabel,
            controller: password,
            obscure: true,
            autofocus: true,
            errorText: switch (model.failure) {
              final failure? => ConsoleTexts.failure(failure),
              null => null,
            },
            onSubmitted: (_) => logIn(),
          ),
          AppButton(
            label: ConsoleTexts.logIn,
            onPressed: model.busy ? null : logIn,
          ),
        ],
      ),
    );
  }
}

/// State of the game and the steps it allows.
class _Control extends WatchingWidget {
  const _Control({required this.model, required this.view});

  final ConsoleModel model;
  final ConsoleView view;

  @override
  Widget build(BuildContext context) {
    final remaining = watch(model.feed.countdown).value;
    final round = view.game.round;
    return AppWindow(
      title: ConsoleTexts.title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            ConsoleTexts.state(view.game.state),
            style: AppText.of(context).heading,
          ),
          if (round != null)
            Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(ConsoleTexts.round(round.number, round.topic)),
                if (remaining != null) Counter(remaining),
                if (round.paused)
                  CapsText(
                    ConsoleTexts.pause,
                    style: AppText.of(context).button,
                  ),
              ],
            ),
          if (view.possibleActions.isEmpty)
            const Text(ConsoleTexts.noActions)
          else
            Wrap(
              key: const ValueKey('actions'),
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (index, action) in view.possibleActions.indexed)
                  _ActionButton(
                    // Keeps the focus on the same step when the buttons change.
                    key: ValueKey(action),
                    model: model,
                    action: action,
                    round: round?.number,
                    primary: index == 0,
                  ),
              ],
            ),
          if (model.failure case final failure?)
            InlineMessage.error(ConsoleTexts.failure(failure)),
        ],
      ),
    );
  }
}

/// A step of the game; one that can't be undone asks first.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.model,
    required this.action,
    required this.round,
    required this.primary,
  });

  final ConsoleModel model;
  final GameAction action;
  final int? round;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final caption = ConsoleTexts.action(action, round);
    final onPressed = model.stepsDisabled ? null : () => _run(context, caption);
    return primary
        ? AppButton(label: caption, onPressed: onPressed)
        : AppButton.secondary(label: caption, onPressed: onPressed);
  }

  Future<void> _run(BuildContext context, String caption) async {
    final consequence = ConsoleTexts.consequence(action, round);
    if (consequence != null) {
      final confirmed = await confirm(
        context,
        caption: caption,
        model: model,
        consequence: (model) =>
            model.feed.data?.view == null ? null : consequence,
      );
      if (!confirmed) return;
    }
    await model.act(action);
  }
}

/// The window for the beamer and the address it shows.
class _Projection extends StatelessWidget {
  const _Projection({required this.model, required this.view});

  final ConsoleModel model;
  final ConsoleView view;

  @override
  Widget build(BuildContext context) => AppWindow(
    title: ConsoleTexts.projection,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        AppButton.secondary(
          label: ConsoleTexts.openProjection,
          icon: Icons.open_in_new,
          onPressed: di<BrowserActions>().openProjection,
        ),
        CopyableArea(
          child: Wrap(
            spacing: 8,
            children: [
              const Text(ConsoleTexts.gameAddress),
              Text(view.selectedAddress, style: AppText.of(context).data),
            ],
          ),
        ),
        if (view.gameAddresses.length > 1) ...[
          const Text(ConsoleTexts.chooseAddress),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final address in view.gameAddresses)
                Semantics(
                  selected: address == view.selectedAddress,
                  child: AppButton.secondary(
                    label: address,
                    icon: address == view.selectedAddress ? Icons.check : null,
                    onPressed: model.busy
                        ? null
                        : () => model.selectAddress(address),
                  ),
                ),
            ],
          ),
        ],
        if (view.gameAddresses.every(_isLocalhost))
          const InlineMessage.notice(ConsoleTexts.noNetwork),
        AppButton.secondary(
          label: ConsoleTexts.searchAddresses,
          icon: Icons.refresh,
          onPressed: model.busy ? null : model.refreshAddresses,
        ),
        if (model.addressFailure case final failure?)
          InlineMessage.error(ConsoleTexts.failure(failure)),
      ],
    ),
  );
}

/// The server offers this address only when it found no network.
bool _isLocalhost(String address) => Uri.parse(address).host == 'localhost';

/// The companies; a click on one opens its details.
class _Companies extends StatelessWidget {
  const _Companies({required this.model, required this.companies});

  final ConsoleModel model;
  final List<ConsoleCompany> companies;

  @override
  Widget build(BuildContext context) => AppWindow(
    title: ConsoleTexts.companies,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (companies.isEmpty) const Text(ConsoleTexts.noCompanies),
        for (final company in companies)
          Wrap(
            key: ValueKey(company.slug),
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              AppButton.secondary(
                label: company.name,
                onPressed: () => _open(context, company.slug),
              ),
              Text(operationalStatus(company.operational)),
              SizedBox(
                width: double.infinity,
                child: Text(ConsoleTexts.counterLine(company.counter)),
              ),
              SizedBox(
                width: double.infinity,
                child: Text(ConsoleTexts.gateLine(company.gate)),
              ),
            ],
          ),
        // A company that is gone has no dialog left to say this in.
        if (model.companyFailure case (:final slug, :final failure)
            when companies.every((company) => company.slug != slug))
          InlineMessage.error(ConsoleTexts.failure(failure)),
      ],
    ),
  );

  void _open(BuildContext context, String slug) {
    model.forgetCompanyFailure();
    showDialog<void>(
      context: context,
      builder: (context) => CompanyDialog(model: model, slug: slug),
    );
  }
}

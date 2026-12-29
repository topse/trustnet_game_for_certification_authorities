import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../services.dart';
import '../theme/theme.dart';
import '../widgets/centered_page.dart';
import '../widgets/confirmation.dart';
import '../widgets/connection_lost.dart';
import '../widgets/copyable_area.dart';
import 'company_dialog.dart';
import 'console_model.dart';
import 'console_texts.dart';
import 'history_page.dart';
import 'notice_state.dart';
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
      maxWidth: 1080,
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
            if (view.settlement case final settlement?)
              _Settlement(model: model, settlement: settlement),
            _Projection(model: model, view: view),
            _Settings(model: model, view: view),
            _Companies(model: model, view: view),
            if (view.possibleActions.contains(GameAction.newGame))
              _NewGame(model: model),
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
    // A new game is no step of the game and stands apart, further down.
    final steps = [
      for (final action in view.possibleActions)
        if (action != GameAction.newGame &&
            (action != GameAction.startNextRound ||
                view.settlement?.proposedRound != null))
          action,
    ];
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
          if (view.sideTask case final kind?)
            Text(ConsoleTexts.drawnSideTask(kind)),
          Wrap(
            spacing: 16,
            children: [
              Text(ConsoleTexts.trust(view.trust)),
              if (view.game.state == GameState.round)
                Text(ConsoleTexts.runningDamage(view.runningDamage)),
            ],
          ),
          if (view.settlement case ConsoleSettlement(
            outage: true,
            :final trustAfterOutage,
          ))
            InlineMessage.notice(ConsoleTexts.outage(trustAfterOutage)),
          SizedBox(
            width: double.infinity,
            // The history follows the steps: beside them where there is room,
            // and after them for Tab.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 12,
              children: [
                if (steps.isEmpty)
                  const Text(ConsoleTexts.noActions)
                else
                  Wrap(
                    key: const ValueKey('actions'),
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final (index, action) in steps.indexed)
                        _ActionButton(
                          // Keeps the focus on the same step when the buttons change.
                          key: ValueKey(action),
                          model: model,
                          action: action,
                          round: round?.number,
                          settlement: view.settlement,
                          primary: index == 0,
                        ),
                    ],
                  ),
                AppButton.secondary(
                  label: ConsoleTexts.history,
                  icon: Icons.history,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => HistoryPage(console: model),
                    ),
                  ),
                ),
              ],
            ),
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
    required this.settlement,
    required this.primary,
  });

  final ConsoleSettlement? settlement;

  final ConsoleModel model;
  final GameAction action;
  final int? round;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final caption = ConsoleTexts.action(
      action,
      round,
      trustAfterOutage: settlement?.trustAfterOutage,
      nextRound: settlement?.proposedRound,
    );
    final onPressed = model.stepsDisabled ? null : () => _run(context, caption);
    return primary
        ? AppButton(label: caption, onPressed: onPressed)
        : AppButton.secondary(label: caption, onPressed: onPressed);
  }

  Future<void> _run(BuildContext context, String caption) async {
    final consequence = ConsoleTexts.consequence(
      action,
      round,
      outage: settlement?.outage ?? false,
    );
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
    await model.act(
      action,
      round: action == GameAction.startNextRound
          ? settlement?.proposedRound
          : null,
    );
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

/// What the facilitator chooses in the settlement.
class _Settlement extends StatelessWidget {
  const _Settlement({required this.model, required this.settlement});

  final ConsoleModel model;
  final ConsoleSettlement settlement;

  @override
  Widget build(BuildContext context) => AppWindow(
    title: ConsoleTexts.settlement,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(ConsoleTexts.step(settlement.step)),
        const Heading(ConsoleTexts.attack),
        if (settlement.attacks.isEmpty) const Text(ConsoleTexts.noAttacks),
        for (final choice in settlement.attacks)
          AppButton.secondary(
            key: ValueKey(choice.id),
            label: ConsoleTexts.attackChoice(choice),
            icon: choice.id == settlement.selectedAttack ? Icons.check : null,
            selected: choice.id == settlement.selectedAttack,
            onPressed: model.busy ? null : () => model.selectAttack(choice.id),
          ),
        if (settlement.nextRounds.isNotEmpty) ...[
          const Heading(ConsoleTexts.anyRound),
          for (final choice in settlement.nextRounds)
            AppButton.secondary(
              key: ValueKey('round ${choice.number}'),
              label: ConsoleTexts.roundChoice(choice),
              onPressed: model.stepsDisabled
                  ? null
                  : () => model.act(
                      GameAction.startNextRound,
                      round: choice.number,
                    ),
            ),
        ],
      ],
    ),
  );
}

/// What can be set between the rounds (Bildschirme.md §4).
class _Settings extends StatelessWidget {
  const _Settings({required this.model, required this.view});

  final ConsoleModel model;
  final ConsoleView view;

  /// The buttons that change the round's length, in minutes.
  static const _lengthSteps = [-5, -1, 1, 5];

  @override
  Widget build(BuildContext context) {
    final settings = view.settings;
    final changeable = view.settingsChangeable && !model.busy;
    Widget choice(
      String label, {
      required bool selected,
      required GameSettings to,
    }) => AppButton.secondary(
      label: label,
      icon: selected ? Icons.check : null,
      selected: selected,
      onPressed: changeable ? () => model.changeSettings(to) : null,
    );
    Widget length(int by) {
      final minutes = (settings.roundMinutes + by).clamp(
        GameSettings.minRoundMinutes,
        GameSettings.maxRoundMinutes,
      );
      return AppButton.secondary(
        label: ConsoleTexts.lengthStep(by),
        semanticLabel: ConsoleTexts.lengthStepSpoken(by),
        onPressed: changeable && minutes != settings.roundMinutes
            ? () =>
                  model.changeSettings(settings.copyWith(roundMinutes: minutes))
            : null,
      );
    }

    return AppWindow(
      title: ConsoleTexts.settings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const Heading(ConsoleTexts.difficulty),
          const Text(ConsoleTexts.difficultyHint),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final difficulty in Difficulty.values)
                choice(
                  ConsoleTexts.difficultyName(difficulty),
                  selected: difficulty == settings.difficulty,
                  to: settings.copyWith(difficulty: difficulty),
                ),
            ],
          ),
          const Heading(ConsoleTexts.roundLength),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final by in _lengthSteps.where((by) => by < 0)) length(by),
              Text(
                ConsoleTexts.minutes(settings.roundMinutes),
                style: AppText.of(context).data,
              ),
              for (final by in _lengthSteps.where((by) => by > 0)) length(by),
            ],
          ),
          const Heading(ConsoleTexts.sideTasks),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final mode in SideTaskMode.values)
                choice(
                  ConsoleTexts.sideTaskMode(mode),
                  selected: mode == settings.sideTasks,
                  to: settings.copyWith(sideTasks: mode),
                ),
            ],
          ),
          if (!view.settingsChangeable) const Text(ConsoleTexts.settingsFixed),
          if (model.settingsFailure case final failure?)
            InlineMessage.error(ConsoleTexts.failure(failure)),
        ],
      ),
    );
  }
}

/// Starting over, apart from the steps of the game.
class _NewGame extends StatelessWidget {
  const _NewGame({required this.model});

  final ConsoleModel model;

  @override
  Widget build(BuildContext context) => AppWindow(
    title: ConsoleTexts.gameManagement,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        const Text(ConsoleTexts.newGameHint),
        AppButton.secondary(
          label: ConsoleTexts.newGame,
          icon: Icons.restart_alt,
          onPressed: model.stepsDisabled ? null : () => _ask(context),
        ),
      ],
    ),
  );

  Future<void> _ask(BuildContext context) async {
    final confirmed = await confirm(
      context,
      caption: ConsoleTexts.newGame,
      model: model,
      consequence: (model) =>
          model.feed.data?.view?.possibleActions.contains(GameAction.newGame) ??
              false
          ? ConsoleTexts.newGameConsequence
          : null,
    );
    if (confirmed) await model.act(GameAction.newGame);
  }
}

/// The companies with their figures; a click on one opens its details.
class _Companies extends StatelessWidget {
  const _Companies({required this.model, required this.view});

  final ConsoleModel model;
  final ConsoleView view;

  /// Below this width, at normal text size, each company stands on its own.
  static const _tableFrom = 900.0;

  static const _columns = [
    ConsoleTexts.company,
    ConsoleTexts.companyStatus,
    ConsoleTexts.counterColumn,
    ConsoleTexts.gateColumn,
    ConsoleTexts.hints,
    ConsoleTexts.sideTaskColumn,
    ConsoleTexts.points,
    ConsoleTexts.lastActive,
  ];

  List<Widget> _cells(BuildContext context, ConsoleCompany company) => [
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        AppButton.secondary(
          label: company.name,
          onPressed: () => _open(context, company.slug),
        ),
        Text(ConsoleTexts.deviceCount(company.deviceCount)),
        if (company.held)
          const Highlight(
            label: ConsoleTexts.held,
            compact: true,
            child: SizedBox.shrink(),
          ),
      ],
    ),
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(ConsoleTexts.stateOf(company)),
        if (company.notice case final notice?)
          NoticeState(
            model: model,
            view: view,
            notice: notice,
            held: company.held,
          ),
      ],
    ),
    Text(ConsoleTexts.tally(company.counterTally)),
    Text(ConsoleTexts.tally(company.gateTally)),
    Text('${company.hints}'),
    Text(ConsoleTexts.sideTaskState(company.sideTask)),
    Text('${company.points}'),
    _LastActive(
      model: model,
      view: view,
      since: company.sinceLastVerdict,
      held: company.held,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final companies = view.companies;
    return AppWindow(
      title: ConsoleTexts.companies,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (companies.isEmpty)
            const Text(ConsoleTexts.noCompanies)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                return constraints.maxWidth >= _tableFrom * scale
                    ? _table(context)
                    : _list(context);
              },
            ),
          // A company that is gone has no dialog left to say this in.
          if (model.companyFailure case (:final slug, :final failure)
              when companies.every((company) => company.slug != slug))
            InlineMessage.error(ConsoleTexts.failure(failure)),
        ],
      ),
    );
  }

  Widget _table(BuildContext context) {
    Widget padded(Widget child) =>
        Padding(padding: const EdgeInsets.all(6), child: child);
    return Table(
      // No column gets narrower than its longest word.
      columnWidths: const {
        0: IntrinsicColumnWidth(flex: 2),
        1: IntrinsicColumnWidth(flex: 1),
        2: IntrinsicColumnWidth(flex: 2),
        3: IntrinsicColumnWidth(flex: 2),
        4: IntrinsicColumnWidth(),
        5: IntrinsicColumnWidth(),
        6: IntrinsicColumnWidth(),
        7: IntrinsicColumnWidth(flex: 1),
      },
      border: const TableBorder(
        horizontalInside: BorderSide(
          color: Palette.edgeDark,
          width: AppEdge.width,
        ),
      ),
      children: [
        TableRow(
          children: [
            for (final column in _columns)
              padded(Text(column, style: AppText.of(context).data)),
          ],
        ),
        for (final company in view.companies)
          TableRow(
            key: ValueKey(company.slug),
            children: [
              for (final cell in _cells(context, company)) padded(cell),
            ],
          ),
      ],
    );
  }

  Widget _list(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      for (final company in view.companies)
        PaperSheet(
          key: ValueKey(company.slug),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              for (final (index, cell) in _cells(context, company).indexed)
                if (index == 0)
                  cell
                else
                  MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_columns[index], style: AppText.of(context).data),
                        cell,
                      ],
                    ),
                  ),
            ],
          ),
        ),
    ],
  );

  void _open(BuildContext context, String slug) {
    model.forgetCompanyFailure();
    showDialog<void>(
      context: context,
      builder: (context) => CompanyDialog(model: model, slug: slug),
    );
  }
}

/// How long a company has not judged anything; it counts on with the round's
/// time, so it stands still with it.
class _LastActive extends WatchingWidget {
  const _LastActive({
    required this.model,
    required this.view,
    required this.since,
    required this.held,
  });

  /// The company's clock stands still.
  final bool held;

  final ConsoleModel model;
  final ConsoleView view;
  final Duration? since;

  static const _idleFrom = Duration(minutes: 3);

  @override
  Widget build(BuildContext context) {
    watch(model.feed.countdown);
    final since = this.since;
    if (since == null) return const Text(ConsoleTexts.noVerdictYet);
    final time = held
        ? since
        : model.feed.countdown.countedOn(since, view.game.round?.remaining);
    final shown = Text(ConsoleTexts.sinceVerdict(Counter.format(time)));
    final idle = view.game.state == GameState.round && time >= _idleFrom;
    return idle ? Highlight(label: ConsoleTexts.idle, child: shown) : shown;
  }
}

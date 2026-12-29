import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../directory/directory_page.dart';
import '../directory/directory_texts.dart';
import '../services.dart';
import '../theme/theme.dart';
import '../widgets/centered_page.dart';
import '../widgets/confirmation.dart';
import '../widgets/connection_lost.dart';
import '../widgets/copyable_area.dart';
import 'company_model.dart';
import 'company_texts.dart';
import 'desk/case_view.dart';
import 'desk/connection_view.dart';
import 'desk/desk_model.dart';
import 'desk/desk_texts.dart';
import 'desk/desk_window.dart';
import 'onboarding_step.dart';
import 'onboarding_texts.dart';
import 'xca_language.dart';

/// The pupils' view under `/`.
class CompanyPage extends WatchingWidget {
  const CompanyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final model = createOnce(
      CompanyModel.new,
      dispose: (model) => model.dispose(),
    );
    watch(model);
    final desk = createOnce(
      () => DeskModel(model),
      dispose: (desk) => desk.dispose(),
    );
    watch(desk);
    final xca = createOnce(
      XcaLanguageModel.new,
      dispose: (xca) => xca.dispose(),
    );
    final data = model.feed.data;
    final company = data?.company;
    final openCase = desk.openCase;

    // The desk starts at the top, so that nothing moves as cases come and go.
    if (company != null &&
        !model.welcome &&
        (company.desk != null || openCase != null)) {
      return CallbackShortcuts(
        // Around the whole page, so that Escape also works from the header.
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): desk.close,
        },
        child: TopAlignedPage(
          // Each view keeps its own scroll position.
          scrollKey: PageStorageKey(openCase?.id ?? 'desk'),
          header: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (model.feed.connectionLost) const ConnectionLost(),
              _Header(model: model, company: company),
              if (openCase != null &&
                  !desk.openCaseGone &&
                  desk.countdown(openCase.id) != null)
                CaseDeadline(desk: desk, item: openCase),
            ],
          ),
          overlay: _Notices(desk: desk),
          child: _Desk(model: model, desk: desk, company: company, xca: xca),
        ),
      );
    }
    return CenteredPage(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (model.feed.connectionLost) const ConnectionLost(),
          if (data == null)
            const AppWindow(
              title: 'TrustNet',
              child: Text(CompanyTexts.loading),
            )
          else if (company != null)
            if (model.welcome)
              _Founded(model: model, company: company)
            else
              _Game(
                model: model,
                company: company,
                options: data.options,
                xca: xca,
              )
          else
            _Joining(model: model, options: data.options),
        ],
      ),
    );
  }
}

/// What happens at the desk, said wherever the page is scrolled to.
class _Notices extends StatelessWidget {
  const _Notices({required this.desk});

  final DeskModel desk;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: [
      // Heard only: the cards show it. A node per case is announced once.
      for (final MapEntry(:key, :value) in desk.urgent.entries)
        Semantics(
          key: ValueKey(key),
          container: true,
          liveRegion: true,
          label: DeskTexts.lastMinuteOf(value),
          child: const SizedBox(height: 1),
        ),
      for (final (index, item) in desk.arrivals.indexed)
        Telex(key: ValueKey(index), switch (item) {
          DeskRequest() => DeskTexts.newRequest(item.subject),
          DeskComplaint() => DeskTexts.newComplaint(item.subject),
          DeskConnection() => DeskTexts.newConnection(item.subject),
        }),
    ],
  );
}

/// What stands below the header during a round: the desk or the case opened
/// from it.
class _Desk extends StatelessWidget {
  const _Desk({
    required this.model,
    required this.desk,
    required this.company,
    required this.xca,
  });

  final CompanyModel model;
  final DeskModel desk;
  final CompanyView company;
  final XcaLanguageModel xca;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      if (model.codeShown) ...[
        _JoinCode(company: company),
        _LeaveCompany(model: model),
      ],
      if (model.operationalNotice) _OperationalNotice(model: model),
      switch (desk.openCase) {
        DeskRequest(:final data) => CaseView(
          key: ValueKey(data.id),
          desk: desk,
          request: data,
          companyName: company.name,
          xca: xca,
        ),
        DeskComplaint(:final data) => ComplaintView(
          key: ValueKey(data.id),
          desk: desk,
          complaint: data,
          companyName: company.name,
          xca: xca,
        ),
        DeskConnection(:final data) => ConnectionView(
          key: ValueKey(data.id),
          desk: desk,
          connection: data,
        ),
        null => DeskWindow(desk: desk),
      },
    ],
  );
}

/// The screen of a company that has joined, following the game's state.
class _Game extends StatelessWidget {
  const _Game({
    required this.model,
    required this.company,
    required this.options,
    required this.xca,
  });

  final CompanyModel model;
  final CompanyView company;
  final JoinOptions options;
  final XcaLanguageModel xca;

  @override
  Widget build(BuildContext context) {
    final state = company.game.state;
    final completed = company.onboarding.state == OnboardingState.completed;
    final onboarding =
        !completed &&
        switch (state) {
          GameState.tutorial ||
          GameState.ready ||
          GameState.round ||
          GameState.settlement => true,
          GameState.lobby || GameState.ended => false,
        };
    final (title, text) = CompanyTexts.screen(
      state,
      paused: company.game.round?.paused ?? false,
    );
    final downloadXca =
        options.xcaAvailable &&
        (state == GameState.lobby || state == GameState.tutorial);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        _Header(model: model, company: company),
        if (model.codeShown) ...[
          _JoinCode(company: company),
          _LeaveCompany(model: model),
        ],
        if (model.operationalNotice) _OperationalNotice(model: model),
        if (onboarding)
          OnboardingStep(
            // What was entered belongs to this company.
            key: ValueKey(company.slug),
            model: model,
            company: company,
            xca: xca,
            children: [
              if (downloadXca) const Wrap(children: [_DownloadXca()]),
            ],
          )
        else
          AppWindow(
            title: title,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                if (company.game case GameStatus(
                  state: GameState.ready,
                  :final round?,
                ))
                  Heading(CompanyTexts.round(round.number, round.topic)),
                Text(text),
                if (downloadXca) const _DownloadXca(),
              ],
            ),
          ),
      ],
    );
  }
}

/// Said once after the onboarding, on every screen until it is read.
class _OperationalNotice extends StatefulWidget {
  const _OperationalNotice({required this.model});

  final CompanyModel model;

  @override
  State<_OperationalNotice> createState() => _OperationalNoticeState();
}

class _OperationalNoticeState extends State<_OperationalNotice> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (!widget.model.takeNoticeFocus()) return;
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
  Widget build(BuildContext context) => AppWindow(
    title: OnboardingTexts.title,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Semantics(
          container: true,
          liveRegion: true,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              Heading(OnboardingTexts.done),
              Text(OnboardingTexts.lesson),
            ],
          ),
        ),
        AppButton.secondary(
          label: OnboardingTexts.understood,
          focusNode: _focus,
          onPressed: widget.model.dismissNotice,
        ),
      ],
    ),
  );
}

/// The two ways into the game.
class _Joining extends WatchingWidget {
  const _Joining({required this.model, required this.options});

  final CompanyModel model;
  final JoinOptions options;

  @override
  Widget build(BuildContext context) {
    final name = createOnce(
      TextEditingController.new,
      dispose: (controller) => controller.dispose(),
    );
    final code = createOnce(
      TextEditingController.new,
      dispose: (controller) => controller.dispose(),
    );
    void found() => model.found(name.text);
    void join() => model.join(code.text);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const TitleLettering(),
        if (model.sessionLost)
          const InlineMessage.notice(CompanyTexts.sessionLost),
        AppWindow(
          title: CompanyTexts.foundTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              AppTextField(
                label: CompanyTexts.nameLabel,
                controller: name,
                autofocus: true,
                errorText: switch (model.foundFailure) {
                  final failure? => CompanyTexts.failure(failure),
                  null => null,
                },
                onSubmitted: (_) => found(),
              ),
              AppButton(
                label: CompanyTexts.foundButton,
                onPressed: model.busy ? null : found,
              ),
            ],
          ),
        ),
        AppWindow(
          title: CompanyTexts.joinTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              AppTextField(
                label: CompanyTexts.codeLabel,
                controller: code,
                data: true,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                errorText: switch (model.joinFailure) {
                  final failure? => CompanyTexts.failure(failure),
                  null => null,
                },
                onSubmitted: (_) => join(),
              ),
              AppButton.secondary(
                label: CompanyTexts.joinButton,
                onPressed: model.busy ? null : join,
              ),
            ],
          ),
        ),
        if (options.xcaAvailable) const Center(child: _DownloadXca()),
      ],
    );
  }
}

/// Shown once after founding.
class _Founded extends StatelessWidget {
  const _Founded({required this.model, required this.company});

  final CompanyModel model;
  final CompanyView company;

  @override
  Widget build(BuildContext context) => AppWindow(
    title: CompanyTexts.foundedTitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        CopyableArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(company.name, style: AppText.of(context).heading),
              Text(CompanyTexts.slug(company.slug)),
              Text(CompanyTexts.namespace(company.namespace)),
            ],
          ),
        ),
        _JoinCode(company: company),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            AppButton(
              label: CompanyTexts.proceed,
              autofocus: true,
              onPressed: model.dismissWelcome,
            ),
            if (model.feed.data!.options.xcaAvailable) const _DownloadXca(),
          ],
        ),
        _LeaveCompany(model: model),
      ],
    ),
  );
}

class _JoinCode extends StatelessWidget {
  const _JoinCode({required this.company});

  final CompanyView company;

  @override
  Widget build(BuildContext context) => PaperSheet(
    child: CopyableArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(CompanyTexts.joinCode),
          Text(company.joinCode, style: AppText.of(context).largeNumber),
          const Text(CompanyTexts.joinCodeHint),
        ],
      ),
    ),
  );
}

/// The way out for whoever is in the wrong company.
class _LeaveCompany extends StatelessWidget {
  const _LeaveCompany({required this.model});

  final CompanyModel model;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      AppButton.secondary(
        label: CompanyTexts.leave,
        onPressed: model.busy ? null : () => _ask(context),
      ),
      if (model.leaveFailure case final failure?)
        InlineMessage.error(CompanyTexts.failure(failure)),
    ],
  );

  Future<void> _ask(BuildContext context) async {
    final confirmed = await confirm(
      context,
      caption: CompanyTexts.leave,
      model: model,
      consequence: (model) => switch (model.feed.data?.company) {
        final company? => CompanyTexts.leaveConsequence(company),
        null => null,
      },
    );
    if (confirmed) await model.leave();
  }
}

/// Company name and, in a round, where the game stands.
class _Header extends WatchingWidget {
  const _Header({required this.model, required this.company});

  final CompanyModel model;
  final CompanyView company;

  @override
  Widget build(BuildContext context) {
    final remaining = watch(model.feed.countdown).value;
    final round = company.game.round;
    return Bevel(
      padding: const EdgeInsets.all(8),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Tooltip(
            message: CompanyTexts.showCode,
            child: AppButton.secondary(
              label: company.name,
              icon: model.codeShown ? Icons.expand_less : Icons.expand_more,
              onPressed: model.toggleCode,
            ),
          ),
          if (company.game.state != GameState.lobby)
            AppButton.secondary(
              label: DirectoryTexts.title,
              icon: Icons.menu_book,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => DirectoryPage(company: model),
                ),
              ),
            ),
          if (company.game.state == GameState.round && round != null) ...[
            Text(CompanyTexts.round(round.number, round.topic)),
            if (remaining != null) Counter(remaining),
            if (round.paused)
              CapsText(CompanyTexts.pause, style: AppText.of(context).button),
          ],
        ],
      ),
    );
  }
}

class _DownloadXca extends StatelessWidget {
  const _DownloadXca();

  @override
  Widget build(BuildContext context) => AppButton.secondary(
    label: CompanyTexts.downloadXca,
    icon: Icons.download,
    onPressed: di<BrowserActions>().downloadXca,
  );
}

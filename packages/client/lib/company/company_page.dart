import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../directory/directory_page.dart';
import '../directory/directory_texts.dart';
import '../services.dart';
import '../sidetask/side_task_model.dart';
import '../sidetask/side_task_texts.dart';
import '../sidetask/side_task_window.dart';
import '../theme/theme.dart';
import '../widgets/centered_page.dart';
import '../widgets/confirmation.dart';
import '../widgets/connection_lost.dart';
import '../widgets/copyable_area.dart';
import 'briefing_view.dart';
import 'company_model.dart';
import 'company_texts.dart';
import 'desk/briefing_case_view.dart';
import 'desk/case_view.dart';
import 'desk/connection_view.dart';
import 'desk/desk_model.dart';
import 'desk/desk_texts.dart';
import 'desk/desk_window.dart';
import 'desk/notice_view.dart';
import 'onboarding_step.dart';
import 'onboarding_texts.dart';
import 'revocation_model.dart';
import 'revocation_page.dart';
import 'settlement_view.dart';
import 'settlements_model.dart';
import 'tutorial/tutorial_list.dart';
import 'tutorial/tutorial_model.dart';
import 'tutorial/tutorial_page.dart';
import 'tutorial/tutorial_texts.dart';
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
    final sideTask = createOnce(
      () => SideTaskModel(desk),
      dispose: (sideTask) => sideTask.dispose(),
    );
    watch(sideTask);
    final xca = createOnce(
      XcaLanguageModel.new,
      dispose: (xca) => xca.dispose(),
    );
    final settlements = createOnce(
      () => SettlementsModel(model),
      dispose: (settlements) => settlements.dispose(),
    );
    watch(settlements);
    final publication = createOnce(
      () => RevocationModel(model),
      dispose: (publication) => publication.dispose(),
    );
    void publish() => openRevocationPage(context, publication, xca);
    final tutorial = createOnce(
      () => TutorialModel(model),
      dispose: (tutorial) => tutorial.dispose(),
    );
    void openTutorial() => openTutorialPage(context, tutorial, xca);
    final data = model.feed.data;
    final company = data?.company;
    final openCase = desk.openCase;

    // A round starts with its briefing; whoever can't take part yet sees the
    // onboarding instead.
    if (company != null &&
        !model.welcome &&
        !model.operationalNotice &&
        company.game.state == GameState.round &&
        company.onboarding.state == OnboardingState.completed &&
        company.unreadBriefings.isNotEmpty) {
      return _BriefingScreen(
        model: model,
        company: company,
        onPublish: publish,
        onTutorial: openTutorial,
      );
    }
    if (company != null &&
        !model.welcome &&
        company.game.state == GameState.tutorial) {
      if (company.tutorial case final view?) {
        return TopAlignedPage(
          header: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (model.feed.connectionLost) const ConnectionLost(),
              _Header(
                model: model,
                company: company,
                onPublish: publish,
                onTutorial: openTutorial,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              if (model.codeShown) ...[
                _JoinCode(company: company),
                _LeaveCompany(model: model),
              ],
              if (model.operationalNotice) _OperationalNotice(model: model),
              TutorialList(
                model: tutorial,
                company: company,
                tutorial: view,
                xca: xca,
                children: [
                  if (data!.options.xcaAvailable) const _DownloadXca(),
                ],
              ),
            ],
          ),
        );
      }
    }
    // The desk starts at the top, so that nothing moves as cases come and go.
    if (company != null &&
        !model.welcome &&
        (company.desk != null || openCase != null)) {
      return CallbackShortcuts(
        // Around the whole page, so that Escape also works from the header.
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () {
            sideTask.close();
            desk.close();
          },
        },
        child: TopAlignedPage(
          maxWidth: openCase == null && sideTask.opened && sideTask.sideBySide
              ? 960
              : pageWidth,
          // Each view keeps its own scroll position.
          scrollKey: PageStorageKey(switch (openCase) {
            // The resolution starts at its top, not where the case was left.
            DeskJudged(:final id) => 'judged $id',
            final open => open?.id ?? (sideTask.opened ? 'side task' : 'desk'),
          }),
          header: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (model.feed.connectionLost) const ConnectionLost(),
              _Header(
                model: model,
                company: company,
                onPublish: publish,
                onTutorial: openTutorial,
              ),
              if (desk.alert case final notice?)
                NoticeAlert(desk: desk, notice: notice),
              if (openCase != null &&
                  !desk.openCaseGone &&
                  desk.countdown(openCase.id) != null)
                CaseDeadline(desk: desk, item: openCase),
            ],
          ),
          overlay: _Notices(desk: desk, sideTask: sideTask),
          child: _Desk(
            model: model,
            desk: desk,
            sideTask: sideTask,
            company: company,
            xca: xca,
            onPublish: publish,
          ),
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
                desk: desk,
                sideTask: sideTask,
                settlements: settlements,
                onPublish: publish,
                tutorial: tutorial,
                onTutorial: openTutorial,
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
  const _Notices({required this.desk, required this.sideTask});

  final DeskModel desk;
  final SideTaskModel sideTask;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: [
      _HalftimeNotice(desk: desk),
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
          // Not announced here.
          DeskJudged() || DeskNotice() => item.subject,
        }),
      if (sideTask.task case final task? when sideTask.defenceUnseen)
        Telex(key: ValueKey(task.id), SideTaskTexts.defendNowNotice)
      else if (sideTask.task case final task? when sideTask.arrived)
        Telex(key: ValueKey(task.id), SideTaskTexts.newTask(task.title)),
    ],
  );
}

/// What stands below the header during a round: the desk or the case opened
/// from it.
class _Desk extends StatelessWidget {
  const _Desk({
    required this.model,
    required this.desk,
    required this.sideTask,
    required this.company,
    required this.xca,
    required this.onPublish,
  });

  final CompanyModel model;
  final DeskModel desk;
  final SideTaskModel sideTask;
  final CompanyView company;
  final XcaLanguageModel xca;
  final VoidCallback onPublish;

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
          onPublish: onPublish,
        ),
        DeskNotice(:final data) => NoticeView(
          key: ValueKey(data.id),
          desk: desk,
          notice: data,
          onPublish: onPublish,
        ),
        DeskConnection(:final data) => ConnectionView(
          key: ValueKey(data.id),
          desk: desk,
          connection: data,
        ),
        DeskJudged(:final data) => BriefingCaseView(
          key: ValueKey('judged ${data.id}'),
          desk: desk,
          judged: data,
        ),
        null when sideTask.opened => SideTaskWindow(model: sideTask),
        null => DeskWindow(desk: desk, sideTask: sideTask),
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
    required this.desk,
    required this.sideTask,
    required this.settlements,
    required this.onPublish,
    required this.tutorial,
    required this.onTutorial,
  });

  final DeskModel desk;
  final SideTaskModel sideTask;
  final VoidCallback onPublish;
  final TutorialModel tutorial;
  final VoidCallback onTutorial;

  final CompanyModel model;
  final CompanyView company;
  final JoinOptions options;
  final XcaLanguageModel xca;
  final SettlementsModel settlements;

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
    final standings = company.standings;
    // Whoever has no onboarding left may still read a round played before.
    final settlement =
        state == GameState.settlement &&
        (!onboarding || (settlements.rounds?.isNotEmpty ?? false));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        _Header(
          model: model,
          company: company,
          onPublish: onPublish,
          onTutorial: onTutorial,
        ),
        if (model.codeShown) ...[
          _JoinCode(company: company),
          _LeaveCompany(model: model),
        ],
        if (model.operationalNotice) _OperationalNotice(model: model),
        if (desk.roundClosedCase case final closed?)
          InlineMessage.notice(
            DeskTexts.roundClosedCase(
              complaint: closed.complaint,
              // Publishing between the rounds settles it.
              notice: closed.notice && desk.leftNotice != null,
              unsent: closed.unsent,
              gameOver: state == GameState.ended,
            ),
          ),
        if (sideTask.roundClosed)
          const InlineMessage.notice(SideTaskTexts.goneRoundOver),
        if (settlement)
          SettlementScreen(
            model: settlements,
            round: company.game.round,
            leftComplaints: desk.leftComplaints,
            leftNotice: desk.leftNotice,
          ),
        if (state == GameState.ended && standings != null)
          FinalScreen(
            model: settlements,
            standings: standings,
            company: company,
          ),
        if (onboarding)
          OnboardingStep(
            // What was entered belongs to this company.
            key: ValueKey(company.slug),
            model: model,
            company: company,
            xca: xca,
            onboarding: tutorial.onboarding,
            children: [
              if (downloadXca) const Wrap(children: [_DownloadXca()]),
            ],
          )
        else if (!settlement &&
            !(state == GameState.ended && standings != null))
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

/// The briefings not yet read, filling the screen; the round's time stays in
/// sight above them (Bildschirme.md §2.3).
class _BriefingScreen extends StatelessWidget {
  const _BriefingScreen({
    required this.model,
    required this.company,
    required this.onPublish,
    required this.onTutorial,
  });

  final CompanyModel model;
  final CompanyView company;
  final VoidCallback onPublish;
  final VoidCallback onTutorial;

  @override
  Widget build(BuildContext context) => TopAlignedPage(
    header: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (model.feed.connectionLost) const ConnectionLost(),
        _Header(
          model: model,
          company: company,
          onPublish: onPublish,
          onTutorial: onTutorial,
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (model.codeShown) ...[
          _JoinCode(company: company),
          _LeaveCompany(model: model),
        ],
        for (final briefing in company.briefings)
          if (company.unreadBriefings.contains(briefing.round))
            BriefingSheet(briefing),
        Wrap(
          children: [
            AppButton(
              label: CompanyTexts.understood,
              onPressed: model.busy
                  ? null
                  : () => model.confirmBriefings(
                      // The latest of the sheets above.
                      company.unreadBriefings.reduce(max),
                    ),
            ),
          ],
        ),
        if (model.confirmFailure case final failure?)
          InlineMessage.error(CompanyTexts.failure(failure)),
      ],
    ),
  );
}

/// Large, but in nobody's way. Its time runs only while the desk is in sight.
class _HalftimeNotice extends StatelessWidget {
  const _HalftimeNotice({required this.desk});

  final DeskModel desk;

  @override
  Widget build(BuildContext context) {
    // Not below another page or a dialog.
    final inSight = ModalRoute.isCurrentOf(context) ?? true;
    if (desk.halftimeDue && inSight) {
      WidgetsBinding.instance.addPostFrameCallback((_) => desk.showHalftime());
    }
    if (!desk.halftime) return const SizedBox.shrink();
    return _notice(context);
  }

  Widget _notice(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: Bevel(
      color: Palette.paper,
      padding: const EdgeInsets.all(16),
      child: Text(
        DeskTexts.halftime,
        textAlign: TextAlign.center,
        style: AppText.of(context).heading.copyWith(color: Palette.ink),
      ),
    ),
  );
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
  const _Header({
    required this.model,
    required this.company,
    required this.onPublish,
    required this.onTutorial,
  });

  final CompanyModel model;
  final CompanyView company;
  final VoidCallback onPublish;
  final VoidCallback onTutorial;

  @override
  Widget build(BuildContext context) {
    final remaining = watch(model.feed.countdown).value;
    final round = company.game.round;
    final bar = Bevel(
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
          if (company.briefings.isNotEmpty)
            AppButton.secondary(
              label: CompanyTexts.briefings,
              icon: Icons.description_outlined,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => BriefingsPage(company: model),
                ),
              ),
            ),
          if (company.tutorial != null &&
              company.game.state != GameState.tutorial)
            AppButton.secondary(
              label: TutorialTexts.open,
              icon: Icons.school,
              onPressed: onTutorial,
            ),
          if (company.canPublishRevocationList)
            AppButton.secondary(
              label: CompanyTexts.publishList,
              icon: Icons.upload_file,
              onPressed: onPublish,
            ),
          if (round != null)
            Text(CompanyTexts.score(company.points, company.trust)),
          if (company.game.state == GameState.round && round != null) ...[
            Text(CompanyTexts.round(round.number, round.topic)),
            if (remaining != null) Counter(remaining),
            if (round.paused)
              CapsText(CompanyTexts.pause, style: AppText.of(context).button),
          ],
        ],
      ),
    );
    if (!company.held || company.game.state != GameState.round) return bar;
    // Wherever the company is in the round.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        bar,
        InlineMessage.notice(
          DeskTexts.heldCompany(canPublish: company.canPublishRevocationList),
        ),
      ],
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

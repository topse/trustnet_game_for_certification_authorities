import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../services.dart';
import '../theme/theme.dart';
import '../widgets/centered_page.dart';
import '../widgets/connection_lost.dart';
import '../widgets/copyable_area.dart';
import 'company_model.dart';
import 'company_texts.dart';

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
    final data = model.feed.data;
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
          else if (data.company case final company?)
            if (model.welcome)
              _Founded(model: model, company: company)
            else
              _Game(model: model, company: company, options: data.options)
          else
            _Joining(model: model, options: data.options),
        ],
      ),
    );
  }
}

/// The screen of a company that has joined, following the game's state.
class _Game extends StatelessWidget {
  const _Game({
    required this.model,
    required this.company,
    required this.options,
  });

  final CompanyModel model;
  final CompanyView company;
  final JoinOptions options;

  @override
  Widget build(BuildContext context) {
    final (title, text) = CompanyTexts.screen(
      company.game.state,
      paused: company.game.round?.paused ?? false,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        _Header(model: model, company: company),
        if (model.codeShown) _JoinCode(company: company),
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
              if (options.xcaAvailable &&
                  (company.game.state == GameState.lobby ||
                      company.game.state == GameState.tutorial))
                const _DownloadXca(),
            ],
          ),
        ),
      ],
    );
  }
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

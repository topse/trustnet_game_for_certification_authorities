import 'package:material_ui/material_ui.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../server/api_client.dart';
import '../server/view_feed.dart';
import '../services.dart';
import '../settlement/ranking_table.dart';
import '../settlement/settlement_texts.dart';
import '../theme/theme.dart';
import '../widgets/company_status.dart';
import '../widgets/connection_lost.dart';
import '../widgets/copyable_area.dart';
import 'projected_settlement.dart';
import 'projection_texts.dart';

/// What the beamer shows under `/projektion`. Nothing to operate, and
/// everything fits without scrolling.
class ProjectionPage extends WatchingWidget {
  const ProjectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final feed = createOnce<ViewFeed<ProjectionView>>(
      () => newFeed(
        fetch: di<TrustNetApi>().projection,
        roundOf: (view) => view.game.round,
      )..start(),
      dispose: (feed) => feed.dispose(),
    );
    watch(feed);
    final view = feed.data;
    final arrival = createOnce(_Arrival.new, dispose: (_) {});
    final animate = arrival.follow(view);
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (feed.connectionLost) const ConnectionLost(),
            Expanded(
              child: view == null
                  ? const Center(
                      child: AppWindow(
                        title: ProjectionTexts.title,
                        child: Text(ProjectionTexts.loading),
                      ),
                    )
                  : _Screen(feed: feed, view: view, animate: animate),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tells a projection that was there when the round ended from one that comes
/// later: only the first shows the incidents happening.
class _Arrival {
  bool _sawRound = false;

  bool follow(ProjectionView? view) {
    if (view?.game.state == GameState.round) {
      _sawRound = true;
    } else if (view?.settlement?.step case final step?
        when step != SettlementStep.damage) {
      _sawRound = false;
    }
    return _sawRound;
  }
}

class _Screen extends StatelessWidget {
  const _Screen({
    required this.feed,
    required this.view,
    required this.animate,
  });

  final ViewFeed<ProjectionView> feed;
  final ProjectionView view;
  final bool animate;

  @override
  Widget build(BuildContext context) => switch (view.game.state) {
    GameState.lobby => _Lobby(view: view),
    GameState.ready => _Ready(view: view),
    GameState.round => _Round(feed: feed, view: view),
    GameState.tutorial => _Tutorial(view: view),
    GameState.settlement => switch (view.settlement) {
      final settlement? => ProjectedSettlementView(
        key: ValueKey(view.game.round?.number),
        settlement: settlement,
        animate: animate,
      ),
      null => const _Notice(
        title: ProjectionTexts.settlementTitle,
        text: ProjectionTexts.settlementText,
      ),
    },
    GameState.ended => switch (view.standings) {
      final standings? => _Final(standings),
      null => const _Notice(
        title: ProjectionTexts.endedTitle,
        text: ProjectionTexts.endedText,
      ),
    },
  };
}

class _Lobby extends StatelessWidget {
  const _Lobby({required this.view});

  final ProjectionView view;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      const TitleLettering(),
      // The address as text is the main way; the QR code helps cameras.
      CopyableArea(
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              view.gameAddress,
              style: AppText.of(context).largeNumber
                  .copyWith(color: Palette.edgeLight),
            ),
          ),
        ),
      ),
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: _QrCode(address: view.gameAddress),
            ),
            Expanded(
              child: _Companies(
                companies: view.companies,
                entry: (company) => _Line(company.name),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// How far each company has got: steps and stations passed, without times.
class _Tutorial extends StatelessWidget {
  const _Tutorial({required this.view});

  final ProjectionView view;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Companies(
        title: ProjectionTexts.tutorialTitle,
        companies: view.companies,
        entry: (company) => SegmentBar(
          label: company.name,
          value: company.tutorialPassed,
          max: tutorialLength,
          compact: true,
          progress: true,
        ),
      ),
    ],
  );
}

class _QrCode extends StatelessWidget {
  const _QrCode({required this.address});

  final String address;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    image: true,
    label: ProjectionTexts.qrCode(address),
    child: Bevel(
      color: Palette.paper,
      child: PrettyQrView.data(
        data: address,
        decoration: const PrettyQrDecoration(
          shape: PrettyQrSquaresSymbol(color: Palette.ink),
          quietZone: PrettyQrQuietZone.standard,
        ),
      ),
    ),
  );
}

/// Up to 16 companies, in two columns from the ninth on.
class _Companies extends StatelessWidget {
  const _Companies({
    required this.companies,
    required this.entry,
    this.title = ProjectionTexts.companies,
  });

  static const _perColumn = 8;

  final List<CompanySummary> companies;
  final Widget Function(CompanySummary company) entry;
  final String title;

  @override
  Widget build(BuildContext context) => AppWindow(
    title: title,
    child: companies.isEmpty
        ? const Text(ProjectionTexts.noCompanies)
        : CopyableArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                _Column(companies.take(_perColumn).map(entry)),
                if (companies.length > _perColumn)
                  _Column(companies.skip(_perColumn).map(entry)),
              ],
            ),
          ),
  );
}

class _Column extends StatelessWidget {
  const _Column(this.entries);

  final Iterable<Widget> entries;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [...entries],
    ),
  );
}

/// One line of the list; only an unusually wide one is made smaller.
class _Line extends StatelessWidget {
  const _Line(this.text, {this.bold = false});

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      style: TextStyle(height: 1.1, fontWeight: bold ? FontWeight.w700 : null),
    ),
  );
}

class _Ready extends StatelessWidget {
  const _Ready({required this.view});

  final ProjectionView view;

  @override
  Widget build(BuildContext context) {
    final round = view.game.round!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CapsText(
          ProjectionTexts.nextRound(round.number, round.topic),
          textAlign: TextAlign.center,
          style: AppText.of(context).heading.copyWith(color: Palette.edgeLight),
        ),
        _Companies(
          companies: view.companies,
          entry: (company) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Line(company.name, bold: true),
              _Line(operationalStatus(company.operational)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Round extends WatchingWidget {
  const _Round({required this.feed, required this.view});

  final ViewFeed<ProjectionView> feed;
  final ProjectionView view;

  @override
  Widget build(BuildContext context) {
    final round = view.game.round!;
    final remaining = watch(feed.countdown).value;
    final text = AppText.of(context);
    return ScreenField(
      child: Column(
        children: [
          CapsText(
            ProjectionTexts.round(round.number),
            style: text.largeNumber,
          ),
          Text(round.topic, textAlign: TextAlign.center, style: text.heading),
          Expanded(
            child: SizedBox.expand(
              child: FittedBox(
                child: Counter(remaining ?? Duration.zero, large: true),
              ),
            ),
          ),
          // Keeps its room, so that the time doesn't jump.
          CapsText(
            round.paused ? ProjectionTexts.pause : '',
            style: text.largeNumber,
          ),
          SegmentBar(
            label: SettlementTexts.trust,
            value: view.trust,
            large: true,
          ),
          Text(ProjectionTexts.handled(view.handledCases)),
          if (view.sideTask case final task?)
            Text(ProjectionTexts.sideTask(task), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// What has become of the network, and who did how well.
class _Final extends StatelessWidget {
  const _Final(this.standings);

  final FinalStandings standings;

  @override
  Widget build(BuildContext context) => FitScreen(
    title: ProjectionTexts.endedTitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Heading(SettlementTexts.classResult(standings.result)),
        SegmentBar(
          label: SettlementTexts.trust,
          value: standings.trust,
          large: true,
        ),
        RankingTable(ranking: standings.ranking, perColumn: 8),
      ],
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: AppWindow(title: title, child: Text(text)),
  );
}

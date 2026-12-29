import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../certificate/certificate_names.dart';
import '../certificate/certificate_view.dart';
import '../certificate/csr_view.dart';
import '../revocation/revocation_list_view.dart';
import '../settlement/case_resolution_view.dart';
import '../settlement/chain_picture_view.dart';
import '../settlement/ranking_table.dart';
import '../settlement/settlement_texts.dart';
import '../theme/theme.dart';
import '../widgets/with_room_for.dart';
import 'projection_texts.dart';

/// The step of the settlement the facilitator has switched to
/// (Bildschirme.md §3).
class ProjectedSettlementView extends StatelessWidget {
  const ProjectedSettlementView({
    super.key,
    required this.settlement,
    required this.animate,
  });

  final ProjectedSettlement settlement;

  /// Whether the incidents happen before the eyes; otherwise their end is shown.
  final bool animate;

  /// Closer lines than on a desk: height is what the projection lacks.
  static const _lineHeight = 1.1;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    style: const TextStyle(height: _lineHeight),
    child: _step(context),
  );

  Widget _step(BuildContext context) => switch (settlement.step) {
    SettlementStep.damage => FitScreen(
      title: ProjectionTexts.damage,
      child: _Damage(settlement: settlement, animate: animate),
    ),
    SettlementStep.outage => const AlarmScreen(
      word: ProjectionTexts.outage,
      text: ProjectionTexts.outageText,
    ),
    SettlementStep.attackOfRound => switch (settlement.attackOfRound) {
      final attack? => _Attack(attack),
      null => const FitScreen(
        title: ProjectionTexts.attackOfRound,
        child: Text(ProjectionTexts.noAttack),
      ),
    },
    SettlementStep.ranking => FitScreen(
      title: ProjectionTexts.ranking,
      child: RankingTable(
        ranking: settlement.ranking ?? const [],
        perColumn: 8,
      ),
    ),
    SettlementStep.outlook => FitScreen(
      title: ProjectionTexts.outlook,
      child: switch (settlement.outlook) {
        final briefing? => _Outlook(briefing),
        null => const SizedBox.shrink(),
      },
    ),
  };
}

/// A window over the whole screen; content too tall for it is made smaller, as
/// nobody can scroll.
class FitScreen extends StatelessWidget {
  const FitScreen({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: constraints.maxWidth,
        child: AppWindow(title: title, child: child),
      ),
    ),
  );
}

/// The network's trust and the incidents that take it down one after another.
class _Damage extends StatefulWidget {
  const _Damage({required this.settlement, required this.animate});

  final ProjectedSettlement settlement;
  final bool animate;

  @override
  State<_Damage> createState() => _DamageState();
}

class _DamageState extends State<_Damage> {
  /// Between two boxes of the bar, and before the next incident.
  static const _boxTime = Duration(milliseconds: 300);
  static const _incidentTime = Duration(milliseconds: 1500);
  static const _perBox = 100 ~/ SegmentBar.boxes;
  static const _perColumn = 8;

  late int _trust = widget.settlement.trustBefore;
  int _shown = 0;
  Timer? _next;
  bool _started = false;
  bool _done = false;

  List<Incident> get _incidents => widget.settlement.incidents;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = !widget.animate || MediaQuery.disableAnimationsOf(context);
    if (still) {
      _next?.cancel();
      _done = true;
    } else if (!_started) {
      _next = Timer(_incidentTime, _step);
    }
    _started = true;
  }

  void _step() {
    final target = _shown == 0 ? _trust : _incidents[_shown - 1].trustAfter;
    setState(() {
      if (_trust > target) {
        _trust = max(target, ((_trust - 1) ~/ _perBox) * _perBox);
      } else if (_shown < _incidents.length) {
        _shown++;
      } else {
        _done = true;
      }
    });
    if (_done) return;
    final falling = _shown > 0 && _trust > _incidents[_shown - 1].trustAfter;
    _next = Timer(falling ? _boxTime : _incidentTime, _step);
  }

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _done ? _incidents : _incidents.take(_shown).toList();
    Widget column(Iterable<Incident> incidents) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final incident in incidents)
          Semantics(
            container: true,
            liveRegion: true,
            child: Text(ProjectionTexts.incident(incident)),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        SegmentBar(
          label: SettlementTexts.trust,
          value: _done ? widget.settlement.trustAfter : _trust,
          large: true,
        ),
        if (_incidents.isEmpty)
          const Text(ProjectionTexts.noIncidents)
        else if (_incidents.length <= _perColumn)
          column(shown)
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 32,
            children: [
              Expanded(child: column(shown.take(_perColumn))),
              Expanded(child: column(shown.skip(_perColumn))),
            ],
          ),
      ],
    );
  }
}

/// The attack of the round with one example: the chain and the explanation,
/// and below them the deciding fields of the certificate where there is room
/// for them in full size; the chain shows the decisive spot without them. At
/// the counter there is no chain, so the fields of the CSR are always shown.
class _Attack extends StatelessWidget {
  const _Attack(this.attack);

  final AttackOfRound attack;

  @override
  Widget build(BuildContext context) {
    final resolution = attack.resolution;
    return AppWindow(
      title: ProjectionTexts.attack(attack.name),
      fill: true,
      child: LayoutBuilder(
        builder: (context, constraints) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: constraints.maxWidth,
            child: WithRoomFor(
              height: constraints.maxHeight,
              optional: switch (resolution.certificate) {
                final certificate? => CertificateView(
                  certificate: certificate,
                  highlighted: resolution.highlighted,
                  excerpt: true,
                ),
                null => const SizedBox.shrink(),
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (resolution.chain case final chain?)
                    // Signs as large as the text next to them.
                    IconTheme.merge(
                      data: const IconThemeData(size: 36),
                      child: ChainPictureView(picture: chain, large: true),
                    ),
                  ResolutionText(resolution: resolution),
                  if (resolution.revocationList case final list?)
                    // Heading and number side by side: height is scarce.
                    Wrap(
                      spacing: 24,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          ProjectionTexts.revocationList(
                            switch (resolution.certificate) {
                              final certificate? => commonName(
                                certificate.issuer,
                              ),
                              null => null,
                            },
                          ),
                          style: AppText.of(context).number,
                        ),
                        RevocationListView(
                          list: list,
                          highlighted: resolution.certificate?.serialNumber,
                          excerpt: true,
                        ),
                      ],
                    ),
                  if (resolution.csr case final csr?)
                    CsrView(
                      csr: csr,
                      highlighted: resolution.highlighted,
                      excerpt: true,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The next round's order, compact: its sections side by side.
class _Outlook extends StatelessWidget {
  const _Outlook(this.briefing);

  final Briefing briefing;

  static int _length(Iterable<BriefingSection> sections) => sections.fold(
    0,
    (sum, section) => sum + section.heading.length + section.text.length,
  );

  /// How many sections go into the first column, so that both are about as
  /// long.
  int get _split {
    final sections = briefing.sections;
    int uneven(int split) =>
        (_length(sections.take(split)) - _length(sections.skip(split))).abs();
    var best = 1;
    for (var split = 2; split < sections.length; split++) {
      if (uneven(split) < uneven(best)) best = split;
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final sections = briefing.sections;
    Widget column(Iterable<BriefingSection> part) => Expanded(
      // Wider for the longer one, so that both end at about the same height.
      flex: max(1, _length(part)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          for (final section in part) ...[
            Semantics(
              header: true,
              child: Text(section.heading, style: text.data),
            ),
            Text(section.text),
          ],
        ],
      ),
    );
    return PaperSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            ProjectionTexts.briefing(briefing.round, briefing.topic),
            style: text.number,
          ),
          Text(briefing.principle),
          const Divider(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 24,
            children: sections.length < 2
                ? [column(sections)]
                : [
                    column(sections.take(_split)),
                    column(sections.skip(_split)),
                  ],
          ),
        ],
      ),
    );
  }
}

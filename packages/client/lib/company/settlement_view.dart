import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../settlement/case_resolution_view.dart';
import '../settlement/ranking_table.dart';
import '../settlement/settlement_texts.dart';
import '../sidetask/duel_view.dart';
import '../sidetask/side_task_board_view.dart';
import '../sidetask/side_task_resolution_view.dart';
import '../sidetask/side_task_texts.dart';
import '../theme/theme.dart';
import '../widgets/copyable_area.dart';
import 'company_texts.dart';
import 'desk/desk_texts.dart';
import 'settlements_model.dart';

/// The round just played with all its verdicts (Bildschirme.md §2.14).
class SettlementScreen extends StatelessWidget {
  const SettlementScreen({
    super.key,
    required this.model,
    required this.round,
    required this.leftComplaints,
    this.leftNotice,
  });

  final List<ComplaintCase> leftComplaints;
  final UrgentNotice? leftNotice;

  final SettlementsModel model;

  /// The round last played.
  final RoundStatus? round;

  @override
  Widget build(BuildContext context) {
    final rounds = model.rounds;
    final settled = rounds?.lastOrNull;
    final last = round?.last ?? false;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (rounds == null)
          _Waiting(model)
        else if (settled == null || settled.round != round?.number)
          const AppWindow(
            title: CompanyTexts.settlement,
            child: Text(CompanyTexts.noSettlement),
          )
        else
          RoundSettlementView(
            model: model,
            settlement: settled,
            id: '${rounds.length - 1}',
          ),
        if (leftNotice case final notice?)
          PaperSheet(
            child: CopyableArea(
              child: Text(
                CompanyTexts.leftNotice(
                  notice.hostName,
                  notice.certificate.serialNumber,
                ),
              ),
            ),
          ),
        if (leftComplaints.isNotEmpty)
          PaperSheet(
            child: Text(
              CompanyTexts.leftComplaints([
                for (final complaint in leftComplaints)
                  complaint.request.customer.name,
              ], last: last),
            ),
          ),
        PaperSheet(child: Text(CompanyTexts.whatNext(last: last))),
      ],
    );
  }
}

/// Said while there is nothing to show yet, or when it can't be fetched.
class _Waiting extends StatelessWidget {
  const _Waiting(this.model);

  final SettlementsModel model;

  @override
  Widget build(BuildContext context) => AppWindow(
    title: CompanyTexts.settlement,
    child: switch (model.failure) {
      final failure? => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          InlineMessage.error(CompanyTexts.failure(failure)),
          AppButton.secondary(label: DeskTexts.retry, onPressed: model.load),
        ],
      ),
      null => const Text(CompanyTexts.loading),
    },
  );
}

/// The figures of one round and every verdict given in it.
class RoundSettlementView extends StatelessWidget {
  const RoundSettlementView({
    super.key,
    required this.model,
    required this.settlement,
    required this.id,
  });

  final SettlementsModel model;
  final RoundSettlement settlement;

  /// Tells the rounds apart, as a repeated one has the same number.
  final String id;

  @override
  Widget build(BuildContext context) {
    final own = settlement.ownCertificates;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        AppWindow(
          title: CompanyTexts.round(settlement.round, settlement.topic),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(CompanyTexts.roundPoints(settlement.points)),
              Text(CompanyTexts.total(settlement.total)),
              Text(CompanyTexts.rank(settlement.rank, settlement.companyCount)),
              Text(CompanyTexts.trustBefore(settlement.trustBefore)),
              SegmentBar(
                label: CompanyTexts.trustNow,
                value: settlement.trustAfter,
              ),
            ],
          ),
        ),
        if (settlement.hints != null || settlement.sideTask != null)
          AppWindow(
            title: CompanyTexts.hintsAndSideTask,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                if (settlement.hints case final hints?)
                  Text(CompanyTexts.boughtHints(hints.count, hints.points)),
                if (settlement.sideTask case final task?)
                  _SideTask(model: model, task: task, toggle: '$id/sidetask'),
              ],
            ),
          ),
        AppWindow(
          title: CompanyTexts.verdicts,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (settlement.cases.isEmpty)
                const Text(CompanyTexts.noOwnVerdicts),
              for (final (index, item) in settlement.cases.indexed)
                _Case(
                  key: ValueKey('$id/$index/${item.id}'),
                  model: model,
                  item: item,
                  toggle: '$id/$index',
                ),
            ],
          ),
        ),
        PaperSheet(
          child: Text(CompanyTexts.ownCertificates(own.trusted, own.rejected)),
        ),
      ],
    );
  }
}

/// The side task of the round, to be opened with its solution.
class _SideTask extends StatelessWidget {
  const _SideTask({
    required this.model,
    required this.task,
    required this.toggle,
  });

  final SettlementsModel model;
  final SideTaskView task;
  final String toggle;

  @override
  Widget build(BuildContext context) {
    final open = model.toggled(toggle);
    final resolution = task.resolution;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          SideTaskTexts.settlementLine(
            task.title,
            task.state,
            task.state == SideTaskState.solved ? task.reward : 0,
          ),
        ),
        if (task.duelResult case final result?) Text(result),
        Wrap(
          children: [
            AppButton.secondary(
              label: open
                  ? CompanyTexts.hideResolution
                  : CompanyTexts.showResolution,
              semanticLabel:
                  '${open ? CompanyTexts.hideResolution : CompanyTexts.showResolution}: '
                  '${SideTaskTexts.heading(task.title)}',
              icon: open ? Icons.expand_less : Icons.expand_more,
              onPressed: () => model.toggle(toggle),
            ),
          ],
        ),
        if (open) ...[
          CopyableArea(child: Text(task.task)),
          if (task.duel case final duel?)
            Text(SideTaskTexts.duelAgainst(duel.opponentNames)),
          SideTaskBoardView(task: task, company: model.company),
          if (resolution != null)
            SideTaskExplanation(
              resolution: resolution,
              company: model.company,
              roundOver: true,
            ),
        ],
      ],
    );
  }
}

/// One verdict; a wrong one stands open and is marked.
class _Case extends StatelessWidget {
  const _Case({
    super.key,
    required this.model,
    required this.item,
    required this.toggle,
  });

  final SettlementsModel model;
  final SettledCase item;
  final String toggle;

  @override
  Widget build(BuildContext context) {
    final open = model.toggled(toggle) != !item.right;
    final stamp = switch (item.verdict) {
      Verdict.issued => DeskTexts.issuedStamp,
      Verdict.trusted => DeskTexts.trustedStamp,
      Verdict.refused => DeskTexts.refusedStamp,
      Verdict.rejected => DeskTexts.rejectedStamp,
      Verdict.revoked => DeskTexts.revokedStamp,
      // A notice has no deadline that could run out.
      Verdict.expired when item.notice => CompanyTexts.stillOpenStamp,
      Verdict.expired => CompanyTexts.expiredStamp,
    };
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: WrongFrame(
        wrong: !item.right,
        child: PaperSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(CompanyTexts.caseKind(item)),
              Text(
                item.subject.replaceAll('.', '.\u200B'),
                semanticsLabel: item.subject,
                style: AppText.of(context).data,
              ),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Stamp(stamp),
                  if (item.right)
                    const Stamp.right(SettlementTexts.right)
                  else
                    const Stamp.wrong(SettlementTexts.wrong),
                ],
              ),
              if (item.reason case final reason?)
                Text(CompanyTexts.ownReason(DeskTexts.reason(reason))),
              if (item.refusalReason case final reason?)
                Text(CompanyTexts.ownReason(DeskTexts.refusalReason(reason))),
              if (!open)
                Text(
                  SettlementTexts.rightVerdict(item.resolution.rightVerdict),
                ),
              Text(CompanyTexts.casePoints(item)),
              Wrap(
                children: [
                  AppButton.secondary(
                    label: open
                        ? CompanyTexts.hideResolution
                        : CompanyTexts.showResolution,
                    icon: open ? Icons.expand_less : Icons.expand_more,
                    onPressed: () => model.toggle(toggle),
                  ),
                ],
              ),
              if (open)
                CaseResolutionView(
                  resolution: item.resolution,
                  company: model.company,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How the game has ended, with every round to read again
/// (Bildschirme.md §2.15).
class FinalScreen extends StatelessWidget {
  const FinalScreen({
    super.key,
    required this.model,
    required this.standings,
    required this.company,
  });

  final SettlementsModel model;
  final FinalStandings standings;
  final CompanyView company;

  @override
  Widget build(BuildContext context) {
    final own = standings.ranking
        .where((entry) => entry.name == company.name)
        .firstOrNull;
    final rounds = model.rounds;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        AppWindow(
          title: CompanyTexts.standings,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Heading(SettlementTexts.classResult(standings.result)),
              SegmentBar(label: SettlementTexts.trust, value: standings.trust),
              if (own != null)
                Text(
                  CompanyTexts.ownPlace(
                    own.rank,
                    standings.ranking.length,
                    own.points,
                  ),
                ),
              RankingTable(ranking: standings.ranking, own: company.name),
            ],
          ),
        ),
        if (rounds == null)
          _Waiting(model)
        else if (rounds.isNotEmpty)
          AppWindow(
            title: CompanyTexts.allSettlements,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                for (final (index, round) in rounds.indexed) ...[
                  AppButton.secondary(
                    label: CompanyTexts.roundToRead(
                      round.round,
                      // Which time this number was played.
                      rounds
                          .take(index + 1)
                          .where((r) => r.round == round.round)
                          .length,
                    ),
                    icon: model.toggled('round $index')
                        ? Icons.expand_less
                        : Icons.expand_more,
                    onPressed: () => model.toggle('round $index'),
                  ),
                  if (model.toggled('round $index'))
                    RoundSettlementView(
                      model: model,
                      settlement: round,
                      id: '$index',
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

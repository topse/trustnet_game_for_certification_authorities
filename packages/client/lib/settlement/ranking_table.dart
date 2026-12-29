import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'settlement_texts.dart';

/// The companies in the order of their ranks, each with its change of rank in
/// sign and number (Bildschirme.md §5.5).
class RankingTable extends StatelessWidget {
  const RankingTable({
    super.key,
    required this.ranking,
    this.own,
    this.perColumn,
  });

  final List<RankedCompany> ranking;

  /// The name of the company that looks.
  final String? own;

  /// Companies per column, for a second one beside the first; one column
  /// without it. It also makes the lines compact, as at the projection.
  final int? perColumn;

  @override
  Widget build(BuildContext context) {
    if (ranking.isEmpty) return const Text(SettlementTexts.noRanking);
    Widget column(Iterable<RankedCompany> companies) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        for (final company in companies)
          _Line(
            company: company,
            own: company.name == own,
            compact: perColumn != null,
          ),
      ],
    );
    final size = perColumn;
    if (size == null || ranking.length <= size) return column(ranking);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 32,
      children: [
        Expanded(child: column(ranking.take(size))),
        Expanded(child: column(ranking.skip(size))),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.company,
    required this.own,
    required this.compact,
  });

  final RankedCompany company;
  final bool own;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final previous = company.previousRank;
    final change = previous == null ? null : previous - company.rank;
    final name = own
        ? '${company.name} (${SettlementTexts.own})'
        : company.name;
    final style = own ? const TextStyle(fontWeight: FontWeight.w700) : null;
    final rankAndName = Text(
      '${SettlementTexts.place(company.rank)} $name',
      style: style,
    );
    final figures = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text(
          compact
              ? SettlementTexts.shortPoints(company.points)
              : SettlementTexts.points(company.points),
          style: style,
        ),
        Semantics(
          label: SettlementTexts.change(change),
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (change != null && change != 0)
                Icon(
                  change > 0 ? Icons.arrow_upward : Icons.arrow_downward,
                  size: DefaultTextStyle.of(context).style.fontSize,
                ),
              Text(switch (change) {
                null => SettlementTexts.newcomer,
                0 => SettlementTexts.same,
                _ => '${change.abs()}',
              }),
            ],
          ),
        ),
      ],
    );
    return MergeSemantics(
      child: compact
          // One line each, so that all of them fit.
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(child: rankAndName),
                figures,
              ],
            )
          : Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [rankAndName, figures],
            ),
    );
  }
}

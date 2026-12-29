import '../game/company.dart';
import 'network_trust.dart';

/// Where a company stands.
class Standing {
  const Standing({
    required this.company,
    required this.rank,
    required this.points,
    required this.damage,
  });

  final Company company;

  /// Companies with the same points and damage share it.
  final int rank;
  final int points;
  final Tenths damage;
}

/// By points, then by the least damage caused (Spielregeln §11).
List<Standing> rank(
  Iterable<({Company company, int points, Tenths damage})> scores,
) {
  final sorted = scores.toList()
    ..sort((a, b) {
      final byPoints = b.points.compareTo(a.points);
      if (byPoints != 0) return byPoints;
      final byDamage = a.damage.compareTo(b.damage);
      return byDamage != 0
          ? byDamage
          : a.company.slug.compareTo(b.company.slug);
    });
  final ranking = <Standing>[];
  for (final (index, (:company, :points, :damage)) in sorted.indexed) {
    final before = ranking.lastOrNull;
    final shared =
        before != null && before.points == points && before.damage == damage;
    ranking.add(
      Standing(
        company: company,
        rank: shared ? before.rank : index + 1,
        points: points,
        damage: damage,
      ),
    );
  }
  return ranking;
}

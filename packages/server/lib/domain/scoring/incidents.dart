import '../catalog/attacks.dart';
import '../game/company.dart';
import 'network_trust.dart';
import 'played_round.dart';
import 'scoring_event.dart';

/// All verdicts of a round on one attack, or on the faulty certificates of
/// pupils' companies if [attack] is null. [consequences] are the damages other
/// companies answer for.
class IncidentGroup {
  IncidentGroup(this.attack, this.verdicts, {this.consequences = const []});

  final Attack? attack;
  final List<ScoringEvent> verdicts;
  final List<ScoringEvent> consequences;

  /// How many of the [verdicts] were wrong.
  int get wrong => verdicts.where((v) => !v.right).length;

  /// How many companies fell for it at least once.
  int get deceived => _companies(verdicts.where((v) => v.deceived));

  int get companyCount => _companies(verdicts);

  late final Tenths damage = verdicts
      .followedBy(consequences)
      .fold(0, (sum, event) => sum + event.damage);

  static int _companies(Iterable<ScoringEvent> verdicts) =>
      {for (final Company company in verdicts.map((v) => v.company)) company}
          .length;
}

/// The attacks the companies met in the [round] and the faulty certificates at
/// their gates: the harmless ones first, then with growing damage.
List<IncidentGroup> incidentsOf(PlayedRound round) {
  final byAttack = <Attack?, List<ScoringEvent>>{};
  for (final event in round.events) {
    if (event.briefing || !event.judged) continue;
    final faulty =
        event is ConnectionJudged && event.verdict.effectiveDefects.isNotEmpty;
    if (event.attack == null && !faulty) continue;
    byAttack.putIfAbsent(event.attack, () => []).add(event);
  }
  return [
    for (final attack in [...attackCatalog, null])
      if (byAttack[attack] case final verdicts?)
        IncidentGroup(
          attack,
          verdicts,
          consequences: [
            if (attack == TheftAttack.stolenCertificate)
              ...round.events.whereType<StolenCertificateUsed>(),
          ],
        ),
  ]..sort((a, b) => a.damage.compareTo(b.damage));
}

/// With fewer verdicts an attack is proposed only if no other has as many.
const _verdictsForProposal = 3;

/// The attacks among the [incidents], the one most worth explaining first
/// (Spielregeln §11).
List<IncidentGroup> featurable(List<IncidentGroup> incidents) =>
    [
      for (final incident in incidents)
        if (incident.attack != null) incident,
    ]..sort((a, b) {
      final enoughA = a.verdicts.length >= _verdictsForProposal;
      final enoughB = b.verdicts.length >= _verdictsForProposal;
      if (enoughA != enoughB) return enoughA ? -1 : 1;
      // The shares of wrong verdicts, compared without dividing.
      final byShare = (b.wrong * a.verdicts.length).compareTo(
        a.wrong * b.verdicts.length,
      );
      if (byShare != 0) return byShare;
      final byRound = b.attack!.round.compareTo(a.attack!.round);
      return byRound != 0
          ? byRound
          : attackCatalog
                .indexOf(a.attack!)
                .compareTo(attackCatalog.indexOf(b.attack!));
    });

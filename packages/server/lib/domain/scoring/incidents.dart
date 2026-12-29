import '../catalog/gate_entries.dart';
import '../game/company.dart';
import '../game/gate.dart';
import 'network_trust.dart';
import 'played_round.dart';
import 'scoring_event.dart';

/// All verdicts of a round on one attack, or on the faulty certificates of
/// pupils' companies if [attack] is null.
class IncidentGroup {
  IncidentGroup(this.attack, this.verdicts);

  final GateAttack? attack;
  final List<ConnectionJudged> verdicts;

  Iterable<ConnectionJudged> get _trusted => verdicts.where((v) => v.trusted);

  /// How many of the [verdicts] were wrong.
  int get wrong => _trusted.length;

  /// How many companies fell for it at least once.
  int get deceived => _companies(_trusted);

  int get companyCount => _companies(verdicts);

  late final Tenths damage = verdicts.fold(0, (sum, v) => sum + v.damage);

  static int _companies(Iterable<ConnectionJudged> verdicts) =>
      {for (final Company company in verdicts.map((v) => v.company)) company}
          .length;
}

/// What the companies met at their gates in the [round]: the harmless ones
/// first, then with growing damage.
List<IncidentGroup> incidentsOf(PlayedRound round) {
  final byAttack = <GateAttack?, List<ConnectionJudged>>{};
  for (final event in round.events.whereType<ConnectionJudged>()) {
    if (event.briefing || event.verdict.effectiveDefects.isEmpty) continue;
    final source = event.verdict.connection.source;
    byAttack
        .putIfAbsent(source is AttackSource ? source.attack : null, () => [])
        .add(event);
  }
  return [
    for (final attack in [...GateAttack.values, null])
      if (byAttack[attack] case final verdicts?)
        IncidentGroup(attack, verdicts),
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
          : a.attack!.index.compareTo(b.attack!.index);
    });

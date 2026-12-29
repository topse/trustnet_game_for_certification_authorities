import 'package:trustnet_shared/trustnet_shared.dart' show SettlementStep;

import '../catalog/gate_entries.dart';
import 'incidents.dart';
import 'network_trust.dart';
import 'played_round.dart';

/// The settlement the facilitator leads the class through on the projection
/// (Bildschirme §3).
class Settlement {
  Settlement(this.round, {required bool isLastRound})
    : incidents = incidentsOf(round) {
    attacks = featurable(incidents);
    featuredAttack = attacks.firstOrNull?.attack;
    // What the projection shows as 0 is an outage (Spielregeln §9).
    undecidedOutage = rounded(round.trustAfter) == 0;
    _steps = [
      SettlementStep.damage,
      if (undecidedOutage) SettlementStep.outage,
      if (attacks.isNotEmpty) SettlementStep.attackOfRound,
      SettlementStep.ranking,
      if (!isLastRound) SettlementStep.outlook,
    ];
  }

  final PlayedRound round;
  final List<IncidentGroup> incidents;

  /// What can be shown as the attack of the round, the proposal first.
  late final List<IncidentGroup> attacks;

  /// The chosen one of the [attacks].
  late GateAttack? featuredAttack;

  /// Whether the network is down and the facilitator has yet to decide how to
  /// go on.
  late bool undecidedOutage;

  late final List<SettlementStep> _steps;
  int _shown = 0;

  SettlementStep get step => _steps[_shown];

  bool get hasNextStep => _shown < _steps.length - 1;

  void showNextStep() => _shown++;

  /// Whether the class has seen the outage that is still undecided.
  bool get outageShown =>
      undecidedOutage && _shown >= _steps.indexOf(SettlementStep.outage);
}

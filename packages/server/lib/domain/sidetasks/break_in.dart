import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart' show SideTaskKind;

import '../catalog/attacks.dart';
import '../catalog/break_in_texts.dart';
import '../catalog/explanations.dart';
import '../catalog/rejection_reasons.dart';
import '../catalog/verdict_texts.dart';
import '../game/break_in_connections.dart';
import '../game/company.dart';
import 'side_task_type.dart';

/// An attack and the place it hides in, from 0.
typedef ChosenAttack = ({GateAttack attack, int position});

/// Katalog §8, SA9: the companies of a duel attack each other. It is only drawn
/// for duels.
class BreakIn implements SideTaskType {
  const BreakIn();

  @override
  SideTaskKind get kind => SideTaskKind.breakIn;

  @override
  int get minRound => 1;

  @override
  String get title => 'Einbruchsversuch';

  /// The defence against the coordinator.
  @override
  SideTaskInstance build(SideTaskContext context) => defence(
    context,
    attacker: null,
    against: drawAttack(_attacksOf(context.round), context.random),
  );

  static List<GateAttack> _attacksOf(int round) => [
    for (final attack in GateAttack.values)
      if (attack.round <= round) attack,
  ];

  ChosenAttack drawAttack(List<GateAttack> attacks, Random random) => (
    attack: attacks[random.nextInt(attacks.length)],
    position: random.nextInt(BreakInConnections.count),
  );

  /// The first part: any choice is right.
  SideTaskInstance choice(SideTaskContext context, {required Company target}) {
    final attacks = _attacksOf(context.round);
    return SideTaskInstance(
      task: attackTask(target.name),
      board: AttackChoices(
        target: target,
        attacks: attacks,
        positions: BreakInConnections.count,
      ),
      choices: [attacks.length, BreakInConnections.count],
      start: const [null, null],
      solution: const [null, null],
      notes: const [null, null],
      explanation: attackChosenText,
    );
  }

  /// The second part. The [attacker] is null if the coordinator attacks.
  SideTaskInstance defence(
    SideTaskContext context, {
    required Company? attacker,
    required ChosenAttack against,
  }) {
    final (:attack, :position) = against;
    final (:connections, :forged) = context.connections.build(
      attack,
      position: position,
      round: context.round,
    );
    final reasons = reasonsOfRound(context.round);
    final right = {
      for (final reason in forged.rightReasons)
        if (reasons.contains(reason)) reasons.indexOf(reason),
    };
    final connection = forged.connection;
    return SideTaskInstance(
      task: defenceTask(attacker?.name),
      board: ForgedConnection(
        attacker: attacker,
        connections: connections,
        forged: forged,
        reasons: reasons,
      ),
      choices: [connections.length, reasons.length],
      start: const [null, null],
      solution: [position, right.first],
      alsoRight: {1: right},
      notes: [null, rejectText(forged.rightReasons)],
      explanation: attackExplanation(
        attack,
        disguised: false,
        issuerName: connection.issuer.name,
        ownerName: connection.owner.name,
        certifiedName: connection.certificate.subject.commonName!,
        target: connection.target,
      ).join(' '),
    );
  }
}

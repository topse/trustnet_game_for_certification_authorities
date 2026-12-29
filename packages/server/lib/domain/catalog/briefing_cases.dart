import 'attacks.dart';

/// The first case to the new rule of a round (Spielregeln §7), by round and
/// always the plain variant. Null stands for a legitimate request.
const Map<int, CounterAttack?> counterBriefingCases = {
  1: null,
  2: CounterAttack.caRight,
  3: CounterAttack.foreignName,
};
const Map<int, GateAttack> gateBriefingCases = {
  1: GateAttack.selfSigned,
  2: GateAttack.caRight,
  3: GateAttack.wrongTarget,
  4: GateAttack.revoked,
};

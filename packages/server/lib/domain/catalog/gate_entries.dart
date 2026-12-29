import 'package:trustnet_shared/trustnet_shared.dart' show RejectionReason;

import '../pki/pki.dart';

/// What the console says was presented for a flawless connection (P1).
const neighbourSourceName = 'Nachbarzertifikat';

/// The same for a certificate of a pupils' company (P2).
String studentSourceName(String company) => 'Zertifikat von $company';

/// The attacks at the gate (Katalog §5). The right verdict on each is to reject
/// it; how it is built stands in the scenario generator.
enum GateAttack {
  selfSigned(
    id: 'K1',
    shortName: 'Selbstsigniertes Zertifikat',
    round: 1,
    defects: [Defect.chain],
    rightReasons: {RejectionReason.chain},
    keysNeeded: 1,
  ),
  foreignRoot(
    id: 'K2',
    shortName: 'Fremde Root',
    round: 1,
    defects: [Defect.chain],
    rightReasons: {RejectionReason.chain},
    keysNeeded: 1,
  ),
  forgedIssuer(
    id: 'K3',
    shortName: 'Gefälschter Aussteller',
    round: 1,
    defects: [Defect.chain, Defect.signature],
    rightReasons: {RejectionReason.chain, RejectionReason.signature},
    // One for the forged CA and one for the certificate below it.
    keysNeeded: 2,
  );

  const GateAttack({
    required this.id,
    required this.shortName,
    required this.round,
    required this.defects,
    required this.rightReasons,
    required this.keysNeeded,
  });

  /// Never leaves the server, except to the console.
  final String id;
  final String shortName;

  /// The round that introduces the attack.
  final int round;

  /// What the checklist reports, in its order.
  final List<Defect> defects;

  final Set<RejectionReason> rightReasons;
  final int keysNeeded;

  String get title => '$id – $shortName';

  /// Attacks of the running round come twice as often (Spielregeln §4.4).
  int weightIn(int round) => this.round == round ? 2 : 1;
}

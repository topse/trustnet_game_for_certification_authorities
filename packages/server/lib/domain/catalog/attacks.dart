import 'package:trustnet_shared/trustnet_shared.dart'
    show Desk, RefusalReason, RejectionReason;

import '../pki/pki.dart';

/// An attack of Katalog §5. How it is built stands in the scenario generator.
sealed class Attack {
  /// Never leaves the server, except to the console.
  String get id;

  /// What the projection calls it (Bildschirme §3).
  String get shortName;

  /// The round that introduces the attack.
  int get round;

  Desk get desk;
}

extension AttackTitle on Attack {
  String get title => '$id – $shortName';
}

/// In the order of the catalog.
const List<Attack> attackCatalog = [
  GateAttack.selfSigned,
  GateAttack.foreignRoot,
  GateAttack.forgedIssuer,
  CounterAttack.caRight,
  GateAttack.caRight,
  GateAttack.customerAsIssuer,
  GateAttack.wrongPurpose,
  CounterAttack.foreignName,
  CounterAttack.letterMismatch,
  CounterAttack.foreignNamespace,
  CounterAttack.wildcard,
  GateAttack.wrongTarget,
  GateAttack.foreignNamespace,
  GateAttack.revoked,
  TheftAttack.stolenCertificate,
];

/// The attacks at the gate. The right verdict on each is to reject it.
enum GateAttack implements Attack {
  selfSigned(
    id: 'K1',
    shortName: 'Selbstsigniert',
    round: 1,
    defects: [Defect.chain],
    rightReasons: {RejectionReason.chain},
  ),
  foreignRoot(
    id: 'K2',
    shortName: 'Fremde Root',
    round: 1,
    defects: [Defect.chain],
    rightReasons: {RejectionReason.chain},
    disguise: (
      defects: [Defect.chain, Defect.signature],
      rightReasons: {RejectionReason.chain, RejectionReason.signature},
    ),
  ),
  forgedIssuer(
    id: 'K3',
    shortName: 'Gefälschter Aussteller',
    round: 1,
    defects: [Defect.chain, Defect.signature],
    rightReasons: {RejectionReason.chain, RejectionReason.signature},
  ),
  caRight(
    id: 'Z2',
    shortName: 'Kundenzertifikat mit CA-Recht',
    round: 2,
    defects: [Defect.caRight],
    rightReasons: {RejectionReason.caRight},
    byNeighbour: true,
  ),
  customerAsIssuer(
    id: 'Z3',
    shortName: 'Ausgestellt von einem Kunden',
    round: 2,
    defects: [Defect.issuerNotCa],
    rightReasons: {RejectionReason.issuerNotCa},
    disguise: (
      defects: [Defect.issuerNotCa],
      rightReasons: {RejectionReason.issuerNotCa, RejectionReason.caRight},
    ),
    byNeighbour: true,
  ),
  wrongPurpose(
    id: 'Z4',
    shortName: 'Falscher Zweck',
    round: 2,
    defects: [Defect.purpose],
    rightReasons: {RejectionReason.purpose},
    byNeighbour: true,
  ),
  wrongTarget(
    id: 'N5',
    shortName: 'Falsches Ziel',
    round: 3,
    defects: [Defect.targetName],
    rightReasons: {RejectionReason.targetName},
    disguise: (
      defects: [Defect.targetName],
      rightReasons: {RejectionReason.targetName},
    ),
    byNeighbour: true,
  ),
  foreignNamespace(
    id: 'N6',
    shortName: 'Fremder Namensraum (Zertifikat)',
    round: 3,
    defects: [Defect.namespace],
    rightReasons: {RejectionReason.namespace},
  ),
  revoked(
    id: 'S2',
    shortName: 'Gesperrt',
    round: 4,
    defects: [Defect.revoked],
    rightReasons: {RejectionReason.revoked},
    byNeighbour: true,
  );

  const GateAttack({
    required this.id,
    required this.shortName,
    required this.round,
    required this.defects,
    required this.rightReasons,
    this.disguise,
    this.byNeighbour = false,
  });

  @override
  final String id;
  @override
  final String shortName;
  @override
  final int round;

  /// What the checklist reports for the plain variant, in its order.
  final List<Defect> defects;

  final Set<RejectionReason> rightReasons;

  /// The same for the disguised variant; null if there is none.
  final ({List<Defect> defects, Set<RejectionReason> rightReasons})? disguise;

  /// Whether the CA that signs is the neighbour the target belongs to, so that
  /// no name of a pupils' company can be used.
  final bool byNeighbour;

  @override
  Desk get desk => Desk.gate;
}

/// What follows from an urgent notice. It is not drawn, and the right verdict
/// depends on the list of the issuer (Spielregeln §8.3).
enum TheftAttack implements Attack {
  stolenCertificate;

  @override
  String get id => 'S3';
  @override
  String get shortName => 'Gestohlenes Zertifikat';
  @override
  int get round => 4;
  @override
  Desk get desk => Desk.gate;
}

/// The attacks at the counter. The right verdict on each is to refuse it.
enum CounterAttack implements Attack {
  caRight(
    id: 'Z1',
    shortName: 'Antrag auf CA-Recht',
    round: 2,
    defects: [Defect.caRight],
    rightReasons: {RefusalReason.rights},
    hasDisguise: true,
  ),
  foreignName(
    id: 'N1',
    shortName: 'Fremder Name',
    round: 3,
    defects: [Defect.customerName],
    rightReasons: {RefusalReason.notOwner},
    hasDisguise: true,
  ),
  letterMismatch(
    id: 'N2',
    shortName: 'Anschreiben weicht ab',
    round: 3,
    defects: [Defect.customerName],
    rightReasons: {RefusalReason.letterMismatch, RefusalReason.notOwner},
  ),
  foreignNamespace(
    id: 'N3',
    shortName: 'Fremder Namensraum (Antrag)',
    round: 3,
    defects: [Defect.namespace, Defect.customerName],
    rightReasons: {RefusalReason.namespace, RefusalReason.notOwner},
    hasDisguise: true,
  ),
  wildcard(
    id: 'N4',
    shortName: 'Platzhalter für alles',
    round: 3,
    defects: [Defect.customerName],
    rightReasons: {RefusalReason.notOwner},
  );

  const CounterAttack({
    required this.id,
    required this.shortName,
    required this.round,
    required this.defects,
    required this.rightReasons,
    this.hasDisguise = false,
  });

  @override
  final String id;
  @override
  final String shortName;
  @override
  final int round;

  /// What the checklist reports, in its order, if the request is granted.
  final List<Defect> defects;

  final Set<RefusalReason> rightReasons;
  final bool hasDisguise;

  /// Whether it also comes as a request for a TLS client. If none did, such a
  /// request would be known as legitimate without looking (Katalog §3, A2).
  bool forClients({required bool disguised}) => switch (this) {
    caRight => disguised,
    foreignName || letterMismatch || foreignNamespace => true,
    wildcard => false,
  };

  @override
  Desk get desk => Desk.counter;
}

import 'package:trustnet_shared/trustnet_shared.dart'
    show Decision, RejectionReason;

import '../catalog/rejection_reasons.dart';
import '../pki/pki.dart';
import 'effective_defects.dart';
import 'gate.dart';

/// What is right about a verdict, by the state at this moment (Spielregeln
/// §6.2). An attack is judged by the catalog; every other certificate is checked
/// against the [directory] as it is now.
GateVerdict judgeVerdict(
  ConnectionCase connection, {
  required Decision decision,
  required RejectionReason? reason,
  required DirectorySnapshot directory,
  required DateTime now,
}) {
  final source = connection.source;
  final found = source is AttackSource
      ? source.attack.defects
      : checkCertificate(
          cert: connection.certificate,
          presentedChain: [connection.sentAlong],
          directory: directory,
          purpose: Purpose.tlsServer,
          now: now,
          targetHost: connection.target,
        );
  final defects = effectiveDefects(found, connection.round);
  final rightReasons = source is AttackSource
      ? source.attack.rightReasons
      : reasonsFor(defects);
  final rejected = decision == Decision.reject;
  final decisionRight = rejected == defects.isNotEmpty;
  return GateVerdict(
    connection: connection,
    decision: decision,
    reason: reason,
    decisionRight: decisionRight,
    reasonRight: rejected && decisionRight
        ? rightReasons.contains(reason)
        : null,
    effectiveDefects: defects,
  );
}

/// What a rightly rejected certificate is complained about, in the order of the
/// checklist; empty if it is nothing to complain about. [atGate] are the
/// effective defects of the verdict, [atCounter] all the silent check found:
/// a replacement has to get past that check. Being revoked is no fault of the
/// issuer.
List<Defect> complaintDefects({
  required List<Defect> atGate,
  required List<Defect> atCounter,
  required int round,
}) {
  if (atGate.every((defect) => defect == Defect.revoked)) return const [];
  final found = {...atGate, ...effectiveDefects(atCounter, round)};
  return [
    for (final defect in Defect.values)
      if (defect != Defect.revoked && found.contains(defect)) defect,
  ];
}

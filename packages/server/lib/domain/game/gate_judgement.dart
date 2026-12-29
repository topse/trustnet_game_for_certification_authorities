import 'package:trustnet_shared/trustnet_shared.dart'
    show Decision, RejectionReason;

import '../catalog/rejection_reasons.dart';
import '../pki/pki.dart';
import 'effective_defects.dart';
import 'gate.dart';

/// What the coordinator knows about a connection at one moment.
class Assessment {
  Assessment._({
    required this.connection,
    required this.directory,
    required this.found,
    required this.defects,
    required this.rightReasons,
  });

  /// By the state at this moment (Spielregeln §6.2). An attack is judged by the
  /// catalog; every other certificate is checked against the [directory] as it
  /// is now.
  factory Assessment.of(
    ConnectionCase connection, {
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
    return Assessment._(
      connection: connection,
      directory: directory,
      found: found,
      defects: defects,
      rightReasons: source is AttackSource
          ? source.attack.rightReasons
          : reasonsFor(defects),
    );
  }

  final ConnectionCase connection;
  final DirectorySnapshot directory;

  /// All defects, whichever round they count from.
  final List<Defect> found;

  /// Those that count in the round of the [connection].
  final List<Defect> defects;

  final Set<RejectionReason> rightReasons;

  /// The way from the certificate towards the Root.
  late final List<ChainLink> chain = trace(defects);

  /// The same with other [defects].
  List<ChainLink> trace(List<Defect> defects) => traceChain(
    connection.certificate,
    [connection.sentAlong],
    directory,
    defects,
  );
}

/// A verdict a company has given, with what the server knows about it.
class GateVerdict {
  const GateVerdict(
    this.assessment, {
    required this.decision,
    required this.reason,
  });

  final Assessment assessment;
  final Decision decision;
  final RejectionReason? reason;

  /// With its round and source.
  ConnectionCase get connection => assessment.connection;

  List<Defect> get effectiveDefects => assessment.defects;

  bool get decisionRight =>
      (decision == Decision.reject) == effectiveDefects.isNotEmpty;

  /// Null unless the certificate was rightly rejected.
  bool? get reasonRight => decision == Decision.reject && decisionRight
      ? assessment.rightReasons.contains(reason)
      : null;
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

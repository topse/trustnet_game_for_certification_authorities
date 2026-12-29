import 'package:trustnet_shared/trustnet_shared.dart' show RejectionReason;

import '../game/effective_defects.dart';
import '../pki/pki.dart';

/// The defect each reason names (Spielregeln §5.3).
const _namedDefect = {
  RejectionReason.chain: Defect.chain,
  RejectionReason.signature: Defect.signature,
  RejectionReason.issuerNotCa: Defect.issuerNotCa,
  RejectionReason.caRight: Defect.caRight,
  RejectionReason.purpose: Defect.purpose,
  RejectionReason.targetName: Defect.targetName,
  RejectionReason.namespace: Defect.namespace,
  RejectionReason.revoked: Defect.revoked,
};

/// The reasons introduced up to the [round].
List<RejectionReason> reasonsOfRound(int round) => [
  for (final reason in RejectionReason.values)
    if (effectiveFromRound(_namedDefect[reason]!) <= round) reason,
];

/// The right reasons for rejecting a certificate with these effective
/// [defects]. A wrong validity has no reason of its own, so any is right.
Set<RejectionReason> reasonsFor(List<Defect> defects) =>
    defects.contains(Defect.time)
    ? RejectionReason.values.toSet()
    : {
        for (final reason in RejectionReason.values)
          if (defects.contains(_namedDefect[reason])) reason,
      };

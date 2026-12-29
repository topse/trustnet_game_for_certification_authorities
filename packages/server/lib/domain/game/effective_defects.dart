import '../pki/pki.dart';

/// The round that introduces the rule; before it the defect does not count
/// (Spielregeln §5.2).
int effectiveFromRound(Defect defect) => switch (defect) {
  Defect.chain || Defect.signature || Defect.time => 1,
  Defect.issuerNotCa || Defect.caRight || Defect.purpose => 2,
  Defect.namespace || Defect.targetName || Defect.customerName => 3,
  Defect.revoked => 4,
};

/// Those of the [defects] that count in the [round].
List<Defect> effectiveDefects(List<Defect> defects, int round) => [
  for (final defect in defects)
    if (effectiveFromRound(defect) <= round) defect,
];

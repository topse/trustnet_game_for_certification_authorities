import '../pki/pki.dart';
import 'counter.dart';
import 'effective_defects.dart';
import 'gate_judgement.dart';

/// Another company has rightly rejected a certificate of this one (Spielregeln
/// §6.3). It outlasts the round, and what it demands follows the rules of the
/// round it is in.
class Complaint {
  Complaint({
    required this.id,
    required this.rejectedBy,
    required this.rejected,
    required this.assessment,
    required this._round,
  });

  /// Random; nothing can be read from it.
  final String id;

  /// The name of the company that rejected.
  final String rejectedBy;

  final IssuedCertificate rejected;

  /// Of [rejected], as the gate saw it.
  final Assessment assessment;

  int _round;
  set round(int round) {
    _round = round;
    _chain = null;
  }

  /// The effective ones only.
  List<Defect> get defects => complaintDefects(
    atGate: effectiveDefects(assessment.found, _round),
    atCounter: rejected.defects,
    round: _round,
  );

  List<ChainLink>? _chain;

  /// The way from [rejected] towards the Root with its [defects].
  List<ChainLink> get chain => _chain ??= assessment.trace(defects);

  /// The replacement handed in last; null before the first one.
  IssuedCertificate? attempt;

  /// The [attempt] with what is effective of its defects.
  ({IssuedCertificate attempt, List<Defect> defects})? get retry =>
      switch (attempt) {
        final attempt? => (
          attempt: attempt,
          defects: effectiveDefects(attempt.defects, _round),
        ),
        null => null,
      };
}

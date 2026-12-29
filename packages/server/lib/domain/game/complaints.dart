import 'dart:math';

import '../pki/pki.dart';
import 'company.dart';
import 'complaint.dart';
import 'counter.dart';
import 'gate.dart';
import 'gate_judgement.dart';
import 'places.dart';
import 'revocation_list.dart';

/// How complaints come about and what repairs them (Spielregeln §6.3).
class Complaints {
  Complaints({
    required this.random,
    required this.check,
    required this.onRepaired,
  });

  final Random random;

  /// The silent check of a certificate handed in for a case.
  final IssuedCertificate Function(
    Certificate certificate,
    CounterCase answered,
  )
  check;

  /// The flawless replacement has just closed the complaint.
  final void Function(
    Company company,
    Complaint complaint,
    IssuedCertificate replacement,
  )
  onRepaired;

  /// A rightly rejected certificate goes back to its issuer, once.
  /// Null if nothing new comes of it.
  Complaint? raise(
    StudentSource source, {
    required Company rejectedBy,
    required Assessment atGate,
    required int round,
  }) {
    final certificate = source.certificate;
    if (certificate.complaint != null) return null;
    final complaint = Complaint(
      id: newCaseId(random),
      rejectedBy: rejectedBy.name,
      rejected: certificate,
      assessment: atGate,
      round: round,
    );
    if (complaint.defects.isEmpty) return null;
    source.issuer.counter.complain(complaint);
    return complaint;
  }

  /// The [company] hands in a replacement.
  void answer(
    Company company,
    Complaint complaint,
    IssuedCertificate replacement, {
    required int round,
  }) {
    complaint.answer(replacement);
    _closeIfRepaired(company, complaint, round);
  }

  /// Whether nothing can be done about the [complaint] in this [round]. That
  /// happens when a round is played before the one it came in: its defects do
  /// not count yet, or it only waits for a revocation nobody knows of yet.
  bool rests(Complaint complaint, {required int round}) =>
      complaint.defects.isEmpty ||
      round < revocationRound && complaint.replacement != null;

  /// Looks again at what the [company] has handed in, after its CA or its
  /// revocation list may have changed.
  void review(Company company, {required int round}) {
    for (final complaint in company.counter.complaints) {
      if (rests(complaint, round: round)) continue;
      complaint.review(
        (handedIn) => check(handedIn.certificate, handedIn.answered),
      );
      _closeIfRepaired(company, complaint, round);
    }
  }

  /// Whether the [company] has revoked the certificate complained about; null
  /// if that is not asked for in this [round] or impossible.
  bool? revoked(Company company, Complaint complaint, {required int round}) {
    final certificate = complaint.rejected.certificate;
    return round < revocationRound || !company.hasSigned(certificate)
        ? null
        : company.hasRevoked(certificate);
  }

  void _closeIfRepaired(Company company, Complaint complaint, int round) {
    final replacement = complaint.replacement;
    if (replacement == null ||
        revoked(company, complaint, round: round) == false) {
      return;
    }
    company.counter.resolve(complaint, replacement);
    onRepaired(company, complaint, replacement);
  }
}

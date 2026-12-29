import 'package:trustnet_shared/trustnet_shared.dart' show Decision, Desk;

import '../catalog/attacks.dart';
import '../game/company.dart';
import '../game/complaint.dart';
import '../game/counter.dart';
import '../game/gate.dart';
import '../game/gate_judgement.dart';
import '../pki/pki.dart';
import 'network_trust.dart';

/// A case a company has closed, with what it wins or loses by it (Spielregeln
/// §6). Companies see it from the settlement on.
sealed class ScoringEvent {
  const ScoringEvent(this.company, {required this.points, this.damage = 0});

  final Company company;
  final int points;

  /// What it takes from the network's trust.
  final Tenths damage;

  Desk get desk;

  /// Whether it belongs to a briefing case, which does not count.
  bool get briefing;

  /// Whether the verdict was right, the reason aside.
  bool get right;

  /// Whether the company has judged; else time has.
  bool get judged => true;

  /// The attack it is about; null for any other case.
  Attack? get attack => null;

  /// Whether the company has let an attacker or somebody's mistake through.
  bool get deceived => false;
}

/// A certificate issued for a request.
class RequestIssued extends ScoringEvent {
  const RequestIssued(
    super.company,
    this.certificate, {
    required this.defects,
    required super.points,
    super.damage,
  });

  final IssuedCertificate certificate;

  /// The effective ones.
  final List<Defect> defects;

  @override
  Desk get desk => Desk.counter;
  @override
  bool get briefing => certificate.answered.briefing;
  @override
  bool get right => attack == null && defects.isEmpty;
  @override
  Attack? get attack => certificate.answered.request.attack;
  @override
  bool get deceived => certificate.servesAttack;
}

class RequestRefused extends ScoringEvent {
  const RequestRefused(super.company, this.refused, {required super.points});

  final RefusedRequest refused;

  @override
  Desk get desk => Desk.counter;
  @override
  bool get briefing => refused.answered.briefing;
  @override
  bool get right => refused.right;
  @override
  Attack? get attack => refused.answered.request.attack;
}

class RequestExpired extends ScoringEvent {
  const RequestExpired(super.company, this.request, {required super.points});

  final CounterCase request;

  @override
  Desk get desk => Desk.counter;
  @override
  bool get briefing => false;
  @override
  bool get right => false;
  @override
  bool get judged => false;
}

/// The deduction for a faulty certificate has become due: another company has
/// complained about it or trusted it.
class FaultDue extends ScoringEvent {
  const FaultDue(
    super.company,
    this.certificate, {
    required this.defects,
    required super.points,
  });

  final IssuedCertificate certificate;

  /// The effective ones.
  final List<Defect> defects;

  @override
  Desk get desk => Desk.counter;
  @override
  bool get briefing => false;
  @override
  bool get right => false;
  @override
  bool get judged => false;
}

class ComplaintResolved extends ScoringEvent {
  const ComplaintResolved(
    super.company,
    this.complaint, {
    required this.defects,
    required this.chain,
    required super.points,
  });

  final Complaint complaint;

  /// Of the certificate complained about, as effective at this moment.
  final List<Defect> defects;
  final List<ChainLink> chain;

  @override
  Desk get desk => Desk.counter;
  @override
  bool get briefing => false;
  @override
  bool get right => true;
}

class ConnectionJudged extends ScoringEvent {
  const ConnectionJudged(
    super.company,
    this.verdict, {
    required super.points,
    super.damage,
  });

  final GateVerdict verdict;

  @override
  Desk get desk => Desk.gate;
  @override
  bool get briefing => verdict.connection.briefing;
  @override
  bool get right => verdict.decisionRight;

  bool get trusted => verdict.decision == Decision.trust;

  @override
  Attack? get attack => switch (verdict.connection.source) {
    AttackSource(:final attack) => attack,
    NeighbourSource() || StudentSource() => null,
  };
  @override
  bool get deceived => trusted && !right;
}

class ConnectionExpired extends ScoringEvent {
  const ConnectionExpired(
    super.company,
    this.assessment, {
    required super.points,
  });

  /// At the deadline.
  final Assessment assessment;

  @override
  Desk get desk => Desk.gate;
  @override
  bool get briefing => false;
  @override
  bool get right => false;
  @override
  bool get judged => false;
}

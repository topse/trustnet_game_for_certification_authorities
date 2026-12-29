import 'package:trustnet_shared/trustnet_shared.dart' show Decision, Desk;

import '../catalog/attacks.dart';
import '../game/company.dart';
import '../game/complaint.dart';
import '../game/counter.dart';
import '../game/gate.dart';
import '../game/gate_judgement.dart';
import '../game/notices.dart';
import '../game/revocation_list.dart';
import '../game/side_task.dart';
import '../pki/pki.dart';
import 'network_trust.dart';

/// Something a company wins or loses by (Spielregeln §6).
sealed class ScoringEvent {
  const ScoringEvent(this.company, {required this.points, this.damage = 0});

  final Company company;
  final int points;

  /// What it takes from the network's trust.
  final Tenths damage;

  /// Whether the company may see the points during the round already.
  bool get shownAtOnce => false;
}

/// The company has bought the next level of the hints on a case (Spielregeln
/// §6.4).
class HintBought extends ScoringEvent {
  const HintBought(super.company, {required super.points});

  @override
  bool get shownAtOnce => true;
}

/// The company has solved its side task (Spielregeln §14.4).
class SideTaskSolved extends ScoringEvent {
  const SideTaskSolved(super.company, {required super.points});

  @override
  bool get shownAtOnce => true;
}

/// The company has won the duel over its side task (Spielregeln §14.6).
class DuelWon extends ScoringEvent {
  DuelWon(this.task, {required super.points}) : super(task.company);

  final SideTask task;

  /// In a break-in the attack can get through while the company still defends
  /// itself; until then the points would tell it.
  @override
  bool get shownAtOnce => !task.open;
}

/// About a case of the company, most of the time that it has closed it.
/// Companies see it from the settlement on.
sealed class CaseEvent extends ScoringEvent {
  const CaseEvent(super.company, {required super.points, super.damage});

  Desk get desk;

  /// Whether it belongs to a briefing case, which does not count.
  bool get briefing;

  /// Whether the verdict was right, the reason aside.
  bool get right;

  /// Whether the reason given with a right refusal or rejection was right; null
  /// for every other event.
  bool? get reasonRight => null;

  /// Whether the company has judged; else time has.
  bool get judged => true;

  /// Whether it is about a request or a connection on a place of the company.
  /// Complaints and urgent notices are counted on their own, and some events
  /// only book what others make due.
  bool get inTally => true;

  /// The attack it is about; null for any other case.
  Attack? get attack => null;

  /// Whether the company has let an attacker or somebody's mistake through.
  bool get deceived => false;
}

/// A certificate issued for a request.
class RequestIssued extends CaseEvent {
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

class RequestRefused extends CaseEvent {
  const RequestRefused(super.company, this.refused, {required super.points});

  final RefusedRequest refused;

  @override
  Desk get desk => Desk.counter;
  @override
  bool get briefing => refused.answered.briefing;
  @override
  bool get right => refused.right;
  @override
  bool? get reasonRight => refused.reasonRight;
  @override
  Attack? get attack => refused.answered.request.attack;
}

class RequestExpired extends CaseEvent {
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
class FaultDue extends CaseEvent {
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
  @override
  bool get inTally => false;
}

/// What a round has made of an urgent notice: it was done, or the round ended
/// before.
class NoticeSettled extends CaseEvent {
  const NoticeSettled(
    super.company,
    this.notice, {
    required this.revokedAfter,
    required this.list,
    required super.points,
  });

  final Notice notice;

  /// Null if it was still open.
  final Duration? revokedAfter;

  /// The company's at that moment.
  final PublishedList? list;

  @override
  Desk get desk => Desk.counter;
  @override
  bool get briefing => false;
  @override
  bool get right => revokedAfter != null;
  @override
  bool get judged => revokedAfter != null;
  @override
  bool get inTally => false;
}

/// Another company has trusted the stolen certificate of this one while its
/// number was not on the list (Spielregeln §8.3).
class StolenCertificateUsed extends CaseEvent {
  const StolenCertificateUsed(
    super.company,
    this.notice, {
    required this.afterRevocation,
    required super.points,
    required super.damage,
  });

  final Notice notice;

  /// Whether the notice had been done and a later list lacked the number.
  final bool afterRevocation;

  @override
  Desk get desk => Desk.counter;
  @override
  bool get briefing => false;
  @override
  bool get right => false;
  @override
  bool get judged => false;
  @override
  bool get inTally => false;
}

class ComplaintResolved extends CaseEvent {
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
  bool get inTally => false;
  @override
  Desk get desk => Desk.counter;
  @override
  bool get briefing => false;
  @override
  bool get right => true;
}

class ConnectionJudged extends CaseEvent {
  const ConnectionJudged(
    super.company,
    this.verdict, {
    required this.afterTheft,
    required super.points,
    super.damage,
  });

  final GateVerdict verdict;

  /// Whether an urgent notice had been given about the certificate.
  final bool afterTheft;

  @override
  Desk get desk => Desk.gate;
  @override
  bool get briefing => verdict.connection.briefing;
  @override
  bool get right => verdict.decisionRight;
  @override
  bool? get reasonRight => verdict.reasonRight;

  bool get trusted => verdict.decision == Decision.trust;

  /// Whoever rejected a stolen certificate that nothing spoke against has not
  /// fended off an attack. A certificate that was merely called back counts as
  /// a revoked one, whoever issued it (Bildschirme §3).
  @override
  Attack? get attack => switch (verdict.connection.source) {
    AttackSource(:final attack) => attack,
    StolenSource() => trusted || right ? TheftAttack.stolenCertificate : null,
    StudentSource() when verdict.onlyRevoked => GateAttack.revoked,
    NeighbourSource() || StudentSource() => null,
  };
  @override
  bool get deceived => trusted && (!right || attack != null);
}

class ConnectionExpired extends CaseEvent {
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

import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show ClassResult, Decision, Desk;

import '../game/company.dart';
import '../game/complaint.dart';
import '../game/counter.dart';
import '../game/effective_defects.dart';
import '../game/game_config.dart';
import '../game/gate.dart';
import '../game/gate_judgement.dart';
import '../game/notices.dart';
import 'network_trust.dart';
import 'played_round.dart';
import 'ranking.dart';
import 'scoring_event.dart';

/// The verdicts of a company at one desk.
typedef Tally = ({int right, int wrong, int expired});

/// The scores of one game: what every closed case brings and what becomes of
/// the network's trust (Spielregeln §6 and §9).
class Scorebook {
  Scorebook({required this.config, required this.companies})
    : trust = NetworkTrust(config.trust);

  final GameConfig config;

  /// The pupils' companies as they are now.
  final List<Company> Function() companies;

  final NetworkTrust trust;

  final List<PlayedRound> _rounds = [];

  /// The last one may be running.
  List<PlayedRound> get rounds => List.unmodifiable(_rounds);

  bool _running = false;

  /// The rounds behind the companies.
  Iterable<PlayedRound> get settled =>
      _running ? _rounds.take(_rounds.length - 1) : _rounds;

  PlayedRound? get running => _running ? _rounds.last : null;

  /// The certificates whose deduction is due already.
  final Set<IssuedCertificate> _faultsDue = {};

  /// What the workbench stations have brought. It belongs to no round and
  /// counts at once.
  final List<({Company company, int points})> _stations = [];

  void stationPassed(Company company, int points) =>
      _stations.add((company: company, points: points));

  void startRound(int number, {required bool repeated}) {
    trust.startRound(repeated: repeated);
    _rounds.add(PlayedRound(number: number, trustBefore: trust.now));
    _running = true;
  }

  PlayedRound endRound() {
    final round = _rounds.last;
    _running = false;
    trust.suffer(round.damage);
    return round
      ..trustAfter = trust.now
      ..ranking = ranking();
  }

  void issued(Company company, IssuedCertificate certificate) {
    final defects = effectiveDefects(certificate.defects, certificate.round);
    final counts = !certificate.answered.briefing;
    final attack = certificate.answered.request.attack;
    final signed = counts && certificate.servesAttack;
    _add(
      RequestIssued(
        company,
        certificate,
        defects: defects,
        points: signed
            ? config.points.attackSigned
            : counts && attack == null && defects.isEmpty
            ? config.points.issuedCorrectly
            : 0,
        damage: signed ? _damageOf(config.trust.attackSigned) : 0,
      ),
    );
  }

  void refused(Company company, RefusedRequest refused) => _add(
    RequestRefused(
      company,
      refused,
      points: refused.answered.briefing
          ? 0
          : switch (refused.reasonRight) {
              true => config.points.refusedRightReason,
              false => config.points.refusedWrongReason,
              null => config.points.refusedLegitimate,
            },
    ),
  );

  void requestExpired(Company company, CounterCase request) =>
      _add(RequestExpired(company, request, points: config.points.expired));

  void complaintResolved(Company company, Complaint complaint) => _add(
    ComplaintResolved(
      company,
      complaint,
      defects: complaint.defects,
      chain: complaint.chain,
      points: config.points.complaintResolved,
    ),
  );

  void connectionExpired(Company company, Assessment assessment) => _add(
    ConnectionExpired(company, assessment, points: config.points.expired),
  );

  void connectionJudged(Company company, GateVerdict verdict) {
    final damages =
        verdict.decision == Decision.trust &&
        !verdict.decisionRight &&
        !verdict.connection.briefing;
    _add(
      ConnectionJudged(
        company,
        verdict,
        afterTheft: switch (verdict.connection.source) {
          StudentSource(:final certificate) => certificate.stolen,
          AttackSource() || NeighbourSource() => false,
        },
        points: verdict.connection.briefing ? 0 : _pointsFor(verdict),
        damage: damages
            ? _damageOf(switch (verdict.connection.source) {
                AttackSource() || StolenSource() => config.trust.attackTrusted,
                NeighbourSource() ||
                StudentSource() => config.trust.faultyCertificateTrusted,
              })
            : 0,
      ),
    );
    if (verdict.connection.source case StudentSource(
      :final issuer,
      :final certificate,
    )) {
      _chargeFault(issuer, certificate, verdict);
    }
    if (verdict.connection.source case StolenSource(:final notice)
        when verdict.decision == Decision.trust && verdict.decisionRight) {
      notice.uses++;
      _add(
        StolenCertificateUsed(
          notice.issuer,
          notice,
          afterRevocation: !notice.open,
          points: config.points.stolenCertificateUsed,
          damage: _damageOf(config.trust.stolenCertificateUsed),
        ),
      );
    }
  }

  /// The company has published the list its [notice] asked for. Between the
  /// rounds there is nothing to book.
  void noticeDone(Notice notice) {
    if (!_running) return;
    _add(
      NoticeSettled(
        notice.issuer,
        notice,
        revokedAfter: notice.revokedAfter,
        list: notice.issuer.revocationList,
        points: !notice.inItsRound
            ? 0
            : notice.revokedAfter! <= config.revocation.inTime
            ? config.points.revokedInTime
            : config.points.revokedLate,
      ),
    );
  }

  /// The round ends for the [notice]: one that is open or has cost its company
  /// something appears in the settlement in any case.
  void noticeAtRoundEnd(Notice notice) {
    final events = _rounds.last.eventsOf(notice.issuer);
    final settled = events.any((e) => e is NoticeSettled && e.notice == notice);
    final used = events.any(
      (e) => e is StolenCertificateUsed && e.notice == notice,
    );
    if (settled || !(notice.open || used)) return;
    _add(
      NoticeSettled(
        notice.issuer,
        notice,
        revokedAfter: notice.revokedAfter,
        list: notice.issuer.revocationList,
        points: 0,
      ),
    );
  }

  Tenths _damageOf(int value) => trust.damageOf(
    value,
    companies: companies().where((c) => c.operational).length,
  );

  int _pointsFor(GateVerdict verdict) => switch (verdict) {
    GateVerdict(decision: Decision.trust, decisionRight: true) =>
      config.points.trustedRightly,
    GateVerdict(decision: Decision.trust) => config.points.trustedFaulty,
    GateVerdict(decisionRight: false) => config.points.rejectedFlawless,
    GateVerdict(reasonRight: true) => config.points.rejectedRightReason,
    _ => config.points.rejectedWrongReason,
  };

  /// The first company that judges a faulty certificate makes the deduction
  /// due: either it complains or the harm is done.
  void _chargeFault(
    Company issuer,
    IssuedCertificate certificate,
    GateVerdict verdict,
  ) {
    if (certificate.answered.briefing) return;
    final round = verdict.connection.round;
    final defects = complaintDefects(
      atGate: verdict.effectiveDefects,
      atCounter: certificate.defects,
      round: round,
    );
    if (defects.isEmpty || !_faultsDue.add(certificate)) return;
    _add(
      FaultDue(
        issuer,
        certificate,
        defects: defects,
        points: config.points.issuedFaulty,
      ),
    );
  }

  void _add(ScoringEvent event) => _rounds.last.events.add(event);

  /// The score of the [company], with the running round or not.
  int pointsOf(Company company, {bool withRunning = false}) =>
      _scoreOf(company, withRunning ? _rounds : settled).points;

  ({Company company, int points, Tenths damage}) _scoreOf(
    Company company,
    Iterable<PlayedRound> rounds,
  ) {
    var points = 0;
    var damage = 0;
    for (final station in _stations) {
      if (station.company == company) points += station.points;
    }
    for (final round in rounds) {
      for (final event in round.eventsOf(company)) {
        points += event.points;
        damage += event.damage;
      }
    }
    return (company: company, points: points, damage: damage);
  }

  /// After the last settlement. A company that never had a CA is not in it; one
  /// that is replacing its CA is.
  List<Standing> ranking() => rank([
    for (final company in companies())
      if (company.caCertificate != null) _scoreOf(company, settled),
  ]);

  /// The one before [ranking]; empty if there was none.
  List<Standing> get previousRanking => settled.length < 2
      ? const []
      : settled.elementAt(settled.length - 2).ranking;

  /// Of the running round or the one last played; briefing cases don't count.
  Tally tallyOf(Company company, Desk desk) {
    var right = 0, wrong = 0, expired = 0;
    for (final event
        in _rounds.lastOrNull?.eventsOf(company) ?? const <ScoringEvent>[]) {
      if (event.desk != desk || event.briefing || !event.closesCase) continue;
      if (!event.judged) {
        expired++;
      } else if (event.right) {
        right++;
      } else {
        wrong++;
      }
    }
    return (right: right, wrong: wrong, expired: expired);
  }

  /// How many cases have been judged in the running round.
  int get handledCases =>
      running?.events.where((e) => e.judged && !e.briefing).length ?? 0;

  /// What the running round will take from the trust so far.
  Tenths get runningDamage => min(running?.damage ?? 0, trust.now);

  /// What has become of the network.
  ClassResult get classResult => switch (rounded(trust.now)) {
    final now when now >= config.trust.stableFrom => ClassResult.stable,
    final now when now >= config.trust.damagedFrom => ClassResult.damaged,
    _ => ClassResult.critical,
  };
}

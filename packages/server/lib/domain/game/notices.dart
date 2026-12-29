import 'dart:math';

import '../pki/pki.dart';
import 'company.dart';
import 'counter.dart';
import 'effective_defects.dart';
import 'game_config.dart';
import 'places.dart';
import 'revocation_list.dart';

/// A customer's key has been stolen, and the company has to revoke the
/// certificate (Spielregeln §8.2). All times are by the clock of the issuer.
class Notice {
  Notice._({
    required this.id,
    required this.issuer,
    required this.certificate,
    required this.round,
    required this.receivedAt,
  });

  /// Random; nothing can be read from it.
  final String id;

  final Company issuer;

  /// The stolen one.
  final IssuedCertificate certificate;

  final int round;
  final Duration receivedAt;

  Duration? _revokedAfter;

  /// How long it took until a published list had the serial number; null while
  /// the notice is open.
  Duration? get revokedAfter => _revokedAfter;

  bool get open => _revokedAfter == null;

  /// Whether the round it came in is still going on. Only then it brings
  /// points.
  bool _inItsRound = true;
  bool get inItsRound => _inItsRound;

  /// Whether it was done before the round began that was started last.
  bool _past = false;

  /// How many companies the certificate has been presented to as a stolen one.
  int presentations = 0;

  /// How many of them have trusted it while the list did not warn them.
  int uses = 0;
}

/// The urgent notices of one game and what is done with the stolen
/// certificates.
class Notices {
  Notices({required this.random, required this.rules});

  final Random random;
  final RevocationRules rules;

  int _round = 0;

  /// In game time.
  Duration _roundStart = Duration.zero;

  /// Between these two after the start of the round the notices come.
  late TimeWindow _window;

  /// Before the round that introduces revocation nobody could do anything about
  /// a stolen certificate. It can be played again after round 4.
  bool get _resting => _round < revocationRound;

  /// When the notice of this round is due for a company; null once it is there.
  final _due = <Company, Duration?>{};

  final _all = <Notice>[];

  /// Those the [company] has got, the oldest first.
  Iterable<Notice> of(Company company) =>
      _all.where((notice) => notice.issuer == company);

  Notice? latestOf(Company company) => of(company).lastOrNull;

  /// The one on the desk of the [company]: open or done in this round.
  Notice? onDeskOf(Company company) {
    final latest = latestOf(company);
    return latest == null || latest._past || _resting ? null : latest;
  }

  /// [now] is game time.
  void startRound(
    int round, {
    required Duration now,
    required Duration length,
  }) {
    _round = round;
    _window = rules.noticeWindow(length);
    _roundStart = now;
    _due.clear();
    for (final notice in _all) {
      notice._past = !notice.open;
    }
  }

  /// The [company] has a new CA. What it was to revoke has become worthless.
  void caReplaced(Company company) => _all.removeWhere(
    (notice) =>
        notice.issuer == company &&
        notice.open &&
        !company.hasSigned(notice.certificate.certificate),
  );

  void endRound() {
    for (final notice in _all) {
      notice._inItsRound = false;
    }
  }

  Duration? _dueFor(Company company) => _resting
      ? null
      : _due.putIfAbsent(company, () {
          return company.clock.at(_roundStart) + _window.draw(random);
        });

  /// When the next notice for the [company] can come, if it takes nothing but
  /// time.
  Duration? nextFor(Company company, {required Duration now}) {
    final due = _dueFor(company);
    final waits = due != null && due > now && !_hasOpen(company);
    return waits ? due : null;
  }

  bool _hasOpen(Company company) => latestOf(company)?.open ?? false;

  /// Gives the [company] its notice of this round as soon as it is due and
  /// there is a certificate for it, unless the time for the full points would
  /// outlast the round, which ends at [roundEnd]. There are never two open ones. Null if
  /// there is no new one.
  Notice? issue(
    Company company, {
    required Duration now,
    required Duration roundEnd,
  }) {
    final due = _dueFor(company);
    if (due == null || now < due || _hasOpen(company)) return null;
    if (now + rules.inTime > roundEnd) return null;
    final stolen = _youngestFlawless(company);
    if (stolen == null) return null;
    stolen.stolen = true;
    _due[company] = null;
    final notice = Notice._(
      id: newCaseId(random),
      issuer: company,
      certificate: stolen,
      round: _round,
      receivedAt: now,
    );
    _all.add(notice);
    return notice;
  }

  IssuedCertificate? _youngestFlawless(Company company) => company
      .counter
      .issued
      .reversed
      .where(
        (issued) =>
            issued.answered.request.purpose == Purpose.tlsServer &&
            issued.answered.request.attack == null &&
            issued.inCirculation &&
            effectiveDefects(issued.defects, _round).isEmpty &&
            !company.hasRevoked(issued.certificate) &&
            company.hasSigned(issued.certificate),
      )
      .firstOrNull;

  /// The notice that is done now that the [company] has published its list, if
  /// there is one.
  Notice? doneBy(Company company, {required Duration now}) {
    final notice = latestOf(company);
    if (notice == null ||
        !notice.open ||
        !company.hasRevoked(notice.certificate.certificate)) {
      return null;
    }
    return notice.._revokedAfter = now - notice.receivedAt;
  }

  /// The notice whose stolen certificate is to be presented to the [examiner]
  /// next (Spielregeln §8.3). Its host name must not have been there: one that
  /// comes back would give the theft away. [now] is game time.
  Notice? toPresentTo(Company examiner, {required Duration now}) =>
      _all.where((notice) {
        final issued = notice.certificate;
        return !_resting &&
            !notice._past &&
            notice.issuer != examiner &&
            // Without its onboarding it could not revoke anything.
            notice.issuer.operational &&
            !notice.issuer.clock.held &&
            notice.issuer.clock.at(now) - notice.receivedAt >=
                rules.circulationAfter &&
            notice.presentations < rules.stolenPresentations &&
            !issued.explained &&
            !examiner.gate.shownTargets.contains(
              issued.answered.request.hostName,
            ) &&
            notice.issuer.hasSigned(issued.certificate);
      }).firstOrNull;
}

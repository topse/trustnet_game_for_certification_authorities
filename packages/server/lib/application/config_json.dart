import 'dart:convert';

import 'package:trustnet_shared/trustnet_shared.dart' show SideTaskMode;

import '../domain/game/game_config.dart';

/// All numbers of the [config]: two are the same if their JSON is.
Map<String, Object?> configToMap(GameConfig config) {
  Map<String, Object?> share(CaseShares shares) => {
    'counterAttack': shares.counterAttack,
    'gateAttack': shares.gateAttack,
    'gateStudent': shares.gateStudent,
    'gateNeighbour': shares.gateNeighbour,
  };
  final GameConfig(:shares, :revocation, :sideTasks, :points, :trust) = config;
  return {
    'roundDuration': config.roundDuration.inMicroseconds,
    'extension': config.extension.inMicroseconds,
    'roundCount': config.roundCount,
    'slotsPerDesk': config.slotsPerDesk,
    'refillDelay': config.refillDelay.inMicroseconds,
    'requestDeadline': config.requestDeadline.inMicroseconds,
    'connectionDeadline': config.connectionDeadline.inMicroseconds,
    'shares': {
      'easy': share(shares.easy),
      'normal': share(shares.normal),
      'hard': share(shares.hard),
    },
    'maxPresentations': config.maxPresentations,
    'currentRoundWeight': config.currentRoundWeight,
    'handCheckRounds': config.handCheckRounds.toList()..sort(),
    'revocation': {
      'earliestNotice': revocation.earliestNotice.inMicroseconds,
      'latestNotice': revocation.latestNotice.inMicroseconds,
      'inTime': revocation.inTime.inMicroseconds,
      'circulationAfter': revocation.circulationAfter.inMicroseconds,
      'stolenPresentations': revocation.stolenPresentations,
    },
    'sideTasks': {
      'mode': sideTasks.mode.name,
      'earliest': sideTasks.earliest.inMicroseconds,
      'latest': sideTasks.latest.inMicroseconds,
      'deadline': sideTasks.deadline.inMicroseconds,
      'namesNeeded': sideTasks.namesNeeded,
      'breakInChoice': sideTasks.breakInChoice.inMicroseconds,
      'breakInDefence': sideTasks.breakInDefence.inMicroseconds,
    },
    'points': {
      'issuedCorrectly': points.issuedCorrectly,
      'issuedFaulty': points.issuedFaulty,
      'refusedRightReason': points.refusedRightReason,
      'refusedWrongReason': points.refusedWrongReason,
      'refusedLegitimate': points.refusedLegitimate,
      'attackSigned': points.attackSigned,
      'complaintResolved': points.complaintResolved,
      'trustedRightly': points.trustedRightly,
      'rejectedRightReason': points.rejectedRightReason,
      'rejectedWrongReason': points.rejectedWrongReason,
      'rejectedFlawless': points.rejectedFlawless,
      'trustedFaulty': points.trustedFaulty,
      'revokedInTime': points.revokedInTime,
      'revokedLate': points.revokedLate,
      'stolenCertificateUsed': points.stolenCertificateUsed,
      'expired': points.expired,
      'stationWithoutMiss': points.stationWithoutMiss,
      'hint1': points.hint1,
      'hint2': points.hint2,
      'hint3': points.hint3,
      'sideTaskSolved': points.sideTaskSolved,
      'duelWon': points.duelWon,
    },
    'trust': {
      'start': trust.start,
      'recovery': trust.recovery,
      'afterOutage': trust.afterOutage,
      'attackTrusted': trust.attackTrusted,
      'attackSigned': trust.attackSigned,
      'faultyCertificateTrusted': trust.faultyCertificateTrusted,
      'stolenCertificateUsed': trust.stolenCertificateUsed,
      'referenceCompanies': trust.referenceCompanies,
      'stableFrom': trust.stableFrom,
      'damagedFrom': trust.damagedFrom,
    },
  };
}

bool sameConfig(GameConfig a, GameConfig b) =>
    jsonEncode(configToMap(a)) == jsonEncode(configToMap(b));

/// Reads what [configToMap] has written. Anything else is a [TypeError] or an
/// [ArgumentError].
GameConfig configFromMap(Map<String, Object?> config) {
  final shares = config._section('shares');
  final revocation = config._section('revocation');
  final sideTasks = config._section('sideTasks');
  final points = config._section('points');
  final trust = config._section('trust');
  CaseShares share(Map<String, Object?> level) => CaseShares(
    counterAttack: level._number('counterAttack'),
    gateAttack: level._number('gateAttack'),
    gateStudent: level._number('gateStudent'),
    gateNeighbour: level._number('gateNeighbour'),
  );
  return GameConfig(
    roundDuration: config._duration('roundDuration'),
    extension: config._duration('extension'),
    roundCount: config._number('roundCount'),
    slotsPerDesk: config._number('slotsPerDesk'),
    refillDelay: config._duration('refillDelay'),
    requestDeadline: config._duration('requestDeadline'),
    connectionDeadline: config._duration('connectionDeadline'),
    shares: LevelShares(
      easy: share(shares._section('easy')),
      normal: share(shares._section('normal')),
      hard: share(shares._section('hard')),
    ),
    maxPresentations: config._number('maxPresentations'),
    currentRoundWeight: config._number('currentRoundWeight'),
    handCheckRounds: {
      for (final round in config['handCheckRounds'] as List) round as int,
    },
    revocation: RevocationRules(
      earliestNotice: revocation._duration('earliestNotice'),
      latestNotice: revocation._duration('latestNotice'),
      inTime: revocation._duration('inTime'),
      circulationAfter: revocation._duration('circulationAfter'),
      stolenPresentations: revocation._number('stolenPresentations'),
    ),
    sideTasks: SideTaskRules(
      mode: SideTaskMode.values.byName(sideTasks['mode'] as String),
      earliest: sideTasks._duration('earliest'),
      latest: sideTasks._duration('latest'),
      deadline: sideTasks._duration('deadline'),
      namesNeeded: sideTasks._number('namesNeeded'),
      breakInChoice: sideTasks._duration('breakInChoice'),
      breakInDefence: sideTasks._duration('breakInDefence'),
    ),
    points: PointValues(
      issuedCorrectly: points._number('issuedCorrectly'),
      issuedFaulty: points._number('issuedFaulty'),
      refusedRightReason: points._number('refusedRightReason'),
      refusedWrongReason: points._number('refusedWrongReason'),
      refusedLegitimate: points._number('refusedLegitimate'),
      attackSigned: points._number('attackSigned'),
      complaintResolved: points._number('complaintResolved'),
      trustedRightly: points._number('trustedRightly'),
      rejectedRightReason: points._number('rejectedRightReason'),
      rejectedWrongReason: points._number('rejectedWrongReason'),
      rejectedFlawless: points._number('rejectedFlawless'),
      trustedFaulty: points._number('trustedFaulty'),
      revokedInTime: points._number('revokedInTime'),
      revokedLate: points._number('revokedLate'),
      stolenCertificateUsed: points._number('stolenCertificateUsed'),
      expired: points._number('expired'),
      stationWithoutMiss: points._number('stationWithoutMiss'),
      hint1: points._number('hint1'),
      hint2: points._number('hint2'),
      hint3: points._number('hint3'),
      sideTaskSolved: points._number('sideTaskSolved'),
      duelWon: points._number('duelWon'),
    ),
    trust: TrustValues(
      start: trust._number('start'),
      recovery: trust._number('recovery'),
      afterOutage: trust._number('afterOutage'),
      attackTrusted: trust._number('attackTrusted'),
      attackSigned: trust._number('attackSigned'),
      faultyCertificateTrusted: trust._number('faultyCertificateTrusted'),
      stolenCertificateUsed: trust._number('stolenCertificateUsed'),
      referenceCompanies: trust._number('referenceCompanies'),
      stableFrom: trust._number('stableFrom'),
      damagedFrom: trust._number('damagedFrom'),
    ),
  );
}

extension on Map<String, Object?> {
  Map<String, Object?> _section(String key) =>
      this[key] as Map<String, Object?>;
  int _number(String key) => this[key] as int;
  Duration _duration(String key) => Duration(microseconds: _number(key));
}

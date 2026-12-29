import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show Difficulty, GameSettings, SideTaskMode;

/// The game's numbers (Spielregeln §12).
class GameConfig {
  const GameConfig({
    this.roundDuration = const Duration(minutes: 12),
    this.extension = const Duration(minutes: 2),
    this.roundCount = 4,
    this.slotsPerDesk = 2,
    this.refillDelay = const Duration(seconds: 5),
    this.requestDeadline = const Duration(minutes: 6),
    this.connectionDeadline = const Duration(minutes: 3),
    this.shares = const LevelShares(),
    this.maxPresentations = 2,
    this.currentRoundWeight = 2,
    this.handCheckRounds = const {1},
    this.revocation = const RevocationRules(),
    this.sideTasks = const SideTaskRules(),
    this.points = const PointValues(),
    this.trust = const TrustValues(),
  });

  final Duration roundDuration;

  /// What one extension adds to the running round.
  final Duration extension;

  final int roundCount;

  /// How many cases can be open at one desk.
  final int slotsPerDesk;

  /// How long a free place stays empty.
  final Duration refillDelay;

  final Duration requestDeadline;

  final Duration connectionDeadline;

  final LevelShares shares;

  /// To how many companies a certificate of a pupils' company is presented.
  final int maxPresentations;

  /// How much more often than an older attack one of the running round comes
  /// (Spielregeln §4.4).
  final int currentRoundWeight;

  /// The rounds in which signatures are checked step by step (Spielregeln
  /// §13.3).
  final Set<int> handCheckRounds;

  final RevocationRules revocation;

  final SideTaskRules sideTasks;

  final PointValues points;
  final TrustValues trust;

  /// What the facilitator finds set at first.
  GameSettings get settings => GameSettings(
    difficulty: Difficulty.normal,
    roundMinutes: roundDuration.inMinutes,
    sideTasks: sideTasks.mode,
  );
}

/// The urgent notice and the stolen certificate (Spielregeln §8).
class RevocationRules {
  const RevocationRules({
    this.earliestNotice = const Duration(minutes: 1),
    this.latestNotice = const Duration(minutes: 6),
    this.inTime = const Duration(minutes: 3),
    this.circulationAfter = const Duration(minutes: 3),
    this.stolenPresentations = 2,
  });

  /// Between these two after the start of the round the notice comes.
  final Duration earliestNotice;
  final Duration latestNotice;

  /// The same in a round of this [length]. In a short one the notice comes
  /// earlier, so that there is time for the full points and at least a minute
  /// left once the stolen certificate turns up.
  TimeWindow noticeWindow(Duration length) => TimeWindow.fitting(
    earliest: earliestNotice,
    latest: latestNotice,
    limit: _shorter(
      length - inTime,
      length - circulationAfter - const Duration(minutes: 1),
    ),
  );

  /// Up to this long after the notice a list brings the full points.
  final Duration inTime;

  /// How long after the notice the stolen certificate turns up at the gates,
  /// and at how many.
  final Duration circulationAfter;
  final int stolenPresentations;
}

/// The side tasks (Spielregeln §14).
class SideTaskRules {
  const SideTaskRules({
    this.mode = SideTaskMode.single,
    this.earliest = const Duration(minutes: 3),
    this.latest = const Duration(minutes: 7),
    this.deadline = const Duration(minutes: 3),
    this.namesNeeded = 7,
    this.breakInChoice = const Duration(seconds: 40),
    this.breakInDefence = const Duration(seconds: 90),
  });

  /// What the facilitator finds set at first.
  final SideTaskMode mode;

  /// Between these two after the start of the round the side task comes.
  final Duration earliest;
  final Duration latest;

  final Duration deadline;

  /// How many of the eight pairs of the name blitz have to be right.
  final int namesNeeded;

  /// The deadlines of the two parts of a break-in.
  final Duration breakInChoice;
  final Duration breakInDefence;

  /// When one that takes up to [needed] comes in a round of this [length]: in a
  /// short one earlier, so that the deadline still lies in it.
  TimeWindow window(Duration length, {required Duration needed}) =>
      TimeWindow.fitting(
        earliest: earliest,
        latest: latest,
        limit: length - needed,
      );
}

/// The time after the start of a round in which something comes.
class TimeWindow {
  const TimeWindow._(this.earliest, this.latest);

  /// Up to the [limit], or at once if that lies before the round.
  factory TimeWindow.fitting({
    required Duration earliest,
    required Duration latest,
    required Duration limit,
  }) {
    final end = _shorter(latest, limit < Duration.zero ? Duration.zero : limit);
    return TimeWindow._(_shorter(earliest, end), end);
  }

  final Duration earliest;
  final Duration latest;

  /// Any second of it.
  Duration draw(Random random) =>
      earliest +
      Duration(seconds: random.nextInt((latest - earliest).inSeconds + 1));
}

Duration _shorter(Duration a, Duration b) => a < b ? a : b;

/// The shares of each level of difficulty (Spielregeln §10).
class LevelShares {
  const LevelShares({
    this.easy = const CaseShares(
      counterAttack: 20,
      gateAttack: 30,
      gateStudent: 30,
      gateNeighbour: 40,
    ),
    this.normal = const CaseShares(
      counterAttack: 30,
      gateAttack: 40,
      gateStudent: 30,
      gateNeighbour: 30,
    ),
    this.hard = const CaseShares(
      counterAttack: 40,
      gateAttack: 50,
      gateStudent: 25,
      gateNeighbour: 25,
    ),
  });

  final CaseShares easy;
  final CaseShares normal;
  final CaseShares hard;

  CaseShares of(Difficulty difficulty) => switch (difficulty) {
    Difficulty.easy => easy,
    Difficulty.normal => normal,
    Difficulty.hard => hard,
  };
}

/// How often which cases come.
class CaseShares {
  const CaseShares({
    required this.counterAttack,
    required this.gateAttack,
    required this.gateStudent,
    required this.gateNeighbour,
  });

  /// Of 100 requests those that are to be refused, from the first round with
  /// such attacks on.
  final int counterAttack;

  /// How often the gate shows an attack, a certificate of a pupils' company and
  /// one of a neighbour, relative to each other.
  final int gateAttack;
  final int gateStudent;
  final int gateNeighbour;
}

/// What a company wins or loses (Game_Design §8.2).
class PointValues {
  const PointValues({
    this.issuedCorrectly = 20,
    this.issuedFaulty = -10,
    this.refusedRightReason = 20,
    this.refusedWrongReason = 10,
    this.refusedLegitimate = -10,
    this.attackSigned = -30,
    this.complaintResolved = 10,
    this.trustedRightly = 10,
    this.rejectedRightReason = 10,
    this.rejectedWrongReason = 5,
    this.rejectedFlawless = -10,
    this.trustedFaulty = -20,
    this.revokedInTime = 20,
    this.revokedLate = 5,
    this.stolenCertificateUsed = -10,
    this.expired = -5,
    this.stationWithoutMiss = 5,
    this.hint1 = -2,
    this.hint2 = -4,
    this.hint3 = -8,
    this.sideTaskSolved = 10,
    this.duelWon = 5,
  });

  final int issuedCorrectly;

  /// Due once per certificate, with the first complaint or damage.
  final int issuedFaulty;
  final int refusedRightReason;
  final int refusedWrongReason;
  final int refusedLegitimate;

  /// Signing what an attacker asked for.
  final int attackSigned;
  final int complaintResolved;
  final int trustedRightly;
  final int rejectedRightReason;
  final int rejectedWrongReason;
  final int rejectedFlawless;
  final int trustedFaulty;
  final int revokedInTime;
  final int revokedLate;

  /// For the issuer, each time somebody trusts the certificate before it is
  /// revoked.
  final int stolenCertificateUsed;
  final int expired;

  /// Getting through a workbench station without ever giving a wrong answer.
  final int stationWithoutMiss;

  /// The levels of the hints on a case.
  final int hint1;
  final int hint2;
  final int hint3;

  final int sideTaskSolved;

  /// On top of [sideTaskSolved]; in a break-in for getting through.
  final int duelWon;
}

/// The network's trust and what it loses (Game_Design §8.1, Spielregeln §9).
class TrustValues {
  const TrustValues({
    this.start = 100,
    this.recovery = 15,
    this.afterOutage = 50,
    this.attackTrusted = 4,
    this.attackSigned = 6,
    this.faultyCertificateTrusted = 2,
    this.stolenCertificateUsed = 4,
    this.referenceCompanies = 8,
    this.stableFrom = 75,
    this.damagedFrom = 40,
  });

  /// Also the highest value.
  final int start;

  /// What every round but the first begins with.
  final int recovery;

  /// Where the network goes on after an outage.
  final int afterOutage;

  /// The damage of one case in a class of [referenceCompanies].
  final int attackTrusted;
  final int attackSigned;
  final int faultyCertificateTrusted;
  final int stolenCertificateUsed;
  final int referenceCompanies;

  /// The lowest trust of a stable and of a damaged network.
  final int stableFrom;
  final int damagedFrom;
}

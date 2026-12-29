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
    this.attackShare = 40,
    this.studentShare = 30,
    this.neighbourShare = 30,
    this.maxPresentations = 2,
    this.currentRoundWeight = 2,
    this.handCheckRounds = const {1},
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

  /// How often the gate shows an attack, a certificate of a pupils' company and
  /// one of a neighbour, relative to each other (Spielregeln §10, "normal").
  final int attackShare;
  final int studentShare;
  final int neighbourShare;

  /// To how many companies a certificate of a pupils' company is presented.
  final int maxPresentations;

  /// How much more often than an older attack one of the running round comes
  /// (Spielregeln §4.4).
  final int currentRoundWeight;

  /// The rounds in which signatures are checked step by step (Spielregeln
  /// §13.3).
  final Set<int> handCheckRounds;

  final PointValues points;
  final TrustValues trust;
}

/// What a company wins or loses (Game_Design §8.2).
class PointValues {
  const PointValues({
    this.issuedCorrectly = 20,
    this.issuedFaulty = -10,
    this.complaintResolved = 10,
    this.trustedRightly = 10,
    this.rejectedRightReason = 10,
    this.rejectedWrongReason = 5,
    this.rejectedFlawless = -10,
    this.trustedFaulty = -20,
    this.expired = -5,
  });

  final int issuedCorrectly;

  /// Due once per certificate, with the first complaint or damage.
  final int issuedFaulty;
  final int complaintResolved;
  final int trustedRightly;
  final int rejectedRightReason;
  final int rejectedWrongReason;
  final int rejectedFlawless;
  final int trustedFaulty;
  final int expired;
}

/// The network's trust and what it loses (Game_Design §8.1, Spielregeln §9).
class TrustValues {
  const TrustValues({
    this.start = 100,
    this.recovery = 15,
    this.afterOutage = 50,
    this.attackTrusted = 4,
    this.faultyCertificateTrusted = 2,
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
  final int faultyCertificateTrusted;
  final int referenceCompanies;

  /// The lowest trust of a stable and of a damaged network.
  final int stableFrom;
  final int damagedFrom;
}

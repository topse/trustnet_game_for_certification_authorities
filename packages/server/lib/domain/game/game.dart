import 'dart:math';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../pki/pki.dart';
import '../scenario/customer.dart';
import 'authorities.dart';
import 'ca_request.dart';
import 'company.dart';
import 'company_name.dart';
import 'counter.dart';
import 'directory.dart';
import 'game_config.dart';
import 'hex.dart';
import 'intake_check.dart';
import 'key_source.dart';
import 'namespace.dart';
import 'play_clock.dart';
import 'refusal.dart';

export 'authorities.dart';
export 'company.dart';
export 'counter.dart' show CounterCase, IssuedCertificate;
export 'directory.dart';
export 'effective_defects.dart';
export 'game_config.dart';
export 'hex.dart';
export 'key_source.dart';
export 'refusal.dart';

/// Game_Design §7, in the order of the rounds.
const _roundTopics = [
  'Kette und Vertrauensanker',
  'Verwendungszweck und CA-Recht',
  'Namen',
  'Sperrung',
];

/// A place at the counter at one moment; [remaining] belongs to [open].
typedef SlotState = ({
  CounterCase? open,
  Duration? remaining,
  ClosedCase? lastClosed,
});

/// What happened at a company's counter in the whole game.
typedef CounterState = ({
  int open,
  int expired,
  List<IssuedCertificate> issued,
});

/// One game from the lobby to the final standings (Spielregeln §1).
class Game {
  Game({
    required this.clock,
    required this.random,
    required this.authorities,
    required this.keys,
    this.config = const GameConfig(),
  }) : _playClock = PlayClock(clock);

  final Clock clock;
  final Random random;
  final Authorities authorities;
  final KeySource keys;
  final GameConfig config;

  /// Its time is what rounds and cases are measured in.
  final PlayClock _playClock;

  GameState _state = GameState.lobby;

  int _roundNumber = 1;

  /// When the running round ends, in game time.
  Duration _roundEndsAt = Duration.zero;

  /// Whether time has changed something that [advance] has not reported yet.
  bool _changed = false;

  /// Time left of the running or paused round, null outside a round.
  Duration? get remaining {
    if (_state != GameState.round) return null;
    final left = _roundEndsAt - _playClock.now;
    return left.isNegative ? Duration.zero : left;
  }

  bool get isPaused => _state == GameState.round && _playClock.paused;

  /// Whether a round is on, paused or not. Asking changes nothing: ending a
  /// round whose time is up is [advance], which the caller has to announce.
  bool get _inRound =>
      _state == GameState.round && (isPaused || remaining != Duration.zero);

  GameStatus get status => GameStatus(
    state: _state,
    round: switch (_state) {
      GameState.lobby || GameState.tutorial => null,
      _ => RoundStatus(
        number: _roundNumber,
        topic: _roundTopics[_roundNumber - 1],
        remaining: remaining,
        paused: isPaused,
      ),
    },
  );

  final List<Company> _companies = [];

  /// The pupils' companies in the order of their founding.
  List<Company> get companies => List.unmodifiable(_companies);

  /// Founds a company under the name a team entered.
  Company found(String enteredName) {
    final (:name, :slug) = checkCompanyName(
      enteredName,
      takenSlugs: _companies.map((company) => company.slug),
    );
    final company = Company(
      name: name,
      slug: slug,
      joinCode: _newJoinCode(),
      counter: Counter(
        customers: drawCustomers(namespace: namespaceOf(slug), random: random),
        config: config,
        random: random,
        keys: keys,
      ),
    );
    _companies.add(company);
    return company;
  }

  Company companyWithJoinCode(String joinCode) => _companies.firstWhere(
    (company) => company.joinCode == joinCode,
    orElse: () => throw const Refusal(ApiErrorCode.unknownJoinCode),
  );

  /// Whether a company nobody is signed in to any more ceases to exist: only
  /// before the first round (Spielregeln §3).
  bool get abandonedCompaniesVanish => switch (_state) {
    GameState.lobby || GameState.tutorial || GameState.ready => true,
    GameState.round || GameState.settlement || GameState.ended => false,
  };

  /// The last device has left the [company].
  void abandon(Company company) {
    if (abandonedCompaniesVanish) _companies.remove(company);
  }

  Certificate get rootCertificate => authorities.root.certificate;

  /// The companies with a CA certificate, the coordinator's own among them,
  /// sorted by name.
  List<DirectoryListing> get directory => [
    for (final (:name, :slug) in neighbourCompanies)
      DirectoryListing(
        name: name,
        slug: slug,
        namespace: namespaceOf(slug),
        certificate: authorities.neighbours[slug]!.certificate,
      ),
    for (final company in _companies)
      if (company.caCertificate case final certificate?)
        DirectoryListing(
          name: company.name,
          slug: company.slug,
          namespace: company.namespace,
          certificate: certificate,
        ),
  ]..sort(compareByName);

  /// Why the [company] can neither submit a request nor confirm the import now,
  /// or null if it can.
  ApiErrorCode? _onboardingObstacle(Company company) {
    return switch (_state) {
      GameState.lobby || GameState.ended => ApiErrorCode.actionNotPossible,
      // Only the first CA certificate may arrive during a round.
      _ when _inRound && company.caCertificate != null =>
        ApiErrorCode.notDuringRound,
      // Nothing is uploaded while the round is paused (Spielregeln §1).
      _ when isPaused => ApiErrorCode.actionNotPossible,
      _ when company.operational => ApiErrorCode.actionNotPossible,
      _ => null,
    };
  }

  bool onboardingPossible(Company company) =>
      _onboardingObstacle(company) == null;

  void _requireOnboardingPossible(Company company) {
    final obstacle = _onboardingObstacle(company);
    if (obstacle != null) throw Refusal(obstacle);
  }

  /// The Root signs the request in [file] for the [company] at once.
  void submitCaRequest(Company company, List<int> file) {
    // Whatever else is wrong, the team has to learn that its key got out.
    if (containsPrivateKey(file)) {
      throw const Refusal(ApiErrorCode.containsPrivateKey);
    }
    _requireOnboardingPossible(company);
    final request = readCaRequest(file);
    company.receiveCa((
      certificate: issueCompanyCa(
        name: company.name,
        slug: company.slug,
        publicKey: request.publicKey,
        root: authorities.root,
        now: clock.now(),
        random: random,
      ),
      nameChanged: request.subject.commonName != companyCaName(company.name),
    ));
  }

  /// The [company] says it has imported the certificate with this
  /// [fingerprint], written as [hexWithColons] does.
  void confirmCaImport(Company company, String fingerprint) {
    _requireOnboardingPossible(company);
    final pending = company.pendingCa;
    if (pending == null ||
        hexWithColons(pending.certificate.fingerprint) != fingerprint) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    company.completeOnboarding();
  }

  /// Whether the facilitator can reset the onboarding of the [company].
  bool onboardingResettable(Company company) =>
      company.operational && !_inRound && _state != GameState.ended;

  void resetOnboarding(String slug) {
    final company = _companies.firstWhere(
      (company) => company.slug == slug,
      orElse: () => throw const Refusal(ApiErrorCode.unknownCompany),
    );
    if (!onboardingResettable(company)) {
      throw Refusal(
        _inRound ? ApiErrorCode.notDuringRound : ApiErrorCode.actionNotPossible,
      );
    }
    company.resetOnboarding();
  }

  String _newJoinCode() {
    while (true) {
      final code = random.nextInt(1000000).toString().padLeft(6, '0');
      if (_companies.every((company) => company.joinCode != code)) return code;
    }
  }

  /// The verdict "issue": the [company] answers the case with the certificate
  /// in [file]. It is checked at once, but the result stays with the server.
  void issueCertificate(Company company, String caseId, List<int> file) {
    // Whatever else is wrong, the team has to learn that its key got out.
    if (containsPrivateKey(file)) {
      throw const Refusal(ApiErrorCode.containsPrivateKey);
    }
    final now = _progress();
    final answered = company.counter.openCase(caseId);
    if (isPaused) throw const Refusal(ApiErrorCode.actionNotPossible);
    final request = answered.request;
    final certificate = intakeCheck(file, request.csr);
    final listings = directory;
    final snapshot = DirectorySnapshot(
      root: rootCertificate,
      companies: [
        for (final listing in listings)
          DirectoryCompany(
            caCertificate: listing.certificate,
            namespace: listing.namespace,
          ),
      ],
    );
    final defects = checkCertificate(
      cert: certificate,
      presentedChain: const [],
      directory: snapshot,
      purpose: request.purpose,
      now: clock.now(),
      request: RequestContext(
        subtree: request.customer.subtree,
        coverLetterNames: [request.hostName],
      ),
    );
    final signedBy = issuingCompany(certificate, snapshot)?.caCertificate;
    company.counter.issue(
      IssuedCertificate(
        answered: answered,
        certificate: certificate,
        defects: defects,
        signer: listings
            .where((listing) => listing.certificate == signedBy)
            .firstOrNull,
      ),
      now: now,
    );
  }

  /// The actions the state allows, in the order of the console's buttons.
  List<GameAction> get possibleActions => switch (_state) {
    GameState.lobby => [GameAction.openTutorial, GameAction.skipTutorial],
    GameState.tutorial => [GameAction.prepareRounds],
    GameState.ready => [GameAction.startRound],
    GameState.round => [
      isPaused ? GameAction.resumeRound : GameAction.pauseRound,
      GameAction.extendRound,
      GameAction.endRound,
    ],
    GameState.settlement => [
      if (_roundNumber < config.roundCount) GameAction.startNextRound,
      GameAction.repeatRound,
      GameAction.endGame,
    ],
    GameState.ended => [],
  };

  void apply(GameAction action) {
    _progress();
    if (!possibleActions.contains(action)) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    switch (action) {
      case GameAction.openTutorial:
        _state = GameState.tutorial;
      case GameAction.skipTutorial || GameAction.prepareRounds:
        _state = GameState.ready;
      case GameAction.startRound || GameAction.repeatRound:
        _startRound();
      case GameAction.startNextRound:
        _roundNumber++;
        _startRound();
      case GameAction.pauseRound:
        _playClock.pause();
      case GameAction.resumeRound:
        _playClock.resume();
      case GameAction.extendRound:
        _roundEndsAt += config.extension;
      case GameAction.endRound:
        _endRound();
      case GameAction.endGame:
        _state = GameState.ended;
    }
  }

  /// Does what is due by now: cases expire, free places are filled and a round
  /// whose time is up ends. Says whether that or anything since the last call
  /// has changed something.
  bool advance() {
    _progress();
    final changed = _changed;
    _changed = false;
    return changed;
  }

  /// The time until [advance] has something to do again, or null if only a
  /// request can bring that about.
  Duration? get untilNextEvent {
    if (_state != GameState.round || isPaused) return null;
    final next = [
      _roundEndsAt,
      for (final company in _companies) ...company.counter.events,
    ].reduce((a, b) => a < b ? a : b);
    final left = next - _playClock.now;
    return left.isNegative ? Duration.zero : left;
  }

  /// Returns the game time everything is now up to date with.
  Duration _progress() {
    final now = _playClock.now;
    if (_state != GameState.round) return now;
    final over = now >= _roundEndsAt;
    for (final company in _companies) {
      // Cases that outlast the round are discarded, not expired.
      if (company.counter.expire(over ? _roundEndsAt : now)) _changed = true;
    }
    if (_playClock.paused) return now;
    if (over) {
      _endRound();
      _changed = true;
      return now;
    }
    for (final company in _companies.where((company) => company.operational)) {
      if (company.counter.fill(now, round: _roundNumber)) _changed = true;
    }
    return now;
  }

  /// The places at the counter of the [company], or null if it has none to work
  /// at. No case shown has passed its deadline.
  List<SlotState>? deskOf(Company company) {
    final now = _progress();
    if (_state != GameState.round || !company.operational) return null;
    return [
      for (final slot in company.counter.slots)
        (
          open: slot.open,
          remaining: switch (slot.open) {
            final open? => open.deadline - now,
            null => null,
          },
          lastClosed: slot.lastClosed,
        ),
    ];
  }

  CounterState counterRecordOf(Company company) {
    _progress();
    final counter = company.counter;
    return (
      open: counter.slots.where((slot) => slot.open != null).length,
      expired: counter.expired,
      issued: counter.issued,
    );
  }

  void _startRound() {
    _state = GameState.round;
    _playClock.resume();
    _roundEndsAt = _playClock.now + config.roundDuration;
  }

  void _endRound() {
    _state = GameState.settlement;
    for (final company in _companies) {
      company.counter.clear();
    }
  }
}

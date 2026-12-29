import 'dart:math';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart'
    hide ConnectionCase, SignatureSteps;

import '../catalog/attacks.dart';
import '../catalog/briefings.dart';
import '../catalog/refusal_reasons.dart';
import '../catalog/rejection_reasons.dart';
import '../pki/pki.dart';
import '../scenario/request.dart';
import '../scoring/scorebook.dart';
import '../scoring/scoring_event.dart';
import '../scoring/settlement.dart';
import '../tutorial/tutorial.dart';
import 'attack_examples.dart';
import 'authorities.dart';
import 'ca_request.dart';
import 'company.dart';
import 'company_register.dart';
import 'complaint.dart';
import 'complaints.dart';
import 'connection_names.dart';
import 'connection_supply.dart';
import 'counter.dart';
import 'directory.dart';
import 'gate.dart';
import 'gate_judgement.dart';
import 'game_config.dart';
import 'hex.dart';
import 'intake_check.dart';
import 'key_source.dart';
import 'notices.dart';
import 'places.dart';
import 'play_clock.dart';
import 'refusal.dart';
import 'revocation_list.dart';
import 'round_time.dart';
import 'signature_check.dart';
import 'silent_check.dart';

export 'authorities.dart';
export 'company.dart';
export 'complaint.dart';
export 'counter.dart'
    show CounterCase, CounterVerdict, IssuedCertificate, RefusedRequest;
export 'directory.dart';
export 'effective_defects.dart';
export 'gate.dart'
    show
        AttackSource,
        CheckedSignature,
        ConnectionCase,
        GateSource,
        NeighbourSource,
        StolenSource,
        StudentSource;
export 'game_config.dart';
export 'gate_judgement.dart' show Assessment, GateVerdict;
export 'hex.dart';
export 'key_source.dart';
export 'notices.dart' show Notice;
export 'refusal.dart';
export 'revocation_list.dart' show PublishedList;

/// A place at the counter.
typedef SlotState = PlaceState<CounterCase, ClosedCase, CounterVerdict>;

/// A place at the gate.
typedef GatePlaceState =
    PlaceState<ConnectionCase, ClosedConnection, GateVerdict>;

/// What happened at a company's gate in the whole game.
typedef GateState = ({int open, int expired, List<GateVerdict> verdicts});

/// What happened at a company's counter in the whole game.
typedef CounterState = ({
  int open,
  int expired,
  List<IssuedCertificate> issued,
  List<RefusedRequest> refused,
});

/// An urgent notice and how much of the rounds' time has passed since it came.
typedef NoticeState = ({Notice notice, Duration since});

/// One game from the lobby to the final standings (Spielregeln §1).
class Game {
  Game({
    required this.clock,
    required this.random,
    required this.authorities,
    required this.keys,
    this.config = const GameConfig(),
  }) : _playClock = PlayClock(clock),
       _register = CompanyRegister(
         clock: clock,
         config: config,
         random: random,
         keys: keys,
         authorities: authorities,
       ),
       _notices = Notices(random: random, rules: config.revocation) {
    _names = ConnectionNames(
      random: random,
      companies: () => companies,
      directory: () => directory,
    );
    _connections = ConnectionSupply(
      clock: clock,
      random: random,
      authorities: authorities,
      config: config,
      names: _names,
      neighbourLists: _register.neighbourLists,
      notices: _notices,
    );
    scores = Scorebook(config: config, companies: () => companies);
    tutorial = Tutorial(
      clock: clock,
      random: random,
      sampleChain: authorities.sampleChain,
      pointsWithoutMiss: config.points.stationWithoutMiss,
      onPointsEarned: scores.stationPassed,
    );
  }

  final Clock clock;
  final Random random;
  final Authorities authorities;
  final KeySource keys;
  final GameConfig config;

  /// Its time is what rounds and cases are measured in.
  final PlayClock _playClock;

  final Notices _notices;

  late final Complaints _complaints = Complaints(
    random: random,
    check: _check,
    onRepaired: (company, complaint, replacement) {
      scores.complaintResolved(company, complaint);
      _circulate(company, replacement);
    },
  );

  late final ConnectionNames _names;

  /// What the gates show.
  late final ConnectionSupply _connections;

  GameState _state = GameState.lobby;

  int _roundNumber = 1;

  Difficulty _difficulty = Difficulty.normal;

  /// Counts for all new cases of the next round.
  Difficulty get difficulty => _difficulty;

  /// The one of the round started last.
  Difficulty _roundDifficulty = Difficulty.normal;

  /// Of the round started last.
  late RoundTime _time;

  /// What the companies have won and lost. Until the settlement nobody but the
  /// facilitator may learn of the running round.
  late final Scorebook scores;

  /// What becomes of it. To change something go through the game.
  late final Tutorial tutorial;

  Settlement? _settlement;

  /// The one of the round played last, while the class goes through it.
  Settlement? get settlement => _settlement;

  /// Whether time has changed something that [advance] has not reported yet.
  bool _changed = false;

  /// Time left of the running or paused round, null outside a round.
  Duration? get remaining {
    if (_state != GameState.round) return null;
    final left = _time.end - _playClock.now;
    return left.isNegative ? Duration.zero : left;
  }

  /// Time left until the companies are to swap desks; null once that is over
  /// and outside a round.
  Duration? get _untilHalftime {
    final halftime = _state == GameState.round ? _time.halftime : null;
    if (halftime == null) return null;
    final left = halftime - _playClock.now;
    return left > Duration.zero ? left : null;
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
        topic: briefings[_roundNumber - 1].topic,
        remaining: remaining,
        untilHalftime: _untilHalftime,
        paused: isPaused,
        last: _roundNumber == config.roundCount,
      ),
    },
  );

  final CompanyRegister _register;

  /// The pupils' companies in the order of their founding.
  List<Company> get companies => _register.companies;

  /// Founds a company under the name a team entered.
  Company found(String enteredName) => _register.found(enteredName);

  Company companyWithJoinCode(String joinCode) =>
      _register.withJoinCode(joinCode);

  /// Whether a company nobody is signed in to any more ceases to exist: only
  /// before the first round (Spielregeln §3).
  bool get abandonedCompaniesVanish => switch (_state) {
    GameState.lobby || GameState.tutorial || GameState.ready => true,
    GameState.round || GameState.settlement || GameState.ended => false,
  };

  /// The last device has left the [company].
  void abandon(Company company) {
    if (abandonedCompaniesVanish) _register.remove(company);
  }

  Certificate get rootCertificate => authorities.root.certificate;

  /// The companies with a CA certificate, the coordinator's own among them,
  /// sorted by name.
  List<DirectoryListing> get directory => _register.directory;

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
    _notices.caReplaced(company);
    _noteDesk(company);
  }

  /// Whether steps can be handed in and stations worked at (Spielregeln §1).
  bool get tutorialOpen => switch (_state) {
    GameState.tutorial || GameState.ready || GameState.settlement => true,
    GameState.lobby || GameState.round || GameState.ended => false,
  };

  void _requireTutorialOpen() {
    _progress();
    if (!tutorialOpen) throw const Refusal(ApiErrorCode.actionNotPossible);
  }

  /// See [Tutorial.submit].
  Checked submitTutorialStep(
    Company company,
    TutorialStep step,
    List<int>? file,
  ) {
    // Whatever else is wrong, the team has to learn that its key got out.
    if (file != null && containsPrivateKey(file)) {
      throw const Refusal(ApiErrorCode.containsPrivateKey);
    }
    _requireTutorialOpen();
    return tutorial.submit(company, step, file);
  }

  /// See [Tutorial.act].
  void actAtStation(
    Company company,
    Station station,
    StationAction action, {
    required int stage,
  }) {
    _requireTutorialOpen();
    tutorial.act(company, station, action, stage: stage);
  }

  /// See [Tutorial.answer].
  void answerAtStation(
    Company company,
    Station station,
    int position, {
    required int stage,
  }) {
    _requireTutorialOpen();
    tutorial.answer(company, station, position, stage: stage);
  }

  /// The briefings of all rounds that have begun.
  List<Briefing> get issuedBriefings => switch (_state) {
    GameState.lobby || GameState.tutorial || GameState.ready => const [],
    _ => briefings.sublist(0, _roundNumber),
  };

  /// The [company] has read the [issuedBriefings] up to that of the [round].
  /// With the last one it gets its desk.
  void confirmBriefings(Company company, int round) {
    _progress();
    if (!issuedBriefings.any((briefing) => briefing.round == round)) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    company.briefedUpTo = max(company.briefedUpTo, round);
    _noteDesk(company);
  }

  /// The [company] has read why its verdict on this briefing case was right or
  /// wrong.
  void closeBriefing(Company company, String caseId) {
    _progress();
    if (!company.counter.closeBriefing(caseId) &&
        !company.gate.closeBriefing(caseId)) {
      throw const Refusal(ApiErrorCode.caseClosed);
    }
  }

  /// From now on a [company] that has a desk is expected to give verdicts.
  void _noteDesk(Company company) {
    if (_hasDesk(company)) company.lastActiveAt ??= _playClock.now;
  }

  /// Whether the facilitator can reset the onboarding of the [company].
  bool onboardingResettable(Company company) =>
      company.operational && !_inRound && _state != GameState.ended;

  void resetOnboarding(String slug) {
    final company = _register.withSlug(slug);
    if (!onboardingResettable(company)) {
      throw Refusal(
        _inRound ? ApiErrorCode.notDuringRound : ApiErrorCode.actionNotPossible,
      );
    }
    company.resetOnboarding();
  }

  bool get difficultyChangeable => _state != GameState.round;

  void selectDifficulty(Difficulty difficulty) {
    _progress();
    if (!difficultyChangeable) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    _difficulty = difficulty;
  }

  /// The [company] hands in the certificate in [file], as the verdict "issue" on
  /// a request or as the replacement for a complaint. It is checked at once;
  /// only a complaint tells the result.
  void issueCertificate(Company company, String caseId, List<int> file) {
    // Whatever else is wrong, the team has to learn that its key got out.
    if (containsPrivateKey(file)) {
      throw const Refusal(ApiErrorCode.containsPrivateKey);
    }
    final now = _progress();
    final complaint = company.counter.complaintWithId(caseId);
    final answered =
        complaint?.rejected.answered ?? company.counter.openCase(caseId);
    // A complaint outlasts the round, but nothing is handed in between two.
    if (isPaused || !_hasDesk(company)) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    final issued = _check(intakeCheck(file, answered.request.csr), answered);
    company.lastActiveAt = now;
    if (complaint == null) {
      company.counter.issue(issued, now: now);
      scores.issued(company, issued);
      _circulate(company, issued);
    } else {
      _complaints.answer(company, complaint, issued, round: _roundNumber);
    }
  }

  IssuedCertificate _check(Certificate certificate, CounterCase answered) =>
      silentCheck(
        certificate,
        answered: answered,
        round: _roundNumber,
        listings: directory,
        directory: _register.snapshot,
        now: clock.now(),
      );

  void _circulate(Company company, IssuedCertificate issued) {
    // What an attacker has got does its damage at once (Spielregeln §4.4).
    if (issued.answered.request.attack == null) {
      _connections.uploaded(company, issued);
    }
  }

  /// See [Complaints.review]. Between the rounds complaints rest.
  void _reviewComplaints(Company company) {
    if (_state == GameState.round && company.operational) {
      _complaints.review(company, round: _roundNumber);
    }
  }

  /// Whether the companies know of revocation by now.
  bool get showsRevocationLists => issuedBriefings.length >= revocationRound;

  /// Whether the [company] can publish a revocation list, during a pause and
  /// between the rounds too.
  bool revocationPossible(Company company) =>
      showsRevocationLists && _state != GameState.ended && company.operational;

  /// The revocation list in [file] replaces the one the [company] has published
  /// before.
  void publishRevocationList(Company company, List<int> file) {
    _progress();
    if (!revocationPossible(company)) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    company.revocationList = PublishedList(
      listIntakeCheck(file, company.caCertificate!),
      at: clock.now(),
    );
    final now = _playClock.now;
    if (_hasDesk(company)) company.lastActiveAt = now;
    final done = _notices.doneBy(company, now: now);
    if (done != null) scores.noticeDone(done);
    _reviewComplaints(company);
  }

  /// The urgent notice on the desk of the [company], or null if there is none
  /// or no desk.
  NoticeState? noticeOf(Company company) {
    _progress();
    return _hasDesk(company) ? _stateOf(_notices.onDeskOf(company)) : null;
  }

  /// The last one the [company] got in the whole game.
  NoticeState? latestNoticeOf(Company company) {
    _progress();
    return _stateOf(_notices.latestOf(company));
  }

  NoticeState? _stateOf(Notice? notice) => notice == null
      ? null
      : (notice: notice, since: _playClock.now - notice.receivedAt);

  /// What the running round offers as reasons for refusing a request.
  List<RefusalReason> get offeredRefusalReasons =>
      refusalReasonsOfRound(_roundNumber);

  /// The verdict "refuse" of the [company] on a request.
  void refuseRequest(Company company, String caseId, RefusalReason reason) {
    final now = _progress();
    final answered = company.counter.openCase(caseId);
    if (isPaused) throw const Refusal(ApiErrorCode.actionNotPossible);
    if (!offeredRefusalReasons.contains(reason)) {
      throw const Refusal(ApiErrorCode.invalidRequest);
    }
    final refused = RefusedRequest(answered: answered, reason: reason);
    company.lastActiveAt = now;
    company.counter.refuse(refused, now: now);
    scores.refused(company, refused);
  }

  /// Whether companies can look into a CSR without XCA in the running round.
  /// Before, reading it there is part of the lesson (Bildschirme §2.5).
  bool get showsCsrContent => _roundNumber >= 3;

  /// What the running round offers as reasons for rejecting.
  List<RejectionReason> get offeredReasons => reasonsOfRound(_roundNumber);

  /// Whether signatures are checked step by step in the running round.
  bool get checksByHand => config.handCheckRounds.contains(_roundNumber);

  /// The verdict of the [company] on a connection request.
  void judgeConnection(
    Company company,
    String caseId,
    Decision decision,
    RejectionReason? reason,
  ) {
    final now = _progress();
    final connection = company.gate.openCase(caseId);
    if (isPaused) throw const Refusal(ApiErrorCode.actionNotPossible);
    final reasonFits = switch (decision) {
      Decision.trust => reason == null,
      Decision.reject => offeredReasons.contains(reason),
    };
    if (!reasonFits) throw const Refusal(ApiErrorCode.invalidRequest);

    final verdict = GateVerdict(
      _assess(connection),
      decision: decision,
      reason: reason,
    );
    company.lastActiveAt = now;
    company.gate.judge(verdict, now: now);
    final source = connection.source;
    if (decision == Decision.reject && source is StudentSource) {
      _complaints.raise(
        source,
        rejectedBy: company,
        atGate: verdict.assessment,
        round: _roundNumber,
      );
    }
    scores.connectionJudged(company, verdict);
  }

  Assessment _assess(ConnectionCase connection) {
    final issuer = issuingCompany(connection.certificate, _register.snapshot);
    final listing = directory
        .where((listing) => listing.certificate == issuer?.caCertificate)
        .firstOrNull;
    return _assessWith(connection, listing?.revocationList);
  }

  Assessment _assessWith(ConnectionCase connection, PublishedList? list) =>
      Assessment.of(
        connection,
        directory: _register.snapshot,
        issuerList: list,
        now: clock.now(),
      );

  late final AttackExamples _examples = AttackExamples(
    authorities: authorities,
    names: _names,
    connections: _connections,
    neighbourLists: _register.neighbourLists,
    assess: _assessWith,
  );

  /// The attack as the projection explains it, disguised if it was in the round.
  Assessment exampleConnection(GateAttack attack) =>
      _examples.connection(attack, disguised: _disguised);

  /// The same for one at the counter.
  ScenarioRequest exampleRequest(CounterAttack attack) =>
      _examples.request(attack, disguised: _disguised);

  bool get _disguised => _roundDifficulty == Difficulty.hard;

  /// See [checkConnectionSignature].
  ({Uint8List signature, SignatureSteps steps}) checkSignature(
    Company company,
    String caseId, {
    required String certificate,
    required KeyOrigin keyOrigin,
    required String keyCertificate,
    required bool completed,
  }) {
    _progress();
    final connection = company.gate.openCase(caseId);
    if (isPaused) throw const Refusal(ApiErrorCode.actionNotPossible);
    return checkConnectionSignature(
      connection,
      certificate: certificate,
      keyOrigin: keyOrigin,
      keyCertificate: keyCertificate,
      directory: _register.snapshot,
      completed: completed,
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
      if (_settlement!.hasNextStep) GameAction.showNextStep,
      if (_settlement!.outageShown) GameAction.continueAfterOutage,
      if (!_settlement!.undecidedOutage && !_isLastRound)
        GameAction.startNextRound,
      GameAction.repeatRound,
      GameAction.endGame,
    ],
    GameState.ended => [],
  };

  bool get _isLastRound => _roundNumber >= config.roundCount;

  /// Lets the projection explain the [attack] with this catalog id.
  void featureAttack(String attack) {
    _progress();
    final settlement = _settlement;
    if (settlement == null) throw const Refusal(ApiErrorCode.actionNotPossible);
    settlement.featuredAttack = settlement.attacks
        .firstWhere(
          (group) => group.attack!.id == attack,
          orElse: () => throw const Refusal(ApiErrorCode.invalidRequest),
        )
        .attack;
  }

  /// Showing the next step names the [shownStep] it follows, so that asking
  /// twice skips none.
  void apply(GameAction action, {SettlementStep? shownStep}) {
    _progress();
    if (!possibleActions.contains(action)) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    switch (action) {
      case GameAction.openTutorial:
        _state = GameState.tutorial;
      case GameAction.skipTutorial || GameAction.prepareRounds:
        _state = GameState.ready;
      case GameAction.startRound:
        _startRound(repeated: false);
      case GameAction.repeatRound:
        if (_settlement!.undecidedOutage) {
          scores.trust.restore(_settlement!.round.trustBefore);
        }
        _startRound(repeated: true);
      case GameAction.startNextRound:
        _roundNumber++;
        _startRound(repeated: false);
      case GameAction.showNextStep:
        if (shownStep != _settlement!.step) {
          throw const Refusal(ApiErrorCode.actionNotPossible);
        }
        _settlement!.showNextStep();
      case GameAction.continueAfterOutage:
        scores.trust.continueAfterOutage();
        _settlement!.undecidedOutage = false;
      case GameAction.pauseRound:
        _playClock.pause();
      case GameAction.resumeRound:
        _playClock.resume();
      case GameAction.extendRound:
        _time.extend(config.extension);
      case GameAction.endRound:
        _endRound();
      case GameAction.endGame:
        _state = GameState.ended;
        _settlement = null;
        for (final company in companies) {
          company.counter.discardComplaints();
        }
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
      _time.end,
      ?_time.halftime,
      for (final company in companies) ...[
        ...company.counter.places.events,
        ...company.gate.places.events,
        if (_hasDesk(company)) ?_notices.nextFor(company, now: _playClock.now),
      ],
    ].reduce((a, b) => a < b ? a : b);
    final left = next - _playClock.now;
    return left.isNegative ? Duration.zero : left;
  }

  /// Returns the game time everything is now up to date with.
  Duration _progress() {
    final now = _playClock.now;
    if (_state != GameState.round) return now;
    if (_time.passHalftime(now)) _changed = true;
    final over = now >= _time.end;
    for (final company in companies) {
      // Cases that outlast the round are discarded, not expired.
      if (_expire(company, over ? _time.end : now)) _changed = true;
    }
    if (_playClock.paused) return now;
    if (over) {
      _endRound();
      _changed = true;
      return now;
    }
    for (final company in companies.where(_hasDesk)) {
      if (_notices.issue(company, now: now, roundEnd: _time.end)) {
        _changed = true;
      }
    }
    for (final company in companies.where(_hasDesk)) {
      final counterFilled = company.counter.fill(
        now,
        round: _roundNumber,
        difficulty: _roundDifficulty,
        otherNamespaces: () => [
          for (final listing in directory)
            if (listing.slug != company.slug) listing.namespace,
        ],
      );
      final gateFilled = _connections.fill(
        company,
        now,
        round: _roundNumber,
        difficulty: _roundDifficulty,
      );
      if (counterFilled || gateFilled) _changed = true;
    }
    return now;
  }

  /// Closes the cases of the [company] whose deadline has passed and books them
  /// in the order of their deadlines; says whether there were any.
  bool _expire(Company company, Duration now) {
    final expired = <PlacedCase>[
      ...company.counter.places.expire(now),
      ...company.gate.places.expire(now),
    ]..sort((a, b) => a.deadline!.compareTo(b.deadline!));
    for (final closed in expired) {
      switch (closed) {
        case CounterCase():
          scores.requestExpired(company, closed);
        case ConnectionCase():
          scores.connectionExpired(company, _assess(closed));
      }
    }
    return expired.isNotEmpty;
  }

  /// The places at the counter of the [company], or null if it has none to work
  /// at. No case shown has passed its deadline.
  List<SlotState>? deskOf(Company company) {
    final now = _progress();
    if (!_hasDesk(company)) return null;
    return company.counter.places.statesAt(now);
  }

  /// The same for the gate.
  List<GatePlaceState>? gateOf(Company company) {
    final now = _progress();
    if (!_hasDesk(company)) return null;
    return company.gate.places.statesAt(now);
  }

  /// The open complaints about certificates of the [company], the oldest first.
  List<Complaint> complaintsOf(Company company) {
    _progress();
    return company.counter.complaints;
  }

  /// See [Complaints.revoked].
  bool? complaintRevoked(Company company, Complaint complaint) =>
      _complaints.revoked(company, complaint, round: _roundNumber);

  /// Without having read the briefings nobody gets to work (Spielregeln §4.3).
  bool _hasDesk(Company company) =>
      _state == GameState.round &&
      company.operational &&
      company.briefedUpTo >= _roundNumber;

  /// How much of the round has passed since the last verdict of the [company],
  /// or since it got its desk; null while it has none.
  Duration? sinceLastVerdict(Company company) {
    final now = _progress();
    final last = company.lastActiveAt;
    return last == null || !_hasDesk(company) ? null : now - last;
  }

  GateState gateRecordOf(Company company) {
    _progress();
    final gate = company.gate;
    return (
      open: gate.places.open.length,
      expired: gate.places.expired,
      verdicts: gate.verdicts,
    );
  }

  CounterState counterRecordOf(Company company) {
    _progress();
    final counter = company.counter;
    return (
      open: counter.places.open.length,
      expired: counter.places.expired,
      issued: counter.issued,
      refused: counter.refused,
    );
  }

  void _startRound({required bool repeated}) {
    _state = GameState.round;
    _settlement = null;
    _roundDifficulty = _difficulty;
    _playClock.resume();
    _time = RoundTime(start: _playClock.now, length: config.roundDuration);
    scores.startRound(_roundNumber, repeated: repeated);
    if (showsRevocationLists) _register.neighbourLists.open();
    _notices.startRound(_roundNumber, now: _playClock.now);
    for (final company in companies) {
      company.counter.enterRound(_roundNumber);
      _reviewComplaints(company);
      _noteDesk(company);
    }
  }

  void _endRound() {
    _state = GameState.settlement;
    // What outlasts the round keeps its time until the next one.
    _playClock.pause(notAfter: _time.end);
    _notices.endRound();
    for (final company in companies) {
      company.counter.places.clear();
      company.gate.clear();
      company.lastActiveAt = null;
      _notices.of(company).forEach(scores.noticeAtRoundEnd);
    }
    final round = scores.endRound();
    for (final event in round.events) {
      final connection = switch (event) {
        ConnectionJudged(:final verdict) => verdict.connection,
        ConnectionExpired(:final assessment) => assessment.connection,
        _ => null,
      };
      if (connection?.source case StudentSource(:final certificate)) {
        certificate.explained = true;
      }
    }
    _settlement = Settlement(round, isLastRound: _isLastRound);
  }
}

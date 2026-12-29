import 'dart:math';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart'
    hide ConnectionCase, SignatureSteps;

import '../catalog/rejection_reasons.dart';
import '../pki/pki.dart';
import '../scenario/customer.dart';
import 'authorities.dart';
import 'ca_request.dart';
import 'company.dart';
import 'company_name.dart';
import 'connection_supply.dart';
import 'counter.dart';
import 'directory.dart';
import 'effective_defects.dart';
import 'gate.dart';
import 'gate_judgement.dart';
import 'game_config.dart';
import 'hex.dart';
import 'intake_check.dart';
import 'key_source.dart';
import 'namespace.dart';
import 'places.dart';
import 'play_clock.dart';
import 'refusal.dart';

export 'authorities.dart';
export 'company.dart';
export 'counter.dart' show Complaint, CounterCase, IssuedCertificate;
export 'directory.dart';
export 'effective_defects.dart';
export 'gate.dart'
    show
        AttackSource,
        CheckedSignature,
        ConnectionCase,
        GateSource,
        GateVerdict,
        NeighbourSource,
        StudentSource;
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

/// A place at one moment; [remaining] belongs to [open].
typedef PlaceState<C, T> = ({C? open, Duration? remaining, T? lastClosed});

/// A place at the counter.
typedef SlotState = PlaceState<CounterCase, ClosedCase>;

/// What happened at a company's gate in the whole game.
typedef GateState = ({int open, int expired, List<GateVerdict> verdicts});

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
  }) : _playClock = PlayClock(clock) {
    _connections = ConnectionSupply(
      clock: clock,
      random: random,
      authorities: authorities,
      config: config,
      companies: () => _companies,
      directory: () => directory,
    );
  }

  final Clock clock;
  final Random random;
  final Authorities authorities;
  final KeySource keys;
  final GameConfig config;

  /// Its time is what rounds and cases are measured in.
  final PlayClock _playClock;

  /// What the gates show.
  late final ConnectionSupply _connections;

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
      gate: Gate(config: config, random: random, keys: keys),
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
    if (isPaused) throw const Refusal(ApiErrorCode.actionNotPossible);
    final issued = _checked(
      company,
      answered,
      intakeCheck(file, answered.request.csr),
    );
    if (complaint == null) {
      company.counter.issue(issued, now: now);
    } else {
      final defects = effectiveDefects(issued.defects, _roundNumber);
      if (defects.isNotEmpty) {
        complaint.retry = (attempt: issued, defects: defects);
        return;
      }
      company.counter.resolve(complaint, issued);
    }
    _connections.uploaded(company, issued);
  }

  /// The silent check of a certificate for the request of a case.
  IssuedCertificate _checked(
    Company company,
    CounterCase answered,
    Certificate certificate,
  ) {
    final request = answered.request;
    final listings = directory;
    final snapshot = _snapshot(listings);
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
    return IssuedCertificate(
      round: _roundNumber,
      answered: answered,
      certificate: certificate,
      defects: defects,
      signer: listings
          .where((listing) => listing.certificate == signedBy)
          .firstOrNull,
    );
  }

  DirectorySnapshot _snapshot(List<DirectoryListing> listings) =>
      DirectorySnapshot(
        root: rootCertificate,
        companies: [
          for (final listing in listings)
            DirectoryCompany(
              caCertificate: listing.certificate,
              namespace: listing.namespace,
            ),
        ],
      );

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

    final verdict = judgeVerdict(
      connection,
      decision: decision,
      reason: reason,
      directory: _snapshot(directory),
      now: clock.now(),
    );
    company.gate.judge(verdict, now: now);
    final source = connection.source;
    if (decision == Decision.reject && source is StudentSource) {
      _complain(company, source, verdict.effectiveDefects);
    }
  }

  /// A rightly rejected certificate goes back to its issuer, once.
  void _complain(Company rejecting, StudentSource source, List<Defect> atGate) {
    final certificate = source.certificate;
    if (certificate.complaint != null) return;
    final defects = complaintDefects(
      atGate: atGate,
      atCounter: certificate.defects,
      round: _roundNumber,
    );
    if (defects.isEmpty) return;
    source.issuer.counter.complain(
      Complaint(
        id: newCaseId(random),
        rejectedBy: rejecting.name,
        rejected: certificate,
        defects: defects,
      ),
    );
  }

  /// Checks the signature of the certificate of a connection with this
  /// fingerprint, with the key of another one; fingerprints are written as
  /// [hexWithColons] does. A [completed] check is kept with the case.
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
    Certificate find(Iterable<Certificate> among, String fingerprint) =>
        among.firstWhere(
          (c) => hexWithColons(c.fingerprint) == fingerprint,
          orElse: () => throw const Refusal(ApiErrorCode.invalidRequest),
        );
    final checked = find(connection.chain, certificate);
    final keyCert = find(switch (keyOrigin) {
      KeyOrigin.directory => [
        rootCertificate,
        for (final listing in directory) listing.certificate,
      ],
      KeyOrigin.sentAlong => connection.chain.where((c) => c != checked),
      KeyOrigin.itself => [checked],
    }, keyCertificate);
    final steps = signatureSteps(checked, keyCert);
    if (completed) {
      connection.addCheck((
        certificate: checked,
        keyOrigin: keyOrigin,
        keyCertificate: keyCert,
        matches: steps.matches,
      ));
    }
    return (signature: checked.signature, steps: steps);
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
      for (final company in _companies) ...[
        ...company.counter.places.events,
        ...company.gate.places.events,
      ],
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
      final until = over ? _roundEndsAt : now;
      if (company.counter.places.expire(until)) _changed = true;
      if (company.gate.places.expire(until)) _changed = true;
    }
    if (_playClock.paused) return now;
    if (over) {
      _endRound();
      _changed = true;
      return now;
    }
    for (final company in _companies.where((company) => company.operational)) {
      if (company.counter.fill(now, round: _roundNumber)) _changed = true;
      if (_connections.fill(company, now, round: _roundNumber)) {
        _changed = true;
      }
    }
    return now;
  }

  /// The places at the counter of the [company], or null if it has none to work
  /// at. No case shown has passed its deadline.
  List<SlotState>? deskOf(Company company) {
    final now = _progress();
    if (!_hasDesk(company)) return null;
    return _states(company.counter.places, now);
  }

  /// The same for the gate.
  List<PlaceState<ConnectionCase, ClosedConnection>>? gateOf(Company company) {
    final now = _progress();
    if (!_hasDesk(company)) return null;
    return _states(company.gate.places, now);
  }

  /// The open complaints about certificates of the [company], the oldest first.
  List<Complaint> complaintsOf(Company company) {
    _progress();
    return company.counter.complaints;
  }

  bool _hasDesk(Company company) =>
      _state == GameState.round && company.operational;

  List<PlaceState<C, T>> _states<C extends TimedCase, T>(
    Places<C, T> places,
    Duration now,
  ) => [
    for (final place in places.all)
      (
        open: place.open,
        remaining: switch (place.open) {
          final open? => open.deadline - now,
          null => null,
        },
        lastClosed: place.lastClosed,
      ),
  ];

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
      company.gate.clear();
    }
  }
}

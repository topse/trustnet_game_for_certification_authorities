import 'dart:math';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../pki/pki.dart';
import 'authorities.dart';
import 'ca_request.dart';
import 'company.dart';
import 'company_name.dart';
import 'directory.dart';
import 'game_config.dart';
import 'hex.dart';
import 'namespace.dart';
import 'refusal.dart';

export 'authorities.dart';
export 'company.dart';
export 'directory.dart';
export 'game_config.dart';
export 'hex.dart';
export 'refusal.dart';

/// Game_Design §7, in the order of the rounds.
const _roundTopics = [
  'Kette und Vertrauensanker',
  'Verwendungszweck und CA-Recht',
  'Namen',
  'Sperrung',
];

/// One game from the lobby to the final standings (Spielregeln §1).
class Game {
  Game({
    required this.clock,
    required this.random,
    required this.authorities,
    this.config = const GameConfig(),
  });

  final Clock clock;
  final Random random;
  final Authorities authorities;
  final GameConfig config;

  GameState _state = GameState.lobby;

  int _roundNumber = 1;

  /// When the running round ends; null while it is paused.
  DateTime? _endsAt;

  /// The time left of a paused round.
  Duration _timeLeftInPause = Duration.zero;

  bool get _paused => _endsAt == null;

  /// Time left of the running or paused round, null outside a round.
  Duration? get remaining {
    if (_state != GameState.round) return null;
    if (_paused) return _timeLeftInPause;
    final left = _endsAt!.difference(clock.now());
    return left.isNegative ? Duration.zero : left;
  }

  bool get isPaused => _state == GameState.round && _paused;

  /// Whether a round is on, paused or not. Asking changes nothing: ending a
  /// round whose time is up is [endRoundIfTimeUp], which the caller has to
  /// announce.
  bool get _inRound =>
      _state == GameState.round && (_paused || remaining != Duration.zero);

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
    final company = Company(name: name, slug: slug, joinCode: _newJoinCode());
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

  /// The actions the state allows, in the order of the console's buttons.
  List<GameAction> get possibleActions => switch (_state) {
    GameState.lobby => [GameAction.openTutorial, GameAction.skipTutorial],
    GameState.tutorial => [GameAction.prepareRounds],
    GameState.ready => [GameAction.startRound],
    GameState.round => [
      _paused ? GameAction.resumeRound : GameAction.pauseRound,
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
    endRoundIfTimeUp();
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
        _timeLeftInPause = remaining!;
        _endsAt = null;
      case GameAction.resumeRound:
        _endsAt = clock.now().add(_timeLeftInPause);
      case GameAction.extendRound:
        if (_paused) {
          _timeLeftInPause += config.extension;
        } else {
          _endsAt = _endsAt!.add(config.extension);
        }
      case GameAction.endRound:
        _state = GameState.settlement;
      case GameAction.endGame:
        _state = GameState.ended;
    }
  }

  /// Ends the running round once its time has run out; says whether it did.
  bool endRoundIfTimeUp() {
    if (remaining != Duration.zero || _paused) return false;
    _state = GameState.settlement;
    return true;
  }

  void _startRound() {
    _state = GameState.round;
    _endsAt = clock.now().add(config.roundDuration);
  }
}

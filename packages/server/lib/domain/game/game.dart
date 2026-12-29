import 'dart:math';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'company.dart';
import 'company_name.dart';
import 'game_config.dart';
import 'refusal.dart';

export 'company.dart';
export 'game_config.dart';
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
    this.config = const GameConfig(),
  });

  final Clock clock;
  final Random random;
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

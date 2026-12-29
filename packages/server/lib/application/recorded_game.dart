import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../domain/game/game.dart' hide ConnectionCase;
import '../domain/pki/pki.dart' show sha256;
import '../domain/sidetasks/side_task_type.dart';
import 'config_json.dart';
import 'game_journal.dart';
import 'restoration.dart';
import 'step_inputs.dart';

/// Rises when stored steps can no longer be read or mean something else.
const _format = 1;

/// How many steps a replay takes before it lets others have their turn.
const _replayedAtOnce = 50;

/// The kinds of steps. Their names are stored.
enum GameChange {
  /// Nothing but time has passed, or a key has arrived.
  time,
  found,
  join,
  leave,
  submitCaRequest,
  confirmCaImport,
  submitTutorialStep,
  useStation,
  issueCertificate,
  publishRevocationList,
  refuseRequest,
  judgeConnection,
  buyHint,
  chooseInSideTask,
  submitSideTask,
  dismissSideTask,
  confirmBriefings,
  closeBriefing,

  /// Only a finished one: it is kept with the case.
  checkSignature,
  act,
  selectAttack,
  changeSettings,
  resetOnboarding,
  holdCompany,
}

/// What a game needs from outside.
class GameSurroundings {
  const GameSurroundings({
    required this.clock,
    required this.random,
    required this.authorities,
    required this.keys,
    required this.sideTaskTypes,
    required this.sideTaskDraws,
    required this.journal,
    required this.config,
  });

  final Clock clock;

  /// Must not be predictable: seeds and tokens come from it.
  final Random random;
  final Authorities authorities;
  final KeySource keys;
  final List<SideTaskType> sideTaskTypes;
  final SideTaskDraws sideTaskDraws;
  final GameJournal journal;

  /// Counts for the games that begin from now on.
  final GameConfig config;
}

/// What became of a step.
class StepOutcome {
  StepOutcome._({required this.changed, this._result, this._failure});

  /// Whether some view may be different now.
  final bool changed;

  final Object? _result;
  final ({Object error, StackTrace stackTrace})? _failure;

  bool get _refused => _failure?.error is Refusal;

  /// Whether the server has made a mistake.
  bool get _failed => _failure != null && !_refused;

  /// Throws what the game has thrown, in most cases a [Refusal].
  T value<T>() {
    if (_failure case (:final error, :final stackTrace)) {
      Error.throwWithStackTrace(error, stackTrace);
    }
    return _result as T;
  }
}

/// The running game, the devices signed in to its companies, and the only way
/// to change them: in steps that go into the journal, so that the game can be
/// restored from there (docs/adr/0001). Between two steps the time of the
/// game stands still, and reading it changes nothing.
class RecordedGame {
  /// Begins a new game.
  RecordedGame(this._surroundings) {
    _begin(replace: false);
  }

  RecordedGame._restored(this._surroundings, this._run)
    : _last = _run.inputs.at;

  /// Continues the [stored] game, paused if a round was running: the time since
  /// its last step has cost nobody anything. If that is impossible, a new game
  /// begins, and the stored one stays where it is; see [GameJournal.begin].
  static Future<(RecordedGame, Restoration)> restore(
    StoredGame stored,
    GameSurroundings surroundings, {
    void Function(int done, int total)? onProgress,
  }) async {
    final StoredGame(:header, :steps, :readable) = stored;
    (RecordedGame, Restoration) instead(RestorationFailed why) =>
        (RecordedGame(surroundings), why);

    final start = readable ? _GameStart.tryParse(header) : null;
    if (start == null) return instead(RestorationFailed.unreadable);
    if (start.authorities != _fingerprintOf(surroundings.authorities)) {
      return instead(RestorationFailed.otherAuthorities);
    }
    final run = _Run(surroundings, start);
    for (final (index, step) in steps.indexed) {
      if (!run.replay(step)) {
        return instead(RestorationFailed.atStep(index + 1, steps.length));
      }
      if ((index + 1) % _replayedAtOnce == 0) {
        onProgress?.call(index + 1, steps.length);
        await Future<void>.delayed(Duration.zero);
      }
    }

    final restored = RecordedGame._restored(surroundings, run);
    final status = run.game.status;
    if (status.state == GameState.round && !status.round!.paused) {
      restored._runAt(run.inputs.at, GameChange.act, {
        'request': const GameActionRequest(GameAction.pauseRound).toMap(),
      });
    }
    return (
      restored,
      GameRestored(
        companies: run.game.companies.length,
        status: run.game.status,
        otherConfig: !sameConfig(start.config, surroundings.config),
      ),
    );
  }

  final GameSurroundings _surroundings;
  late _Run _run;

  /// The time of the last step.
  DateTime _last = DateTime.utc(0);

  /// How far the time of the game is ahead of the clock.
  Duration _ahead = Duration.zero;

  Game get game => _run.game;

  /// The company the device with this [token] is signed in to.
  Company? companyOf(String? token) => _run.devices[token];

  int deviceCount(Company company) =>
      _run.devices.values.where((other) => other == company).length;

  /// Begins a new game in place of this one. Its companies are gone, the
  /// settings stay.
  void startNew() => _begin(replace: true);

  void _begin({required bool replace}) {
    final now = _now();
    final config = _surroundings.config;
    final start = _GameStart(
      at: now,
      seed: _newSeed(),
      authorities: _fingerprintOf(_surroundings.authorities),
      config: config,
      settings: replace ? _settingsFor(config) : config.settings,
    );
    _run = _Run(_surroundings, start);
    _surroundings.journal.begin(start.header, replace: replace);
  }

  /// What the facilitator has set stays, but a number that has changed in the
  /// configuration goes before.
  GameSettings _settingsFor(GameConfig config) {
    final (kept, before, now) = (
      game.settings,
      game.config.settings,
      config.settings,
    );
    return kept.copyWith(
      roundMinutes: now.roundMinutes == before.roundMinutes
          ? kept.roundMinutes
          : now.roundMinutes,
      sideTasks: now.sideTasks == before.sideTasks
          ? kept.sideTasks
          : now.sideTasks,
    );
  }

  /// Does what is due by now and then the [change] with its [arguments], which
  /// have to be JSON.
  StepOutcome run(
    GameChange change, [
    Map<String, Object?> arguments = const {},
  ]) => _runAt(_now(), change, arguments);

  StepOutcome _runAt(
    DateTime at,
    GameChange change,
    Map<String, Object?> arguments,
  ) {
    final (outcome, step) = _run.perform(
      at,
      _newSeed(),
      change,
      jsonEncode(arguments),
    );
    if (step != null) _surroundings.journal.append(step);
    return outcome;
  }

  /// The time of the clock, but never before that of the last step: if the
  /// clock is set back, the game goes on from where it was.
  DateTime _now() {
    final read = _surroundings.clock.now().toUtc().add(_ahead);
    if (read.isBefore(_last)) {
      _ahead += _last.difference(read);
    } else {
      _last = read;
    }
    return _last;
  }

  Uint8List _newSeed() => Uint8List.fromList([
    for (var i = 0; i < 32; i++) _surroundings.random.nextInt(256),
  ]);
}

/// Tells the authorities of one data file from those of another.
String _fingerprintOf(Authorities authorities) {
  final sample = authorities.sampleChain;
  final all = BytesBuilder();
  for (final authority in [
    authorities.root,
    for (final slug in authorities.neighbours.keys.toList()..sort())
      authorities.neighbours[slug]!,
    authorities.foreignRoot,
    authorities.foreignCa,
    sample.root,
    sample.ca,
    sample.server,
  ]) {
    all.add(authority.certificate.fingerprint);
  }
  return base64.encode(sha256(all.takeBytes()));
}

/// What a game begins with. Its JSON is the header of the journal.
class _GameStart {
  _GameStart({
    required this.at,
    required this.seed,
    required this.authorities,
    required this.config,
    required this.settings,
  });

  /// Null if the [header] is damaged or from another version of the program.
  static _GameStart? tryParse(String header) {
    try {
      final map = jsonDecode(header) as Map<String, Object?>;
      if (map['format'] != _format) return null;
      return _GameStart(
        at: DateTime.fromMicrosecondsSinceEpoch(map['at'] as int, isUtc: true),
        seed: base64.decode(map['seed'] as String),
        authorities: map['authorities'] as String,
        config: configFromMap(map['config'] as Map<String, Object?>),
        settings: GameSettingsMapper.fromMap(
          map['settings'] as Map<String, dynamic>,
        ),
      );
      // Whatever is wrong with it, it can't be used; the caller says so.
    } on Object {
      return null;
    }
  }

  final DateTime at;
  final Uint8List seed;
  final String authorities;
  final GameConfig config;
  final GameSettings settings;

  late final String header = jsonEncode({
    'format': _format,
    'at': at.microsecondsSinceEpoch,
    'seed': base64.encode(seed),
    'authorities': authorities,
    'config': configToMap(config),
    'settings': settings.toMap(),
  });
}

/// One game from its start on, played or replayed.
class _Run {
  _Run(GameSurroundings surroundings, _GameStart start)
    : inputs = StepInputs(
        keys: surroundings.keys,
        draws: surroundings.sideTaskDraws,
        authorities: surroundings.authorities,
      ) {
    inputs.open(start.at, start.seed);
    game = Game(
      clock: inputs.clock,
      random: inputs.random,
      authorities: inputs.authorities,
      keys: inputs.keys,
      sideTaskTypes: surroundings.sideTaskTypes,
      sideTaskDraws: inputs.draws,
      config: start.config,
      settings: start.settings,
    );
    inputs.close();
    _check = _hash([start.header]);
  }

  final StepInputs inputs;
  late final Game game;

  /// The devices signed in, by their tokens.
  final Map<String, Company> devices = {};

  /// That of the last step stored. Each contains the one before, so that a
  /// step that is missing or damaged shows.
  late String _check;

  /// Performs a step that has not been before. It comes with what has to be
  /// stored of it, if anything.
  (StepOutcome, GameStep?) perform(
    DateTime at,
    Uint8List seed,
    GameChange change,
    String arguments,
  ) {
    inputs.open(at, seed);
    final outcome = _perform(change, arguments);
    // A refusal leaves the game as it is, so only time has passed. What has been
    // refused must not get into the file: it may be a private key or a whole
    // XCA database.
    final kind = outcome._refused ? GameChange.time : change;
    final stored =
        kind != GameChange.time ||
        outcome.changed ||
        inputs.used ||
        outcome._failed;
    if (!stored) return (outcome, null);
    final keptArguments = outcome._refused ? '{}' : arguments;
    return (
      outcome,
      GameStep(
        at: at,
        seed: seed,
        kind: kind.name,
        arguments: keptArguments,
        inputs: inputs.recorded,
        check: _check = _checkOf(
          at,
          seed,
          kind.name,
          keptArguments,
          failed: outcome._failed,
        ),
      ),
    );
  }

  /// Performs a stored step again; says whether it has led to the same.
  bool replay(GameStep step) {
    final GameStep(:at, :seed, :kind, :arguments) = step;
    final change = GameChange.values.asNameMap()[kind];
    if (change == null) return false;
    try {
      inputs.open(at, seed, recorded: step.inputs);
      // Whatever is wrong with them, they can't be used.
    } on Object {
      return false;
    }
    final outcome = _perform(change, arguments);
    _check = _checkOf(at, seed, kind, arguments, failed: outcome._failed);
    return !outcome._refused && _check == step.check;
  }

  StepOutcome _perform(GameChange change, String arguments) {
    var changed = false;
    try {
      changed = game.advance();
      Object? result;
      ({Object error, StackTrace stackTrace})? refusal;
      try {
        result = _apply(change, _Arguments(arguments));
      } on Refusal catch (error, stackTrace) {
        refusal = (error: error, stackTrace: stackTrace);
      }
      changed = game.advance() || changed;
      return StepOutcome._(
        changed: changed || change != GameChange.time && refusal == null,
        result: result,
        failure: refusal,
      );
      // The game may have changed before it failed, so that a failure belongs
      // to its history like everything else.
    } on Object catch (error, stackTrace) {
      return StepOutcome._(
        changed: changed,
        failure: (error: error, stackTrace: stackTrace),
      );
    } finally {
      inputs.close();
    }
  }

  Object? _apply(GameChange change, _Arguments arguments) {
    Company company() => _withSlug(arguments.text('company'));
    switch (change) {
      case GameChange.time:
        break;
      case GameChange.found:
        return _signIn(game.found(arguments.text('name')));
      case GameChange.join:
        return _signIn(_withSlug(arguments.text('company')));
      case GameChange.leave:
        final left = devices.remove(arguments.text('token'))!;
        if (!devices.containsValue(left)) game.abandon(left);
      case GameChange.submitCaRequest:
        game.submitCaRequest(company(), arguments.file);
      case GameChange.confirmCaImport:
        game.confirmCaImport(company(), arguments.text('fingerprint'));
      case GameChange.submitTutorialStep:
        return game.submitTutorialStep(
          company(),
          arguments.choice('step', TutorialStep.values),
          arguments.fileOrNull,
        );
      case GameChange.useStation:
        final StationRequest(:station, :stage, :action, :answer) =
            StationRequestMapper.fromMap(arguments.request);
        switch ((action, answer)) {
          case (final action?, null):
            game.actAtStation(company(), station, action, stage: stage);
          case (null, final answer?):
            game.answerAtStation(company(), station, answer, stage: stage);
          case _:
            throw const Refusal(ApiErrorCode.invalidRequest);
        }
      case GameChange.issueCertificate:
        game.issueCertificate(
          company(),
          arguments.text('caseId'),
          arguments.file,
        );
      case GameChange.publishRevocationList:
        game.publishRevocationList(company(), arguments.file);
      case GameChange.refuseRequest:
        final RefuseRequestRequest(:caseId, :reason) =
            RefuseRequestRequestMapper.fromMap(arguments.request);
        game.refuseRequest(company(), caseId, reason);
      case GameChange.judgeConnection:
        final GateVerdictRequest(:caseId, :decision, :reason) =
            GateVerdictRequestMapper.fromMap(arguments.request);
        game.judgeConnection(company(), caseId, decision, reason);
      case GameChange.buyHint:
        final BuyHintRequest(:caseId, :level) = BuyHintRequestMapper.fromMap(
          arguments.request,
        );
        game.buyHint(company(), caseId, level);
      case GameChange.chooseInSideTask:
        final SideTaskChoiceRequest(:id, :row, :choice) =
            SideTaskChoiceRequestMapper.fromMap(arguments.request);
        game.chooseInSideTask(company(), id, row, choice);
      case GameChange.submitSideTask:
        final SubmitSideTaskRequest(:id, :answer) =
            SubmitSideTaskRequestMapper.fromMap(arguments.request);
        game.submitSideTask(company(), id, answer);
      case GameChange.dismissSideTask:
        game.dismissSideTask(company(), arguments.text('id'));
      case GameChange.confirmBriefings:
        game.confirmBriefings(company(), arguments.number('round'));
      case GameChange.closeBriefing:
        game.closeBriefing(company(), arguments.text('caseId'));
      case GameChange.checkSignature:
        final request = SignatureCheckRequestMapper.fromMap(arguments.request);
        game.checkSignature(
          company(),
          request.caseId,
          certificate: request.certificate,
          keyOrigin: request.keyOrigin,
          keyCertificate: request.keyCertificate,
          completed: true,
        );
      case GameChange.act:
        final GameActionRequest(:action, :shownStep, :round) =
            GameActionRequestMapper.fromMap(arguments.request);
        game.apply(action, shownStep: shownStep, round: round);
      case GameChange.selectAttack:
        game.featureAttack(arguments.text('attack'));
      case GameChange.changeSettings:
        game.changeSettings(GameSettingsMapper.fromMap(arguments.request));
      case GameChange.resetOnboarding:
        game.resetOnboarding(arguments.text('company'));
      case GameChange.holdCompany:
        game.holdCompany(
          arguments.text('company'),
          held: arguments.flag('held'),
        );
    }
    return null;
  }

  Company _withSlug(String slug) =>
      game.companies.firstWhere((company) => company.slug == slug);

  /// Returns the token of the new device.
  String _signIn(Company company) {
    final token = newToken(inputs.random);
    devices[token] = company;
    return token;
  }

  String _checkOf(
    DateTime at,
    Uint8List seed,
    String kind,
    String arguments, {
    required bool failed,
  }) {
    final scores = game.scores;
    final events = scores.rounds.lastOrNull?.events ?? const [];
    return _hash([
      _check,
      at.microsecondsSinceEpoch,
      base64.encode(seed),
      kind,
      arguments,
      failed,
      inputs.recorded,
      inputs.usage,
      game.status.state.name,
      game.companies.length,
      events.length,
      events.fold<int>(0, (sum, event) => sum + event.points),
      scores.trust.now,
    ]);
  }
}

String _hash(List<Object> parts) =>
    base64.encode(sha256(utf8.encode(parts.join('\n'))).sublist(0, 12));

/// What only somebody who has been given it can know.
String newToken(Random random) =>
    base64Url.encode(List.generate(32, (_) => random.nextInt(256)));

/// The arguments of a step.
class _Arguments {
  _Arguments(String json) : _map = jsonDecode(json) as Map<String, dynamic>;

  final Map<String, dynamic> _map;

  String text(String name) => _map[name] as String;
  int number(String name) => _map[name] as int;
  bool flag(String name) => _map[name] as bool;
  T choice<T extends Enum>(String name, List<T> values) =>
      values.byName(text(name));

  List<int>? get fileOrNull => switch (_map['content']) {
    null => null,
    final content => base64.decode(content as String),
  };
  List<int> get file => fileOrNull!;

  /// One of the interface's data types.
  Map<String, dynamic> get request => _map['request'] as Map<String, dynamic>;
}

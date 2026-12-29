import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show ApiErrorCode, SideTaskKind, SideTaskState;

import '../pki/pki.dart';
import '../sidetasks/side_task_type.dart';
import 'company.dart';
import 'game_config.dart';
import 'places.dart';
import 'refusal.dart';
import 'side_task_draws.dart';
import 'signature_check.dart';

/// The side task of one company in one round. All its devices work on the same
/// answer. All times are by the clock of the company.
class SideTask {
  SideTask._({
    required this.id,
    required this.type,
    required this.instance,
    required this.deadline,
    required this.reward,
  }) : _answer = [...instance.start];

  /// Random; nothing can be read from it.
  final String id;
  final SideTaskType type;
  final SideTaskInstance instance;
  final Duration deadline;

  /// The points for solving it.
  final int reward;

  final List<int?> _answer;
  List<int?> get answer => List.unmodifiable(_answer);

  SideTaskState _state = SideTaskState.open;
  SideTaskState get state => _state;

  bool get open => _state == SideTaskState.open;

  /// What it has brought.
  int get points => _state == SideTaskState.solved ? reward : 0;

  List<ChainLink>? _chain;

  /// For a chain puzzle that is closed: the way the certificate leads.
  List<ChainLink>? get chain => _chain;
}

/// The side tasks of one game: which kind a round has, when they come and what
/// the companies do with them (Spielregeln §14).
class SideTasks {
  SideTasks({
    required this.types,
    required this.draws,
    required this.random,
    required this.rules,
    required this.pointsWhenSolved,
    required this.build,
    required this.trace,
  });

  final List<SideTaskType> types;
  final SideTaskDraws draws;
  final Random random;
  final SideTaskRules rules;
  final int pointsWhenSolved;

  final SideTaskInstance Function(SideTaskType type, Company company) build;

  /// The chain of a certificate in the directory.
  final List<ChainLink> Function(Certificate certificate) trace;

  /// The kinds this game has had.
  final _drawn = <SideTaskKind>{};

  SideTaskType? _current;

  /// The one drawn for the round started last; null if there is none.
  SideTaskType? get current => _current;

  /// In game time.
  Duration _roundStart = Duration.zero;
  late TimeWindow _window;

  /// When it comes, in game time: for a company that is held then, as soon as it
  /// goes on.
  final _due = <Company, Duration>{};

  /// Of this round.
  final _tasks = <Company, SideTask>{};

  /// How many companies have solved that of this round.
  int get solved =>
      _tasks.values.where((task) => task.state == SideTaskState.solved).length;

  /// That of the [company] in this round, whatever has become of it.
  SideTask? of(Company company) => _tasks[company];

  /// [now] is game time. Without [wanted] the round has no side task.
  void startRound(
    int round, {
    required Duration now,
    required Duration length,
    required bool wanted,
  }) {
    _roundStart = now;
    _window = rules.window(length);
    _due.clear();
    _tasks.clear();
    final drawn = _current = wanted ? _draw(round) : null;
    if (drawn == null) return;
    _drawn.add(drawn.kind);
    draws.add(drawn.kind);
  }

  /// Those made for the topic of the [round] go first, among them the ones
  /// drawn least in all games.
  SideTaskType? _draw(int round) {
    final drawable = [
      for (final type in types)
        if (type.minRound <= round && !_drawn.contains(type.kind)) type,
    ];
    if (drawable.isEmpty) return null;
    final fitting = drawable.where((type) => type.minRound == round).toList();
    final eligible = fitting.isEmpty ? drawable : fitting;
    final least = eligible.map((type) => draws.countOf(type.kind)).reduce(min);
    final rarest = [
      for (final type in eligible)
        if (draws.countOf(type.kind) == least) type,
    ];
    return rarest[random.nextInt(rarest.length)];
  }

  Duration _dueFor(Company company) =>
      _due.putIfAbsent(company, () => _roundStart + _window.draw(random));

  /// When something happens to that of the [company] by itself, by its clock.
  Duration? nextFor(Company company) => switch (_tasks[company]) {
    null => _current == null ? null : company.clock.at(_dueFor(company)),
    final task => task.open ? task.deadline : null,
  };

  /// Gives the [company] its side task as soon as it is due; null if there is
  /// no new one. [now] is game time.
  SideTask? appear(Company company, {required Duration now}) {
    final type = _current;
    if (type == null || _tasks.containsKey(company) || now < _dueFor(company)) {
      return null;
    }
    return _tasks[company] = SideTask._(
      id: newCaseId(random),
      type: type,
      instance: build(type, company),
      deadline: company.clock.at(now) + rules.deadline,
      reward: pointsWhenSolved,
    );
  }

  /// Says whether time was up for the [company].
  bool expire(Company company, {required Duration now}) {
    final task = _tasks[company];
    if (task == null || !task.open || now < task.deadline) return false;
    _close(task, SideTaskState.notWorked);
    return true;
  }

  /// What is still open has not been worked on.
  void endRound() {
    for (final task in _tasks.values) {
      if (task.open) _close(task, SideTaskState.notWorked);
    }
  }

  SideTask openTask(Company company, String id) {
    final task = _tasks[company];
    if (task == null || !task.open || task.id != id) {
      throw const Refusal(ApiErrorCode.caseClosed);
    }
    return task;
  }

  /// Enters the [choice] for a [row] into the answer; null takes it back.
  void choose(SideTask task, int row, int? choice) {
    final fits =
        row >= 0 &&
        row < task._answer.length &&
        (choice == null || choice >= 0 && choice < task.instance.choices);
    if (!fits) throw const Refusal(ApiErrorCode.invalidRequest);
    task._answer[row] = choice;
  }

  /// Hands in the [answer], which has to be the complete one of the company.
  void submit(SideTask task, List<int?> answer) {
    if (answer.contains(null) || !_equal(answer, task._answer)) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    final solved = task.instance.solvedBy(answer);
    _close(task, solved ? SideTaskState.solved : SideTaskState.notSolved);
  }

  void dismiss(SideTask task) => _close(task, SideTaskState.notWorked);

  /// Whether the signature of a [certificate] on the board matches the key of
  /// another one there; both are given by their fingerprints.
  bool checkSignature(
    SideTask task, {
    required String certificate,
    required String keyCertificate,
  }) {
    final board = task.instance.board;
    if (board is! ChainCards) throw const Refusal(ApiErrorCode.invalidRequest);
    final onBoard = [board.certificate, ...board.cards];
    return verifySignature(
      certificateWith(certificate, among: onBoard),
      certificateWith(keyCertificate, among: onBoard).publicKey,
    );
  }

  void _close(SideTask task, SideTaskState state) {
    task._state = state;
    if (task.instance.board case ChainCards(:final certificate)) {
      task._chain = trace(certificate);
    }
  }
}

bool _equal(List<int?> a, List<int?> b) =>
    a.length == b.length && a.indexed.every((entry) => b[entry.$1] == entry.$2);

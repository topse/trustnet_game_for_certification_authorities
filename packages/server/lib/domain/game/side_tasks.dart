import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show ApiErrorCode, SideTaskKind, SideTaskMode, SideTaskState;

import '../pki/pki.dart';
import '../sidetasks/break_in.dart';
import '../sidetasks/side_task_type.dart';
import 'company.dart';
import 'game_config.dart';
import 'hex.dart';
import 'pairings.dart';
import 'places.dart';
import 'refusal.dart';
import 'side_task.dart';
import 'side_task_draws.dart';
import 'signature_check.dart';

/// The side tasks of one game: which kind a round has, when they come, who
/// plays against whom and what the companies do with them (Spielregeln §14).
class SideTasks {
  SideTasks({
    required this.types,
    required this.draws,
    required this.random,
    required this.rules,
    required this.pointsWhenSolved,
    required this.pointsForDuel,
    required this.context,
    required this.directory,
    required this.onSolved,
    required this.onDuelWon,
  });

  final List<SideTaskType> types;
  final SideTaskDraws draws;
  final Random random;
  final SideTaskRules rules;
  final int pointsWhenSolved;
  final int pointsForDuel;

  /// What one for the company is built from.
  final SideTaskContext Function(Company company) context;

  /// As it is now.
  final DirectorySnapshot Function() directory;

  /// They are told at once, the winner of a duel after it has solved the task.
  final void Function(SideTask task) onSolved;
  final void Function(SideTask task) onDuelWon;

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

  late final _pairings = Pairings<Company>(random);

  /// The groups whose side task is still to come.
  final _waiting = <SideTaskGroup>[];

  /// Those that choose their attacks in a break-in.
  final _choosing = <SideTaskGroup>[];

  /// Of this round.
  final _tasks = <Company, SideTask>{};

  /// How many companies have solved that of this round. In a duel they count
  /// only when the whole group is done: else the number would tell somebody who
  /// is still working that the others were right.
  int get solved => _tasks.values
      .where(
        (task) =>
            task.progress == SideTaskState.solved &&
            !(task.group?.open ?? false),
      )
      .length;

  /// That of the [company] in this round, whatever has become of it.
  SideTask? of(Company company) => _tasks[company];

  /// [now] is game time. In a duel the [participants] are put into groups;
  /// whoever comes later plays on its own.
  void startRound(
    int round, {
    required Duration now,
    required Duration length,
    required SideTaskMode mode,
    required List<Company> participants,
  }) {
    _roundStart = now;
    _due.clear();
    _tasks.clear();
    _waiting.clear();
    _choosing.clear();
    final inGroups = mode == SideTaskMode.duel && participants.length > 1;
    final drawn = _current = mode == SideTaskMode.off
        ? null
        : _draw(round, inGroups: inGroups);
    if (drawn == null) return;
    _drawn.add(drawn.kind);
    draws.add(drawn.kind);
    _window = rules.window(
      length,
      needed: drawn is BreakIn
          ? rules.breakInChoice + rules.breakInDefence
          : rules.deadline,
    );
    if (!inGroups) return;
    for (final companies in _pairings.draw(participants)) {
      final due = _roundStart + _window.draw(random);
      for (final company in companies) {
        _due[company] = due;
      }
      _waiting.add(SideTaskGroup(companies, bonus: pointsForDuel));
    }
  }

  /// Those made for the topic of the [round] go first, among them the ones
  /// drawn least in all games.
  SideTaskType? _draw(int round, {required bool inGroups}) {
    final drawable = [
      for (final type in types)
        if (type.minRound <= round &&
            !_drawn.contains(type.kind) &&
            (inGroups || type is! BreakIn))
          type,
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
    final task => task.open && !task.choosing ? task.deadline : null,
  };

  /// When something happens to a whole group, in game time, whether its
  /// companies are held or not.
  Iterable<Duration> get nextForGroups => _choosing.map(_endOfChoice);

  static Duration _endOfChoice(SideTaskGroup group) =>
      group.tasks.values.first.deadline;

  /// Gives the companies the side tasks that are due; returns the new ones.
  /// [now] is game time. Only the [working] companies get one.
  List<SideTask> give(List<Company> working, {required Duration now}) {
    final type = _current;
    if (type == null) return const [];
    final given = <SideTask>[];
    for (final group in [..._waiting]) {
      if (now < _due[group.companies.first]!) continue;
      _waiting.remove(group);
      // Else each of them plays on its own.
      if (group.companies.every(working.contains)) {
        _pairings.met(group.companies);
        given.addAll(_begin(group, type, now));
      }
    }
    for (final company in working) {
      if (_tasks.containsKey(company) || now < _dueFor(company)) continue;
      given.add(
        _tasks[company] = _task(
          company,
          type,
          type.build(context(company)),
          deadline: company.clock.at(now) + _deadlineOf(type),
        ),
      );
    }
    for (final group in [..._choosing]) {
      if (group.open && now < _endOfChoice(group)) continue;
      _choosing.remove(group);
      given.addAll(_startDefence(group, now));
    }
    return given;
  }

  Duration _deadlineOf(SideTaskType type) =>
      type is BreakIn ? rules.breakInDefence : rules.deadline;

  SideTask _task(
    Company company,
    SideTaskType type,
    SideTaskInstance instance, {
    required Duration deadline,
    SideTaskGroup? group,
  }) => SideTask(
    id: newCaseId(random),
    company: company,
    type: type,
    instance: instance,
    deadline: deadline,
    reward: pointsWhenSolved,
    group: group,
  );

  SideTask _giveIn(
    SideTaskGroup group,
    Company company,
    SideTaskInstance instance, {
    required Duration deadline,
  }) => group.tasks[company] = _tasks[company] = _task(
    company,
    _current!,
    instance,
    deadline: deadline,
    group: group,
  );

  List<SideTask> _begin(SideTaskGroup group, SideTaskType type, Duration now) {
    final companies = group.companies;
    if (type is BreakIn) {
      _choosing.add(group);
      return [
        for (final company in companies)
          _giveIn(
            group,
            company,
            type.choice(context(company), target: group.targetOf(company)),
            deadline: now + rules.breakInChoice,
          ),
      ];
    }
    // The same for all, though it may name the first company.
    final instance = type.build(context(companies.first));
    return [
      for (final company in companies)
        _giveIn(
          group,
          company,
          instance,
          deadline: company.clock.at(now) + rules.deadline,
        ),
    ];
  }

  /// The second part of a break-in.
  List<SideTask> _startDefence(SideTaskGroup group, Duration now) {
    final type = _current! as BreakIn;
    final chosen = {
      for (final company in group.companies)
        company: _chosenIn(group.tasks[company]!, type),
    };
    return [
      for (final company in group.companies)
        _giveIn(
          group,
          company,
          type.defence(
            context(company),
            attacker: group.attackerOf(company),
            against: chosen[group.attackerOf(company)]!,
          ),
          deadline: company.clock.at(now) + rules.breakInDefence,
        ),
    ];
  }

  /// Whoever has not chosen in time leaves it to chance.
  ChosenAttack _chosenIn(SideTask task, BreakIn type) {
    final board = task.instance.board as AttackChoices;
    final [attack, position] = task.answer;
    return task.state == SideTaskState.solved
        ? (attack: board.attacks[attack!], position: position!)
        : type.drawAttack(board.attacks, random);
  }

  /// Closes the tasks whose time was up at that game time; says whether there
  /// were any.
  bool expire({required Duration now}) {
    final expired = [
      for (final task in _tasks.values)
        if (task.open && !task.choosing && task.remaining(now) <= Duration.zero)
          task,
    ];
    expired.forEach(dismiss);
    return expired.isNotEmpty;
  }

  /// What is still open has not been worked on.
  void endRound() {
    for (final task in _tasks.values) {
      task.endRound();
      _traceIfClosed(task);
    }
    _waiting.clear();
    _choosing.clear();
  }

  SideTask openTask(Company company, String id) {
    final task = _tasks[company];
    if (task == null || !task.open || task.id != id) {
      throw const Refusal(ApiErrorCode.caseClosed);
    }
    return task;
  }

  /// See [SideTask.submit].
  void submit(SideTask task, List<int?> answer) {
    task.submit(answer);
    _traceIfClosed(task);
    if (task.choosing) return;
    if (task.state != SideTaskState.solved) {
      _breached(task);
      return;
    }
    onSolved(task);
    final group = task.group;
    if (group != null && task.type is! BreakIn && group.winners.isEmpty) {
      _win(task);
    }
  }

  /// Leaves the [task] alone. If the company was choosing its attack, chance
  /// does.
  void dismiss(SideTask task) {
    task.leave();
    _traceIfClosed(task);
    if (!task.choosing) _breached(task);
  }

  /// In a break-in the attack on the company of the [task] got through.
  void _breached(SideTask task) {
    final group = task.group;
    if (group == null || task.type is! BreakIn) return;
    _win(group.tasks[group.attackerOf(task.company)]!);
  }

  void _win(SideTask task) {
    task.group!.winners.add(task.company);
    onDuelWon(task);
  }

  /// Whether the signature of a [certificate] on the board matches the key of
  /// another one; both are given by their fingerprints.
  bool checkSignature(
    SideTask task, {
    required String certificate,
    required String keyCertificate,
  }) {
    final (onBoard, elsewhere) = switch (task.instance.board) {
      ChainCards(:final certificate, :final cards) => (
        [certificate, ...cards],
        const <Certificate>[],
      ),
      ForgedConnection(:final connections) => (
        [for (final connection in connections) ...connection.chain],
        directory().certificates,
      ),
      _ => throw const Refusal(ApiErrorCode.invalidRequest),
    };
    return verifySignature(
      certificateWith(certificate, among: onBoard),
      certificateWith(
        keyCertificate,
        among: onBoard.followedBy(elsewhere),
      ).publicKey,
    );
  }

  /// The checksum of one [content] on the board or, if that is null, the one in
  /// the signature; in hexadecimal.
  String checksum(SideTask task, int? content) {
    final board = task.instance.board;
    if (board is! SignedContents ||
        content != null && (content < 0 || content >= board.contents.length)) {
      throw const Refusal(ApiErrorCode.invalidRequest);
    }
    return hex(
      content == null ? board.signedChecksum : board.contents[content].checksum,
    );
  }

  void _traceIfClosed(SideTask task) {
    if (task.open || task.chain != null) return;
    if (task.instance.board case ChainCards(:final certificate)) {
      task.chain = traceChain(certificate, const [], directory(), const []);
    }
  }
}

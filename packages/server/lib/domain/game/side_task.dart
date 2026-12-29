import 'dart:collection';

import 'package:trustnet_shared/trustnet_shared.dart'
    show ApiErrorCode, SideTaskState;

import '../pki/pki.dart';
import '../sidetasks/side_task_type.dart';
import 'company.dart';
import 'refusal.dart';

/// The side task of one company in one round. All its devices work on the same
/// answer.
class SideTask {
  SideTask({
    required this.id,
    required this.company,
    required this.type,
    required this.instance,
    required this.deadline,
    required this.reward,
    this.group,
  }) : _answer = [...instance.start];

  /// Random; nothing can be read from it.
  final String id;
  final Company company;
  final SideTaskType type;
  final SideTaskInstance instance;

  /// By the clock of the company; while [choosing] in game time, as the
  /// deadline is that of the whole group.
  final Duration deadline;

  /// The points for solving it.
  final int reward;

  /// Null if the company plays on its own.
  final SideTaskGroup? group;

  /// Whether this is the first part of a break-in, in which the company chooses
  /// its attack. There is nothing to be won yet.
  bool get choosing => instance.board is AttackChoices;

  /// The time left at that point of the game time.
  Duration remaining(Duration gameTime) =>
      deadline - (choosing ? gameTime : company.clock.at(gameTime));

  final List<int?> _answer;
  List<int?> get answer => UnmodifiableListView(_answer);

  SideTaskState _state = SideTaskState.open;

  /// As the company sees it: an attack once chosen is solved.
  SideTaskState get state => _state;

  bool get open => _state == SideTaskState.open;

  bool _cutOff = false;

  /// Whether the round has ended before it was done.
  bool get cutOff => _cutOff;

  /// As the others see it: a break-in is open until its second part is done.
  SideTaskState get progress =>
      choosing && !cutOff ? SideTaskState.open : state;

  /// Whether the company has won the duel.
  bool get won => group?.winners.contains(company) ?? false;

  /// What it has brought.
  int get points =>
      (state == SideTaskState.solved && !choosing ? reward : 0) +
      (won ? group!.bonus : 0);

  /// For a chain puzzle that is closed: the way the certificate leads.
  List<ChainLink>? chain;

  /// Enters the [choice] for a [row] into the answer; null takes it back.
  void choose(int row, int? choice) {
    final fits =
        row >= 0 &&
        row < _answer.length &&
        (choice == null || choice >= 0 && choice < instance.choices[row]);
    if (!fits) throw const Refusal(ApiErrorCode.invalidRequest);
    _answer[row] = choice;
  }

  /// Hands in the [answer], which has to be the complete one of the company.
  void submit(List<int?> answer) {
    if (answer.contains(null) || !_equal(answer, _answer)) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    _state = instance.solvedBy(answer)
        ? SideTaskState.solved
        : SideTaskState.notSolved;
  }

  /// It was left alone, or time was up.
  void leave() => _state = SideTaskState.notWorked;

  /// The round is over.
  void endRound() {
    if (!open && !choosing) return;
    leave();
    _cutOff = true;
  }
}

bool _equal(List<int?> a, List<int?> b) =>
    a.length == b.length && a.indexed.every((entry) => b[entry.$1] == entry.$2);

/// Companies in a duel in one round (Spielregeln §14.6).
class SideTaskGroup {
  SideTaskGroup(this.companies, {required this.bonus});

  /// Two or three. In a break-in each attacks the next one, the last the first.
  final List<Company> companies;

  /// The points for winning.
  final int bonus;

  /// That of each company; in a break-in the one of the present part.
  final tasks = <Company, SideTask>{};

  /// One at most, but in a break-in everyone whose attack got through.
  final winners = <Company>{};

  /// Whether somebody can still hand in.
  bool get open => tasks.values.any((task) => task.open);

  List<Company> opponentsOf(Company company) => [
    for (final other in companies)
      if (other != company) other,
  ];

  Company targetOf(Company company) =>
      companies[(companies.indexOf(company) + 1) % companies.length];

  Company attackerOf(Company company) =>
      companies.firstWhere((other) => targetOf(other) == company);
}

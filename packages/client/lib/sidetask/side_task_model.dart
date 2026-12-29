import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../company/desk/desk_model.dart';
import '../server/api_client.dart';
import '../server/countdown.dart';

/// Why the task whose window is open is not there any more.
enum SideTaskGone { timeUp, leftAlone }

/// A signature checked on this device.
typedef SideTaskChecked = ({
  String certificate,
  String keyCertificate,
  bool matches,
});

/// The side task of the running round: what the server says about it, with the
/// choices of this device that are still on their way, and its window.
class SideTaskModel extends ChangeNotifier {
  SideTaskModel(this.desk) {
    desk.addListener(_follow);
    _follow();
  }

  final DeskModel desk;

  final _api = di<TrustNetApi>();

  late final countdown = Countdown(di<Clock>());

  /// How long the notice of its arrival stays.
  static const _noticeTime = Duration(seconds: 8);

  /// How much of the deadline may be left here when the server says time is up.
  static const _clockLag = Duration(seconds: 2);

  SideTaskView? get task => _task;
  SideTaskView? _task;

  /// Its window stands where the desk is.
  bool get opened => _opened;
  bool _opened = false;

  SideTaskGone? get gone => _gone;
  SideTaskGone? _gone;

  /// The round ended while the window was open.
  bool get roundClosed => _roundClosed;
  bool _roundClosed = false;

  /// It has just appeared.
  bool get arrived => _noticeTimer != null;
  Timer? _noticeTimer;

  bool get submitting => _submitting;
  bool _submitting = false;

  ApiException? get failure => _failure;
  ApiException? _failure;

  /// The last submission was refused because the answer had changed.
  bool get changedMeanwhile => _changedMeanwhile;
  bool _changedMeanwhile = false;

  /// The choices on their way, by row, each with the number of its sending.
  final _pending = <int, (int?, int)>{};
  int _sent = 0;

  /// Choices go one after the other, so that the last one wins.
  Future<void> _sending = Future.value();

  final _checks = <SideTaskChecked>[];
  ApiException? _checkFailure;

  List<SideTaskChecked> get checks => _checks;
  ApiException? get checkFailure => _checkFailure;

  /// What this device shows: the company's answer with its own choices.
  List<int?> get answer => [
    for (final (row, choice) in (_task?.answer ?? const <int?>[]).indexed)
      _pending[row] == null ? choice : _pending[row]!.$1,
  ];

  CompanyView? _view;
  String? _slug;

  /// False before the company was first shown, whose task is not news.
  bool _seen = false;
  bool _returnFocus = false;
  bool _wasBlocked = false;
  bool _disposed = false;

  void _follow() {
    // A case opened from elsewhere takes the window's place.
    if (_opened && desk.openCase != null) {
      _opened = false;
      notifyListeners();
    }
    final view = desk.company.feed.data?.company;
    if (identical(view, _view)) return;
    _view = view;
    if (view?.slug != _slug) {
      _slug = view?.slug;
      _reset();
      _seen = false;
    }
    final before = _task;
    final next = view?.desk?.sideTask;
    _task = next;
    final running = view?.game.state == GameState.round;
    if (running) _roundClosed = false;
    if (view != null && !running) {
      _roundClosed = _roundClosed || _opened;
      _opened = false;
      _gone = null;
    }
    if (next?.id != before?.id) {
      _returnFocus = false;
      _pending.clear();
      _checks.clear();
      _checkFailure = _failure = null;
      _changedMeanwhile = false;
    }
    if (next == null) {
      if (before != null && _opened) {
        final left = countdown.value;
        _gone = left != null && left <= _clockLag
            ? SideTaskGone.timeUp
            : SideTaskGone.leftAlone;
      }
      _endNotice();
    } else {
      _gone = null;
      if (next.state != SideTaskState.open) _endNotice();
      if (_seen && before?.id != next.id) {
        _endNotice();
        _noticeTimer = Timer(_noticeTime, () {
          _noticeTimer = null;
          notifyListeners();
        });
      }
    }
    countdown.show(next?.remaining, paused: desk.blocked);
    _clearOutdatedFailures();
    if (view != null) _seen = true;
    notifyListeners();
  }

  /// A failure goes with its cause: the pause or the hold is over, or the
  /// server answers again.
  void _clearOutdatedFailures() {
    bool outdated(ApiException? failure) => switch (failure) {
      NoConnectionException() => !desk.company.feed.connectionLost,
      RefusedException(code: ApiErrorCode.actionNotPossible) =>
        _wasBlocked && !desk.blocked,
      _ => false,
    };
    if (outdated(_failure)) _failure = null;
    if (outdated(_checkFailure)) _checkFailure = null;
    _wasBlocked = desk.blocked;
  }

  void _endNotice() {
    _noticeTimer?.cancel();
    _noticeTimer = null;
  }

  void open() {
    _opened = true;
    _gone = null;
    _endNotice();
    notifyListeners();
  }

  void close() {
    if (!_opened) return;
    _opened = false;
    _gone = null;
    _returnFocus = _task != null;
    notifyListeners();
  }

  /// Whether the focus returns to the task's card; true only once.
  bool takeReturnFocus() {
    final focus = _returnFocus;
    _returnFocus = false;
    return focus;
  }

  /// Enters a choice; it is shown at once and sent after the ones before.
  void choose(int row, int? choice) {
    final task = _task;
    if (task == null || task.state != SideTaskState.open || _submitting) return;
    final number = ++_sent;
    _pending[row] = (choice, number);
    _failure = null;
    _changedMeanwhile = false;
    notifyListeners();
    _sending = _sending.then((_) => _enter(task.id, row, choice, number));
  }

  Future<void> _enter(String id, int row, int? choice, int number) async {
    if (_disposed) return;
    final failure = await desk.company.sendQuietly(
      (token) => _api.chooseSideTask(
        token,
        SideTaskChoiceRequest(id: id, row: row, choice: choice),
      ),
    );
    if (_disposed || _task?.id != id) return;
    if (_pending[row]?.$2 == number) _pending.remove(row);
    if (failure != null) _failure = failure;
    notifyListeners();
  }

  /// Hands in what is shown, once the choices have arrived.
  Future<void> submit() async {
    final task = _task;
    if (task == null || _submitting || desk.blocked) return;
    final shown = answer;
    _submitting = true;
    _failure = null;
    _changedMeanwhile = false;
    notifyListeners();
    await _sending;
    if (!_disposed && _task?.id == task.id && !desk.company.busy) {
      final failure = await desk.company.send(
        (token) => _api.submitSideTask(
          token,
          SubmitSideTaskRequest(id: task.id, answer: shown),
        ),
      );
      if (!_disposed) {
        final refused =
            failure is RefusedException &&
            failure.code == ApiErrorCode.actionNotPossible;
        _changedMeanwhile =
            refused && _task != null && !listEquals(_task!.answer, shown);
        if (!_changedMeanwhile) _failure = failure;
      }
    }
    _submitting = false;
    if (!_disposed) notifyListeners();
  }

  Future<void> dismiss() async {
    final task = _task;
    if (task == null || desk.company.busy) return;
    _failure = null;
    final failure = await desk.company.send(
      (token) => _api.dismissSideTask(token, task.id),
    );
    if (_disposed) return;
    if (failure == null) {
      close();
    } else {
      _failure = failure;
      notifyListeners();
    }
  }

  Future<void> check(String certificate, String keyCertificate) async {
    final id = _task?.id;
    if (id == null) return;
    _checkFailure = null;
    notifyListeners();
    try {
      final result = await desk.company.checkSideTaskSignature(
        SideTaskCheckRequest(
          id: id,
          certificate: certificate,
          keyCertificate: keyCertificate,
        ),
      );
      if (_disposed || _task?.id != id) return;
      _checks
        ..removeWhere(
          (c) =>
              c.certificate == certificate &&
              c.keyCertificate == keyCertificate,
        )
        ..add((
          certificate: certificate,
          keyCertificate: keyCertificate,
          matches: result.matches,
        ));
    } on ApiException catch (failure) {
      _checkFailure = failure;
    }
    if (!_disposed) notifyListeners();
  }

  void _reset() {
    _opened = _roundClosed = _returnFocus = false;
    _gone = null;
    _task = null;
    _pending.clear();
    _checks.clear();
    _failure = _checkFailure = null;
    _endNotice();
  }

  @override
  void dispose() {
    _disposed = true;
    desk.removeListener(_follow);
    _noticeTimer?.cancel();
    countdown.dispose();
    super.dispose();
  }
}

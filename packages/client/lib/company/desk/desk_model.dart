import 'dart:async';
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../files/upload_check.dart';
import '../../server/api_client.dart';
import '../../server/countdown.dart';
import '../company_model.dart';

/// Why a file was not sent although there is nothing wrong with it.
enum Hold { paused, busy, gone }

/// The state of the desk that lives in this browser only: which case is open,
/// what was entered for each and what happened since the server's last answer.
class DeskModel extends ChangeNotifier {
  DeskModel(this.company) {
    company.addListener(_follow);
    _follow();
  }

  final CompanyModel company;

  final _api = di<TrustNetApi>();
  final _clock = di<Clock>();

  /// How long the notice of a new case stays.
  static const _noticeTime = Duration(seconds: 8);

  static const _lastMinute = Duration(minutes: 1);

  /// Where the focus can return to besides the card of a case.
  static const deliveredTarget = '#delivered';
  static const deskTarget = '#desk';

  CompanyView? _view;
  String? _slug;
  bool _disposed = false;

  /// The cases seen so far; null before the company was first shown, whose
  /// cases are not news.
  Set<String>? _known;

  final _countdowns = <String, Countdown>{};
  final _pasted = <String, TextEditingController>{};
  final _failures = <String, ApiException>{};
  final _tooLarge = <String>{};
  final _outcomes = <String, CaseOutcome>{};
  final _holds = <String, Hold>{};

  /// The cases for which a certificate was sent and no answer came: the server
  /// may have taken it.
  final _unanswered = <String>{};

  String? _returnTo;

  String? _submitting;
  Timer? _noticeTimer;

  /// The customers whose requests have just appeared.
  List<String> get newCustomers => _newCustomers;
  List<String> _newCustomers = const [];

  /// The case looked at, as last seen; it stays when the server closes it.
  RequestCase? get openCase => _openCase;
  RequestCase? _openCase;

  /// The case whose certificate was just accepted.
  ({String id, String customer})? get delivered => _delivered;
  ({String id, String customer})? _delivered;

  /// The open cases in their last minute, with their customers.
  Map<String, String> get urgent => _urgent;
  final _urgent = <String, String>{};

  bool get gateShown => _gateShown;
  bool _gateShown = false;

  bool get helpShown => _helpShown;
  bool _helpShown = false;

  List<CounterSlot> get counter => _view?.desk?.counter ?? const [];

  bool get paused => _view?.game.round?.paused ?? false;

  bool get roundRunning => _view?.game.state == GameState.round;

  /// The open case is not open at the server any more.
  bool get openCaseGone {
    final id = _openCase?.id;
    return id != null && id != _submitting && _request(id) == null;
  }

  /// What became of the open case; null if the server didn't say.
  CaseOutcome? get openOutcome => _outcomes[_openCase?.id];

  bool get openUnanswered => _unanswered.contains(_openCase?.id);

  Countdown? countdown(String id) => _countdowns[id];

  TextEditingController pasted(String id) =>
      _pasted.putIfAbsent(id, TextEditingController.new);

  ApiException? failure(String id) => _failures[id];

  bool tooLarge(String id) => _tooLarge.contains(id);

  Hold? hold(String id) => _holds[id];

  /// Whether [target] is where the focus returns to; true only once.
  bool takeReturnFocus(String target) {
    if (_returnTo != target) return false;
    _returnTo = null;
    return true;
  }

  RequestCase? _request(String id) => counter
      .map((slot) => slot.request)
      .whereType<RequestCase>()
      .where((request) => request.id == id)
      .firstOrNull;

  void open(RequestCase request) {
    _openCase = request;
    _delivered = null;
    notifyListeners();
  }

  void close() {
    final id = _openCase?.id;
    if (id == null) return;
    _openCase = null;
    _returnTo = _request(id) != null
        ? id
        : _delivered?.id == id
        ? deliveredTarget
        : counter.map((slot) => slot.request?.id).nonNulls.firstOrNull ??
              deskTarget;
    notifyListeners();
  }

  void showGate({required bool value}) {
    _gateShown = value;
    notifyListeners();
  }

  void toggleHelp() {
    _helpShown = !_helpShown;
    notifyListeners();
  }

  /// Takes over what the server said. The company model also reports changes
  /// of its own, which must not restart the countdowns.
  void _follow() {
    final view = company.feed.data?.company;
    if (identical(view, _view)) return;
    final wasPaused = paused;
    _view = view;
    if (view?.slug != _slug) {
      _forget();
      _slug = view?.slug;
    }
    if (view == null) {
      notifyListeners();
      return;
    }

    final requests = <RequestCase>[];
    for (final slot in counter) {
      if (slot.lastClosed case final closed?) {
        _outcomes[closed.id] = closed.outcome;
      }
      if (slot.request case final request?) requests.add(request);
    }
    final ids = {for (final request in requests) request.id};
    _countdowns.removeWhere((id, countdown) {
      if (ids.contains(id)) return false;
      countdown.dispose();
      _urgent.remove(id);
      return true;
    });
    for (final request in requests) {
      (_countdowns[request.id] ??= _newCountdown(
        request,
      )).show(request.remaining, paused: paused);
    }

    if (wasPaused && !paused) {
      _holds.removeWhere((_, hold) => hold == Hold.paused);
      _failures.removeWhere(
        (_, failure) => switch (failure) {
          RefusedException(code: ApiErrorCode.actionNotPossible) => true,
          _ => false,
        },
      );
    }
    // The server answers again.
    if (!company.feed.connectionLost) {
      _failures.removeWhere((_, failure) => failure is NoConnectionException);
    }

    if (_known case final known?) {
      _announce([
        for (final request in requests)
          if (!known.contains(request.id)) request.customer.name,
      ]);
    }
    (_known ??= {}).addAll(ids);

    if (view.desk == null) _delivered = null;
    notifyListeners();
  }

  Countdown _newCountdown(RequestCase request) {
    final countdown = Countdown(_clock);
    countdown.addListener(() {
      final left = countdown.value;
      if (left == null || left > _lastMinute) return;
      if (_urgent.containsKey(request.id)) return;
      _urgent[request.id] = request.customer.name;
      notifyListeners();
    });
    return countdown;
  }

  void _announce(List<String> customers) {
    if (customers.isEmpty) return;
    _newCustomers = [..._newCustomers, ...customers];
    _noticeTimer?.cancel();
    _noticeTimer = Timer(_noticeTime, () {
      _newCustomers = const [];
      notifyListeners();
    });
  }

  /// Hands in the certificate for the open case. What is wrong with the file
  /// itself is checked first, so that a private key is always warned about.
  Future<void> submit(List<int> bytes) async {
    final request = _openCase;
    if (request == null) return;
    final id = request.id;
    final problem = checkUpload(bytes, expected: isDerCertificate);
    final hold = problem == UploadProblem.privateKey
        ? null
        : openCaseGone
        ? Hold.gone
        : paused
        ? Hold.paused
        : company.busy
        ? Hold.busy
        : null;
    _delivered = null;
    if (hold != null) {
      _holds[id] = hold;
      notifyListeners();
      return;
    }
    _holds.remove(id);
    problem == UploadProblem.tooLarge
        ? _tooLarge.add(id)
        : _tooLarge.remove(id);
    // The server would refuse these for the same reason, had it seen them.
    final refusal = switch (problem) {
      UploadProblem.privateKey => const RefusedException(
        ApiErrorCode.containsPrivateKey,
      ),
      UploadProblem.notExpected => const RefusedException(
        ApiErrorCode.notACertificate,
      ),
      UploadProblem.tooLarge || null => null,
    };
    refusal == null ? _failures.remove(id) : _failures[id] = refusal;
    notifyListeners();
    if (problem != null) return;

    _submitting = id;
    final failure = await company.send(
      (token) => _api.issueCertificate(token, id, base64Encode(bytes)),
    );
    if (_disposed) return;
    _submitting = null;
    _holds.removeWhere((_, hold) => hold == Hold.busy);
    failure is NoConnectionException
        ? _unanswered.add(id)
        : _unanswered.remove(id);
    if (failure == null) {
      _delivered = (id: id, customer: request.customer.name);
      _pasted[id]?.clear();
      if (_openCase?.id == id) {
        _openCase = null;
        _returnTo = deliveredTarget;
      }
    } else {
      _failures[id] = failure;
    }
    notifyListeners();
  }

  /// What belongs to another company is of no use any more. The controllers are
  /// kept until the end, as a field may still be using one.
  void _forget() {
    _known = null;
    _openCase = null;
    _delivered = null;
    _submitting = _returnTo = null;
    _holds.clear();
    _unanswered.clear();
    _urgent.clear();
    _newCustomers = const [];
    _noticeTimer?.cancel();
    _failures.clear();
    _tooLarge.clear();
    _outcomes.clear();
    for (final controller in _pasted.values) {
      controller.clear();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    company.removeListener(_follow);
    _noticeTimer?.cancel();
    for (final countdown in _countdowns.values) {
      countdown.dispose();
    }
    for (final controller in _pasted.values) {
      controller.dispose();
    }
    super.dispose();
  }
}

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
import 'desk_case.dart';

export 'desk_case.dart';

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
  final _gateOutcomes = <String, GateOutcome>{};
  final _rejecting = <String>{};
  final _reasons = <String, RejectionReason>{};
  final _checkFailures = <(String, String), ApiException>{};
  final _checking = <(String, String)>{};

  /// What was sent for each case, as text: it was handed in, whatever became
  /// of it.
  final _sent = <String, Set<String>>{};

  /// The desk of the round last seen.
  DeskView? _round;
  final _holds = <String, Hold>{};

  /// The cases for which a certificate or verdict was sent and no answer came:
  /// the server may have taken it.
  final _unanswered = <String>{};

  String? _returnTo;

  String? _submitting;
  Timer? _noticeTimer;

  /// What has just appeared on the desk.
  List<DeskCase> get arrivals => _arrivals;
  List<DeskCase> _arrivals = const [];

  /// The case looked at, as last seen; it stays when the server closes it.
  DeskCase? get openCase => _openCase;
  DeskCase? _openCase;

  /// What was just done: a certificate accepted, or a verdict at the gate.
  ({DeskCase closed, Decision? decision})? get done => _done;
  ({DeskCase closed, Decision? decision})? _done;

  /// The open cases in their last minute, with whom or what they are about.
  Map<String, String> get urgent => _urgent;
  final _urgent = <String, String>{};

  bool get gateShown => _gateShown;
  bool _gateShown = false;

  bool get helpShown => _helpShown;
  bool _helpShown = false;

  List<CounterSlot> get counter => _view?.desk?.counter ?? const [];

  List<ComplaintCase> get complaints => _view?.desk?.complaints ?? const [];

  List<GateSlot> get gate => _view?.desk?.gate ?? const [];

  /// Of the round last seen; an open case stays readable after it.
  List<RejectionReason> get rejectionReasons =>
      _round?.rejectionReasons ?? const [];

  bool get checksByHand => _round?.checksByHand ?? false;

  bool get paused => _view?.game.round?.paused ?? false;

  bool get roundRunning => _view?.game.state == GameState.round;

  /// The open case is not open at the server any more.
  bool get openCaseGone {
    final id = _openCase?.id;
    return id != null && id != _submitting && _find(id) == null;
  }

  /// What became of the open case; null if the server didn't say.
  CaseOutcome? get openOutcome => _outcomes[_openCase?.id];

  GateOutcome? get openGateOutcome => _gateOutcomes[_openCase?.id];

  bool get openUnanswered => _unanswered.contains(_openCase?.id);

  /// The text field of the open case holds something that was never sent.
  bool get openUnsent {
    final id = _openCase?.id;
    if (id == null || openUnanswered) return false;
    final entered = _pasted[id]?.text ?? '';
    return entered.isNotEmpty && !(_sent[id]?.contains(entered) ?? false);
  }

  Countdown? countdown(String id) => _countdowns[id];

  TextEditingController pasted(String id) =>
      _pasted.putIfAbsent(id, TextEditingController.new);

  ApiException? failure(String id) => _failures[id];

  bool tooLarge(String id) => _tooLarge.contains(id);

  Hold? hold(String id) => _holds[id];

  /// Whether a file or a verdict for this case is on its way.
  bool submitting(String id) => _submitting == id;

  /// Whether the reasons for a rejection are shown for this case.
  bool rejecting(String id) => _rejecting.contains(id);

  RejectionReason? reason(String id) => _reasons[id];

  /// Why the last quick check of this certificate gave no result.
  ApiException? checkFailure(String id, String certificate) =>
      _checkFailures[(id, certificate)];

  bool checking(String id, String certificate) =>
      _checking.contains((id, certificate));

  /// Whether [target] is where the focus returns to; true only once.
  bool takeReturnFocus(String target) {
    if (_returnTo != target) return false;
    _returnTo = null;
    return true;
  }

  Iterable<DeskCase> get _counterCases => [
    for (final slot in counter)
      if (slot.request case final request?) DeskRequest(request),
  ];

  Iterable<DeskCase> get _complaintCases => complaints.map(DeskComplaint.new);

  Iterable<DeskCase> get _gateCases => [
    for (final slot in gate)
      if (slot.connection case final connection?) DeskConnection(connection),
  ];

  List<DeskCase> get _cases => [
    ..._complaintCases,
    ..._counterCases,
    ..._gateCases,
  ];

  DeskCase? _find(String id) => _cases.where((c) => c.id == id).firstOrNull;

  void open(DeskCase item) {
    _openCase = item;
    _done = null;
    notifyListeners();
  }

  void close() {
    final open = _openCase;
    if (open == null) return;
    _openCase = null;
    final column = open is DeskConnection
        ? _gateCases
        : [..._complaintCases, ..._counterCases];
    _returnTo = _find(open.id) != null
        ? open.id
        : _done?.closed.id == open.id
        ? deliveredTarget
        : column.firstOrNull?.id ?? deskTarget;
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

  void toggleRejecting(String id) {
    _rejecting.contains(id) ? _rejecting.remove(id) : _rejecting.add(id);
    notifyListeners();
  }

  void chooseReason(String id, RejectionReason reason) {
    _reasons[id] = reason;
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

    _round = view.desk ?? _round;
    for (final slot in counter) {
      if (slot.lastClosed case final closed?) {
        _outcomes[closed.id] = closed.outcome;
      }
    }
    for (final slot in gate) {
      if (slot.lastClosed case final closed?) {
        _gateOutcomes[closed.id] = closed.outcome;
      }
    }
    final cases = _cases;
    final ids = {for (final item in cases) item.id};
    _countdowns.removeWhere((id, countdown) {
      if (ids.contains(id)) return false;
      countdown.dispose();
      _urgent.remove(id);
      return true;
    });
    for (final item in cases) {
      if (item.remaining case final remaining?) {
        (_countdowns[item.id] ??= _newCountdown(
          item,
        )).show(remaining, paused: paused);
      }
    }
    // What the server says about the open case is newer than what was opened.
    if (_openCase case final open?) _openCase = _find(open.id) ?? open;

    if (wasPaused && !paused) {
      _holds.removeWhere((_, hold) => hold == Hold.paused);
      bool refusedForPause(Object _, ApiException failure) => switch (failure) {
        RefusedException(code: ApiErrorCode.actionNotPossible) => true,
        _ => false,
      };
      _failures.removeWhere(refusedForPause);
      _checkFailures.removeWhere(refusedForPause);
    }
    // The server answers again.
    if (!company.feed.connectionLost) {
      bool unreachable(Object _, ApiException failure) =>
          failure is NoConnectionException;
      _failures.removeWhere(unreachable);
      _checkFailures.removeWhere(unreachable);
    }

    if (_known case final known?) {
      _announce([
        for (final item in cases)
          if (!known.contains(item.id)) item,
      ]);
    }
    (_known ??= {}).addAll(ids);

    if (view.desk == null) _done = null;
    notifyListeners();
  }

  Countdown _newCountdown(DeskCase item) {
    final countdown = Countdown(_clock);
    countdown.addListener(() {
      final left = countdown.value;
      if (left == null || left > _lastMinute) return;
      if (_urgent.containsKey(item.id)) return;
      _urgent[item.id] = item.subject;
      notifyListeners();
    });
    return countdown;
  }

  void _announce(List<DeskCase> arrivals) {
    if (arrivals.isEmpty) return;
    _arrivals = [..._arrivals, ...arrivals];
    _noticeTimer?.cancel();
    _noticeTimer = Timer(_noticeTime, () {
      _arrivals = const [];
      notifyListeners();
    });
  }

  /// Hands in the certificate for the open request or complaint. What is wrong
  /// with the file itself is checked first, so that a private key is always
  /// warned about.
  Future<void> submit(List<int> bytes) async {
    final item = _openCase;
    if (item == null || item is DeskConnection) return;
    final id = item.id;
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
    _done = null;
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

    (_sent[id] ??= {}).add(utf8.decode(bytes, allowMalformed: true));
    await _send(
      item,
      null,
      (token) => _api.issueCertificate(token, id, base64Encode(bytes)),
    );
  }

  /// Gives the verdict on the open connection request.
  Future<void> judge(Decision decision) async {
    final item = _openCase;
    if (item is! DeskConnection || openCaseGone || paused || company.busy) {
      return;
    }
    final reason = decision == Decision.reject ? _reasons[item.id] : null;
    if (decision == Decision.reject && reason == null) return;
    _done = null;
    _failures.remove(item.id);
    notifyListeners();
    await _send(
      item,
      decision,
      (token) => _api.gateVerdict(
        token,
        GateVerdictRequest(caseId: item.id, decision: decision, reason: reason),
      ),
    );
  }

  Future<void> _send(
    DeskCase item,
    Decision? decision,
    Future<CompanyView> Function(String token) request,
  ) async {
    final id = item.id;
    _submitting = id;
    final failure = await company.send(request);
    if (_disposed) return;
    _submitting = null;
    _holds.removeWhere((_, hold) => hold == Hold.busy);
    failure is NoConnectionException
        ? _unanswered.add(id)
        : _unanswered.remove(id);
    // A replacement with defects is answered with the complaint still open.
    final rejected = item is DeskComplaint && _find(id) != null;
    if (failure != null) {
      _failures[id] = failure;
    } else if (!rejected) {
      _done = (closed: item, decision: decision);
      _pasted[id]?.clear();
      if (_openCase?.id == id) {
        _openCase = null;
        _returnTo = deliveredTarget;
      }
    }
    notifyListeners();
  }

  /// Checks one signature without the workbench; the result comes with the
  /// case.
  Future<void> quickCheck(SignatureCheckRequest request) async {
    final key = (request.caseId, request.certificate);
    if (!_checking.add(key)) return;
    _checkFailures.remove(key);
    notifyListeners();
    try {
      await company.checkSignature(request);
    } on ApiException catch (failure) {
      _checkFailures[key] = failure;
    }
    _checking.remove(key);
    if (!_disposed) notifyListeners();
  }

  /// What belongs to another company is of no use any more. The controllers are
  /// kept until the end, as a field may still be using one.
  void _forget() {
    _known = null;
    _openCase = null;
    _done = null;
    _round = null;
    _submitting = _returnTo = null;
    _holds.clear();
    _unanswered.clear();
    _urgent.clear();
    _arrivals = const [];
    _noticeTimer?.cancel();
    _failures.clear();
    _tooLarge.clear();
    _outcomes.clear();
    _gateOutcomes.clear();
    _rejecting.clear();
    _reasons.clear();
    _checkFailures.clear();
    _sent.clear();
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

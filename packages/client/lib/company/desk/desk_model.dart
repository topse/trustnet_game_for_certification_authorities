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

/// A company of the directory as it was when its list was asked for.
typedef RevocationLookupResult = ({DirectoryEntry entry, DateTime at});

/// Why a file was not sent although there is nothing wrong with it.
enum Hold { paused, held, busy, gone }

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

  /// How long the notice of half time stays.
  static const _halftimeNotice = Duration(seconds: 10);

  /// How far the own clock may lag behind the server's when it says that half
  /// time is over.
  static const _clockLag = Duration(seconds: 2);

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
  final _refusalReasons = <String, RefusalReason>{};

  /// The cases whose last attempt was a refusal, so that what went wrong is
  /// said there and not at the file input.
  final _refusing = <String>{};
  final _checkFailures = <(String, String), ApiException>{};
  final _checking = <(String, String)>{};

  /// What was sent for each case, as text: it was handed in, whatever became
  /// of it.
  final _sent = <String, Set<String>>{};

  /// The desk of the round last seen.
  DeskView? _round;
  final _holds = <String, Hold>{};

  /// The cases for which a certificate or a verdict at the gate was sent and no
  /// answer came: the server may have taken it.
  final _unanswered = <String>{};

  String? _returnTo;

  /// The urgent notice that was opened here.
  String? _noticeOpened;

  String? _submitting;
  Timer? _noticeTimer;

  /// Counts down to half time, for the round [_halftimeRound].
  late final _untilHalftime = Countdown(_clock)..addListener(_reachHalftime);
  int? _halftimeRound;
  bool _awaitingHalftime = false;
  Timer? _halftimeTimer;

  /// Whether to say now that the desks are to be swapped.
  bool get halftime => _halftimeTimer != null;

  /// Half time has come, and the desk has not been in sight since.
  bool get halftimeDue => _halftimeDue;
  bool _halftimeDue = false;

  /// What has just appeared on the desk.
  List<DeskCase> get arrivals => _arrivals;
  List<DeskCase> _arrivals = const [];

  /// The case looked at, as last seen; it stays when the server closes it.
  DeskCase? get openCase => _openCase;
  DeskCase? _openCase;

  /// What was just done: a certificate accepted, a request refused, or a
  /// verdict at the gate.
  ({DeskCase closed, Decision? decision, bool refused})? get done => _done;
  ({DeskCase closed, Decision? decision, bool refused})? _done;

  /// The open cases in their last minute, with whom or what they are about.
  Map<String, String> get urgent => _urgent;
  final _urgent = <String, String>{};

  bool get gateShown => _gateShown;
  bool _gateShown = false;

  bool get helpShown => _helpShown;
  bool _helpShown = false;

  List<CounterSlot> get counter => _view?.desk?.counter ?? const [];

  UrgentNotice? get notice => _view?.desk?.notice;

  /// The urgent notice with something to do that nobody has looked at here; said until clicked.
  UrgentNotice? get alert => switch (notice) {
    final notice? when !notice.revoked && notice.id != _noticeOpened => notice,
    _ => null,
  };

  /// How long [notice] has been there; it counts on with the round's time.
  Duration noticeAge(UrgentNotice notice) => held
      ? notice.sinceReceived
      : company.feed.countdown.countedOn(
          notice.sinceReceived,
          _view?.game.round?.remaining,
        );

  List<ComplaintCase> get complaints => _view?.desk?.complaints ?? const [];

  List<GateSlot> get gate => _view?.desk?.gate ?? const [];

  /// Of the round last seen; an open case stays readable after it.
  List<RejectionReason> get rejectionReasons =>
      _round?.rejectionReasons ?? const [];

  /// As [rejectionReasons]; empty while requests can't be refused.
  List<RefusalReason> get refusalReasons => _round?.refusalReasons ?? const [];

  bool get checksByHand => _round?.checksByHand ?? false;

  bool get paused => _view?.game.round?.paused ?? false;

  /// The facilitator has stopped this company; the round goes on. Outside a
  /// round that stops nothing.
  bool get held => roundRunning && (_view?.held ?? false);

  /// The deadlines stand still, and nothing can be judged, uploaded or bought.
  bool get blocked => paused || held;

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

  /// Set while the round that closed the open case is over: what to say about
  /// what was entered there.
  ({bool complaint, bool notice, bool unsent})? get roundClosedCase =>
      _roundClosedCase;
  ({bool complaint, bool notice, bool unsent})? _roundClosedCase;

  /// Whether the company's published list has this serial number.
  bool listed(String serialNumber) =>
      _view?.revocationList?.serialNumbers.contains(serialNumber) ?? false;

  /// The complaints the round last seen has left for the next one. Publishing
  /// between the rounds closes one that only waited for that.
  List<ComplaintCase> get leftComplaints =>
      _view?.game.state == GameState.settlement
      ? [
          for (final complaint in _round?.complaints ?? <ComplaintCase>[])
            if (!complaint.replaced ||
                !listed(complaint.certificate.serialNumber))
              complaint,
        ]
      : const [];

  /// The urgent notice the round last seen has left open (Spielregeln §11).
  UrgentNotice? get leftNotice => switch (_round?.notice) {
    final notice?
        when _view?.game.state == GameState.settlement && _isOpen(notice) =>
      notice,
    _ => null,
  };

  bool _isOpen(UrgentNotice notice) => !listed(notice.certificate.serialNumber);

  /// The revocation list last looked up for each case, and when.
  final _lookups = <String, RevocationLookupResult>{};
  final _lookingUp = <String>{};
  final _lookupFailures = <String, ApiException>{};

  RevocationLookupResult? lookup(String id) => _lookups[id];

  bool lookingUp(String id) => _lookingUp.contains(id);

  ApiException? lookupFailure(String id) => _lookupFailures[id];

  void keepLookup(String id, DirectoryEntry entry) {
    _lookups[id] = (entry: entry, at: _clock.now());
    _lookupFailures.remove(id);
    notifyListeners();
  }

  /// Fetches the list of the company looked up before once more.
  Future<void> lookUpAgain(String id) async {
    final last = _lookups[id];
    if (last == null || !_lookingUp.add(id)) return;
    _lookupFailures.remove(id);
    notifyListeners();
    try {
      final directory = await company.directory();
      if (_disposed) return;
      final entry = directory.companies
          .where((e) => e.namespace == last.entry.namespace)
          .firstOrNull;
      if (entry == null) {
        _lookups.remove(id);
      } else {
        _lookups[id] = (entry: entry, at: _clock.now());
      }
    } on ApiException catch (failure) {
      _lookupFailures[id] = failure;
    } finally {
      _lookingUp.remove(id);
      if (!_disposed) notifyListeners();
    }
  }

  Countdown? countdown(String id) => _countdowns[id];

  TextEditingController pasted(String id) =>
      _pasted.putIfAbsent(id, TextEditingController.new);

  ApiException? failure(String id) => _failures[id];

  bool tooLarge(String id) => _tooLarge.contains(id);

  Hold? hold(String id) => _holds[id];

  /// Whether a file or a verdict for this case is on its way.
  bool submitting(String id) => _submitting == id;

  /// Whether the reasons for a rejection or a refusal are shown for this case.
  bool rejecting(String id) => _rejecting.contains(id);

  RejectionReason? reason(String id) => _reasons[id];

  RefusalReason? refusalReason(String id) => _refusalReasons[id];

  /// Whether [failure] is about refusing this request.
  bool refusalFailed(String id) => _refusing.contains(id);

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
      if (slot.briefing case final judged?)
        DeskJudged(judged, atGate: false)
      else if (slot.request case final request?)
        DeskRequest(request),
  ];

  Iterable<DeskCase> get _noticeCases => [
    if (notice case final notice?) DeskNotice(notice),
  ];

  Iterable<DeskCase> get _complaintCases => complaints.map(DeskComplaint.new);

  Iterable<DeskCase> get _gateCases => [
    for (final slot in gate)
      if (slot.briefing case final judged?)
        DeskJudged(judged, atGate: true)
      else if (slot.connection case final connection?)
        DeskConnection(connection),
  ];

  List<DeskCase> get _cases => [
    ..._noticeCases,
    ..._complaintCases,
    ..._counterCases,
    ..._gateCases,
  ];

  DeskCase? _find(String id) => _cases.where((c) => c.id == id).firstOrNull;

  void open(DeskCase item) {
    _openCase = item;
    _done = null;
    // A done one is not dismissed: it is said again if its number gets lost.
    if (item is DeskNotice && !item.data.revoked) _noticeOpened = item.id;
    notifyListeners();
  }

  void close() {
    final open = _openCase;
    if (open == null) return;
    _openCase = null;
    final atGate = switch (open) {
      DeskConnection() => true,
      DeskJudged(:final atGate) => atGate,
      DeskRequest() || DeskComplaint() || DeskNotice() => false,
    };
    final column = atGate
        ? _gateCases
        : [..._noticeCases, ..._complaintCases, ..._counterCases];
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

  void chooseRefusalReason(String id, RefusalReason reason) {
    _refusalReasons[id] = reason;
    notifyListeners();
  }

  /// Takes over what the server said. The company model also reports changes
  /// of its own, which must not restart the countdowns.
  void _follow() {
    final view = company.feed.data?.company;
    if (identical(view, _view)) return;
    final wasBlocked = blocked;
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
    if (view.desk?.notice?.revoked ?? false) _noticeOpened = null;
    _followHalftime(view.game);
    _followRoundEnd();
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
    // Kept as long as its case is open, on the desk or in sight.
    bool closed(String id) => !ids.contains(id) && id != _openCase?.id;
    _lookups.removeWhere((id, _) => closed(id));
    _lookupFailures.removeWhere((id, _) => closed(id));
    for (final item in cases) {
      if (item.remaining case final remaining?) {
        (_countdowns[item.id] ??= _newCountdown(
          item,
        )).show(remaining, paused: blocked);
      }
    }
    // What the server says about the open case is newer than what was opened.
    if (_openCase case final open?) _openCase = _find(open.id) ?? open;

    if (wasBlocked && !blocked) {
      _holds.removeWhere((_, hold) => hold == Hold.paused || hold == Hold.held);
      bool refusedForPause(Object _, ApiException failure) => switch (failure) {
        RefusedException(code: ApiErrorCode.actionNotPossible) => true,
        _ => false,
      };
      _failures.removeWhere(refusedForPause);
      _checkFailures.removeWhere(refusedForPause);
      _hintFailures.clear();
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
          // What has been judged is no news; an urgent notice has its own.
          if (item is! DeskJudged &&
              item is! DeskNotice &&
              !known.contains(item.id))
            item,
      ]);
    }
    (_known ??= {}).addAll(ids);

    if (view.desk == null) _done = null;
    notifyListeners();
  }

  /// Outside a round there is nothing to work on: the open case closes, so that
  /// what comes after is seen. What was entered for a complaint stays.
  void _followRoundEnd() {
    if (roundRunning) {
      _roundClosedCase = null;
      return;
    }
    _done = null;
    _failures.clear();
    _holds.clear();
    _checkFailures.clear();
    final open = _openCase;
    if (open == null) return;
    _roundClosedCase = (
      complaint: open is DeskComplaint,
      notice: open is DeskNotice && _isOpen(open.data),
      unsent: openUnsent,
    );
    _openCase = null;
    _returnTo = null;
  }

  void _endHalftime() {
    _halftimeDue = false;
    _halftimeTimer?.cancel();
    _halftimeTimer = null;
  }

  void _followHalftime(GameStatus game) {
    final round = game.round;
    if (game.state != GameState.round || round == null) {
      _endHalftime();
      _awaitingHalftime = false;
      _untilHalftime.show(null);
      _halftimeRound = null;
      return;
    }
    if (round.number != _halftimeRound) _awaitingHalftime = false;
    _halftimeRound = round.number;
    if (round.untilHalftime case final left?) {
      _awaitingHalftime = _awaitingHalftime || left > Duration.zero;
      _untilHalftime.show(left, paused: round.paused);
    } else {
      // The server's clock may be a moment ahead of this one.
      final left = _untilHalftime.value;
      if (left != null && left <= _clockLag) _announceHalftime();
      _awaitingHalftime = false;
      _untilHalftime.show(null);
    }
  }

  void _reachHalftime() {
    if (_untilHalftime.value == Duration.zero) _announceHalftime();
  }

  /// Only for a device that saw it coming.
  void _announceHalftime() {
    if (!_awaitingHalftime) return;
    _awaitingHalftime = false;
    _halftimeDue = true;
    notifyListeners();
  }

  /// Called once the desk can be seen; the notice stays from now on.
  void showHalftime() {
    if (_disposed || !_halftimeDue) return;
    _halftimeDue = false;
    _halftimeTimer?.cancel();
    _halftimeTimer = Timer(_halftimeNotice, () {
      _halftimeTimer = null;
      notifyListeners();
    });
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
    if (item == null || (item is! DeskRequest && item is! DeskComplaint)) {
      return;
    }
    final id = item.id;
    final problem = checkUpload(bytes, expected: isDerCertificate);
    final hold = problem == UploadProblem.privateKey
        ? null
        : openCaseGone
        ? Hold.gone
        : held
        ? Hold.held
        : paused
        ? Hold.paused
        : company.busy
        ? Hold.busy
        : null;
    _done = null;
    // What was wrong with a refusal is not to show up at the file input.
    if (_refusing.remove(id)) _failures.remove(id);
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
      (token) => _api.issueCertificate(token, id, base64Encode(bytes)),
    );
  }

  /// Refuses the open request.
  Future<void> refuse() async {
    final item = _openCase;
    if (item is! DeskRequest || openCaseGone || blocked || company.busy) return;
    final reason = _refusalReasons[item.id];
    if (reason == null) return;
    _done = null;
    _failures.remove(item.id);
    _holds.remove(item.id);
    _tooLarge.remove(item.id);
    _refusing.add(item.id);
    notifyListeners();
    await _send(
      item,
      (token) => _api.refuseRequest(
        token,
        RefuseRequestRequest(caseId: item.id, reason: reason),
      ),
      refused: true,
    );
  }

  /// Gives the verdict on the open connection request.
  Future<void> judge(Decision decision) async {
    final item = _openCase;
    if (item is! DeskConnection || openCaseGone || blocked || company.busy) {
      return;
    }
    final reason = decision == Decision.reject ? _reasons[item.id] : null;
    if (decision == Decision.reject && reason == null) return;
    _done = null;
    _failures.remove(item.id);
    notifyListeners();
    await _send(
      item,
      (token) => _api.gateVerdict(
        token,
        GateVerdictRequest(caseId: item.id, decision: decision, reason: reason),
      ),
      decision: decision,
    );
  }

  /// How long no further hint can be bought, so that a second click does not
  /// buy the next level too.
  static const _hintPause = Duration(milliseconds: 500);
  Timer? _hintTimer;

  bool get hintsLocked => _hintTimer?.isActive ?? false;

  /// The level last asked for on each case, and why it was not bought.
  final _hintFailures = <String, (int, ApiException)>{};

  /// Nothing to say once the level is there, for example bought by the partner.
  ApiException? hintFailure(String id, Hints hints) =>
      switch (_hintFailures[id]) {
        (final level, final failure) when level > hints.texts.length => failure,
        _ => null,
      };

  /// Buys the level that follows the ones [hints] shows.
  Future<void> buyHint(String id, Hints hints) async {
    if (blocked || company.busy || hintsLocked) return;
    final level = hints.texts.length + 1;
    _hintFailures.remove(id);
    final failure = await company.send(
      (token) => _api.buyHint(token, BuyHintRequest(caseId: id, level: level)),
    );
    if (_disposed) return;
    if (failure == null) {
      _hintTimer = Timer(_hintPause, notifyListeners);
    } else {
      _hintFailures[id] = (level, failure);
    }
    notifyListeners();
  }

  /// Closes a judged briefing case, so that its place is filled again.
  Future<void> closeBriefing(String id) async {
    if (company.busy) return;
    // Already closed by the other device.
    if (_find(id) == null) return close();
    _failures.remove(id);
    final failure = await company.send(
      (token) => _api.closeBriefing(token, id),
    );
    if (_disposed) return;
    if (failure != null) {
      _failures[id] = failure;
      notifyListeners();
    } else if (_openCase?.id == id) {
      close();
    }
  }

  Future<void> _send(
    DeskCase item,
    Future<CompanyView> Function(String token) request, {
    Decision? decision,
    bool refused = false,
  }) async {
    final id = item.id;
    _submitting = id;
    final failure = await company.send(request);
    if (_disposed) return;
    _submitting = null;
    _holds.removeWhere((_, hold) => hold == Hold.busy);
    // A refusal leaves no doubt about what was entered: it wasn't sent.
    if (!refused) {
      failure is NoConnectionException
          ? _unanswered.add(id)
          : _unanswered.remove(id);
    }
    // A replacement with defects is answered with the complaint still open.
    final rejected = item is DeskComplaint && _find(id) != null;
    if (failure != null) {
      // After the round there is nothing left to say it at.
      if (roundRunning) _failures[id] = failure;
    } else if (_find(id) is DeskJudged) {
      // A briefing case stays open with its resolution.
      _pasted[id]?.clear();
    } else if (!rejected) {
      _done = (closed: item, decision: decision, refused: refused);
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
    _roundClosedCase = null;
    _submitting = _returnTo = _noticeOpened = null;
    _holds.clear();
    _unanswered.clear();
    _urgent.clear();
    _arrivals = const [];
    _noticeTimer?.cancel();
    _endHalftime();
    _halftimeRound = null;
    _awaitingHalftime = false;
    _untilHalftime.show(null);
    _failures.clear();
    _hintFailures.clear();
    _tooLarge.clear();
    _outcomes.clear();
    _gateOutcomes.clear();
    _rejecting.clear();
    _reasons.clear();
    _refusalReasons.clear();
    _refusing.clear();
    _lookups.clear();
    _lookupFailures.clear();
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
    _hintTimer?.cancel();
    _halftimeTimer?.cancel();
    _untilHalftime.dispose();
    for (final countdown in _countdowns.values) {
      countdown.dispose();
    }
    for (final controller in _pasted.values) {
      controller.dispose();
    }
    super.dispose();
  }
}

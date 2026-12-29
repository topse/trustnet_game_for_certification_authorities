import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../server/api_client.dart';
import '../server/view_feed.dart';
import '../services.dart';

/// What the company view shows; without [company] it offers to join one.
typedef CompanyData = ({JoinOptions options, CompanyView? company});

/// The company view's state: the browser's session with its company and what
/// the server says about it.
class CompanyModel extends ChangeNotifier {
  CompanyModel() {
    feed = newFeed<CompanyData>(
      fetch: _fetch,
      roundOf: (data) => data.company?.game.round,
    )..addListener(_followFeed);
    _restore();
  }

  static const _tokenKey = 'companyToken';

  /// The company this device has seen onboarding and not yet acknowledged as
  /// operational.
  static const _noticeKey = 'onboardingNotice';

  final _api = di<TrustNetApi>();
  final _preferences = di<SharedPreferencesAsync>();

  late final ViewFeed<CompanyData> feed;

  String? _token;
  bool _disposed = false;

  /// A request of this company is on its way.
  bool get busy => _busy;
  bool _busy = false;
  bool _leaving = false;

  ApiException? get foundFailure => _foundFailure;
  ApiException? _foundFailure;

  ApiException? get joinFailure => _joinFailure;
  ApiException? _joinFailure;

  ApiException? get leaveFailure => _leaveFailure;
  ApiException? _leaveFailure;

  /// Why the last "Verstanden" on the briefings was not carried out.
  ApiException? get confirmFailure => _confirmFailure;
  ApiException? _confirmFailure;

  /// The company was just founded here; its data is shown once.
  bool get welcome => _welcome;
  bool _welcome = false;

  /// The server no longer knew this browser.
  bool get sessionLost => _sessionLost;
  bool _sessionLost = false;

  bool get codeShown => _codeShown;
  bool _codeShown = false;

  String? _noticeFor;
  bool _focusNotice = false;

  /// There is still a company to show.
  bool get joined => feed.data?.company != null;

  /// The company has become operational, and this device has not said it has
  /// read that.
  bool get operationalNotice {
    final company = feed.data?.company;
    return company != null &&
        company.onboarding.state == OnboardingState.completed &&
        company.slug == _noticeFor;
  }

  /// The notice about to appear is the answer to what was just done here.
  void focusNotice() => _focusNotice = true;

  /// Whether the notice should take the focus; only the first time.
  bool takeNoticeFocus() {
    final focus = _focusNotice;
    _focusNotice = false;
    return focus;
  }

  Future<void> dismissNotice() async {
    _noticeFor = null;
    notifyListeners();
    await _preferences.remove(_noticeKey);
  }

  /// Remembers that a company was not operational yet, so that the notice also
  /// reaches the partner's device and outlasts a reload.
  void _followFeed() {
    final company = feed.data?.company;
    final briefings = _briefingState(company);
    if (briefings != _briefings) {
      _briefings = briefings;
      _confirmFailure = null;
    }
    if (company != null &&
        company.onboarding.state != OnboardingState.completed &&
        company.slug != _noticeFor) {
      _noticeFor = company.slug;
      _preferences.setString(_noticeKey, company.slug);
    }
    notifyListeners();
  }

  Future<void> _restore() async {
    _noticeFor = await _preferences.getString(_noticeKey);
    _token = await _preferences.getString(_tokenKey);
    if (!_disposed) feed.start();
  }

  Future<CompanyData> _fetch() async {
    final options = await _api.joinOptions();
    final token = _token;
    if (token == null) return (options: options, company: null);
    try {
      return (options: options, company: await _api.company(token));
    } on RefusedException catch (refusal) {
      if (refusal.code != ApiErrorCode.unauthorized) rethrow;
      await _forget(token);
      return _fetch();
    }
  }

  Future<void> found(String name) => _enter(
    () => _api.found(name),
    welcome: true,
    onFailure: (failure) => _foundFailure = failure,
  );

  Future<void> join(String joinCode) => _enter(
    () => _api.join(joinCode),
    welcome: false,
    onFailure: (failure) => _joinFailure = failure,
  );

  Future<void> _enter(
    Future<CompanySession> Function() request, {
    required bool welcome,
    required void Function(ApiException failure) onFailure,
  }) async {
    if (_busy) return;
    _busy = true;
    _foundFailure = _joinFailure = _leaveFailure = null;
    notifyListeners();
    try {
      final session = await request();
      await _preferences.setString(_tokenKey, session.token);
      if (_disposed) return;
      _token = session.token;
      _welcome = welcome;
      _sessionLost = false;
      feed.put((options: feed.data!.options, company: session.view));
    } on ApiException catch (failure) {
      onFailure(failure);
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> leave() async {
    final token = _token;
    if (_busy || token == null) return;
    _busy = _leaving = true;
    _leaveFailure = null;
    notifyListeners();
    try {
      await _api.leave(token);
      await _forget(token);
      if (_disposed) return;
      feed.put((options: feed.data!.options, company: null));
    } on ApiException catch (failure) {
      _leaveFailure = failure;
    } finally {
      _busy = _leaving = false;
      if (!_disposed) notifyListeners();
    }
  }

  /// Sends a request in the company's name and shows the view it answers with.
  /// Returns why it failed; the caller says it next to its cause. Only call it
  /// while not [busy].
  Future<ApiException?> send(
    Future<CompanyView> Function(String token) request,
  ) async {
    final token = _token;
    if (token == null) {
      return const RefusedException(ApiErrorCode.unauthorized);
    }
    _busy = true;
    _leaveFailure = null;
    notifyListeners();
    try {
      final view = await request(token);
      if (!_disposed && _token == token) {
        feed.put((options: feed.data!.options, company: view));
      }
      return null;
    } on RefusedException catch (refusal) {
      if (refusal.code == ApiErrorCode.unauthorized) await _forget(token);
      // Whatever was refused, what is shown is probably outdated.
      if (!_disposed) await feed.refresh();
      return refusal;
    } on ApiException catch (failure) {
      return failure;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  /// As [send], for what is entered as one goes along: it neither makes the
  /// company [busy] nor waits for that. The caller keeps its own order.
  Future<ApiException?> sendQuietly(
    Future<CompanyView> Function(String token) request,
  ) async {
    final token = _token;
    if (token == null) {
      return const RefusedException(ApiErrorCode.unauthorized);
    }
    try {
      final view = await request(token);
      if (!_disposed && _token == token) {
        feed.put((options: feed.data!.options, company: view));
      }
      return null;
    } on RefusedException catch (refusal) {
      if (refusal.code == ApiErrorCode.unauthorized) await _forget(token);
      if (!_disposed) await feed.refresh();
      return refusal;
    } on ApiException catch (failure) {
      return failure;
    }
  }

  /// Asks for one signature check on the board of a side task.
  Future<SideTaskCheckResult> checkSideTaskSignature(
    SideTaskCheckRequest check,
  ) => _ask((token) => _api.checkSideTaskSignature(token, check));

  /// Asks for one checksum on the board of a side task.
  Future<SideTaskChecksum> sideTaskChecksum(SideTaskChecksumRequest request) =>
      _ask((token) => _api.sideTaskChecksum(token, request));

  /// What a failure to confirm the briefings belongs to.
  String? _briefings;

  static String _briefingState(CompanyView? company) =>
      '${company?.slug} ${company?.game.state.name} '
      '${company?.game.round?.number} ${company?.unreadBriefings}';

  /// Confirms the briefings up to [round], the latest one the player has in
  /// front of them.
  Future<void> confirmBriefings(int round) async {
    if (_busy) return;
    _confirmFailure = null;
    final before = _briefings;
    final failure = await send((token) => _api.confirmBriefings(token, round));
    if (_disposed || _briefings != before) return;
    _confirmFailure = failure;
    notifyListeners();
  }

  /// A refusal must not fetch the view again: that would ask for the
  /// settlements anew, again and again.
  Future<SettlementsView> settlements() =>
      _ask(_api.settlements, refreshOnRefusal: false);

  Future<DirectoryView> directory() => _ask(_api.directory);

  /// Asks for the values of one signature check. A completed one also changes
  /// the case's list of results, which is fetched then.
  Future<SignatureSteps> checkSignature(SignatureCheckRequest check) async {
    final steps = await _ask((token) => _api.signatureCheck(token, check));
    if (check.completed && !_disposed) await feed.refresh();
    return steps;
  }

  /// Asks for something in the company's name that is not its view.
  Future<T> _ask<T>(
    Future<T> Function(String token) request, {
    bool refreshOnRefusal = true,
  }) async {
    final token = _token;
    if (token == null) {
      throw const RefusedException(ApiErrorCode.unauthorized);
    }
    try {
      return await request(token);
    } on RefusedException catch (refusal) {
      if (refusal.code == ApiErrorCode.unauthorized) await _forget(token);
      // Whatever was refused, what is shown is probably outdated.
      final refresh =
          refreshOnRefusal || refusal.code == ApiErrorCode.unauthorized;
      if (refresh && !_disposed) await feed.refresh();
      rethrow;
    }
  }

  /// Gives up the [refused] token, unless another one has taken its place here or
  /// in another tab.
  Future<void> _forget(String refused) async {
    final stored = await _preferences.getString(_tokenKey);
    if (_token != refused) return;
    if (stored != null && stored != refused) {
      _token = stored;
      return;
    }
    _token = null;
    _welcome = _codeShown = false;
    // While leaving, the live channel may bring the refusal before the answer.
    _sessionLost = !_leaving;
    await _preferences.remove(_tokenKey);
  }

  void dismissWelcome() {
    _welcome = false;
    notifyListeners();
  }

  void toggleCode() {
    _codeShown = !_codeShown;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    feed.dispose();
    super.dispose();
  }
}

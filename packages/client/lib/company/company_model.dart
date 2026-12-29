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
    )..addListener(notifyListeners);
    _restore();
  }

  static const _tokenKey = 'companyToken';

  final _api = di<TrustNetApi>();
  final _preferences = di<SharedPreferencesAsync>();

  late final ViewFeed<CompanyData> feed;

  String? _token;
  bool _disposed = false;

  /// A request to found, join or leave is on its way.
  bool get busy => _busy;
  bool _busy = false;

  ApiException? get foundFailure => _foundFailure;
  ApiException? _foundFailure;

  ApiException? get joinFailure => _joinFailure;
  ApiException? _joinFailure;

  ApiException? get leaveFailure => _leaveFailure;
  ApiException? _leaveFailure;

  /// The company was just founded here; its data is shown once.
  bool get welcome => _welcome;
  bool _welcome = false;

  /// The server no longer knew this browser.
  bool get sessionLost => _sessionLost;
  bool _sessionLost = false;

  bool get codeShown => _codeShown;
  bool _codeShown = false;

  Future<void> _restore() async {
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
    _busy = true;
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
      _busy = false;
      if (!_disposed) notifyListeners();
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
    _sessionLost = !_busy;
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

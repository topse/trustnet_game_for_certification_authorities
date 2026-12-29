import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../server/api_client.dart';
import '../server/view_feed.dart';
import '../services.dart';

/// What the console shows; without [view] it asks for the password.
typedef ConsoleData = ({ConsoleView? view});

/// The console's state: the facilitator's session and what the server says.
class ConsoleModel extends ChangeNotifier {
  ConsoleModel() {
    feed = newFeed<ConsoleData>(
      fetch: _fetch,
      roundOf: (data) => data.view?.game.round,
    )..addListener(_followFeed);
    _restore();
  }

  static const _tokenKey = 'consoleToken';

  final _api = di<TrustNetApi>();
  final _preferences = di<SharedPreferencesAsync>();

  /// A second click must not take the step that appears in the first one's place.
  static const _stepPause = Duration(milliseconds: 500);

  late final ViewFeed<ConsoleData> feed;

  String? _token;
  Timer? _pause;
  bool _disposed = false;

  /// A request of the facilitator is on its way.
  bool get busy => _busy;
  bool _busy = false;

  /// No step can be taken right now.
  bool get stepsDisabled => _busy || (_pause?.isActive ?? false);

  /// Why the last login or step was not carried out.
  ApiException? get failure => _failure;
  ApiException? _failure;

  /// Why the settings were not changed.
  ApiException? get settingsFailure => _settingsFailure;
  ApiException? _settingsFailure;

  /// Why the last request about the addresses was not carried out.
  ApiException? get addressFailure => _addressFailure;
  ApiException? _addressFailure;

  /// Why the last request about a company was not carried out.
  ({String slug, ApiException failure})? get companyFailure => _companyFailure;
  ({String slug, ApiException failure})? _companyFailure;

  /// The server no longer knew this browser.
  bool get sessionLost => _sessionLost;
  bool _sessionLost = false;

  Future<void> _restore() async {
    _token = await _preferences.getString(_tokenKey);
    if (!_disposed) feed.start();
  }

  Future<ConsoleData> _fetch() async {
    final token = _token;
    if (token == null) return (view: null);
    try {
      return (view: await _api.console(token));
    } on RefusedException catch (refusal) {
      if (refusal.code != ApiErrorCode.unauthorized) rethrow;
      await _forget(token);
      return _fetch();
    }
  }

  void _followFeed() {
    // Without a view, a fetch doesn't reach the server and proves nothing.
    if (!feed.connectionLost && feed.data?.view != null) {
      if (_failure is NoConnectionException) _failure = null;
      if (_addressFailure is NoConnectionException) _addressFailure = null;
      if (_settingsFailure is NoConnectionException) {
        _settingsFailure = null;
      }
      if (_companyFailure?.failure is NoConnectionException) {
        _companyFailure = null;
      }
    }
    notifyListeners();
  }

  Future<void> logIn(String password) => _request((_) async {
    final session = await _api.logInToConsole(password);
    await _preferences.setString(_tokenKey, session.token);
    _token = session.token;
    _sessionLost = false;
    return session.view;
  }, onFailure: (failure) => _failure = failure);

  /// [round] says which one [GameAction.startNextRound] starts.
  Future<void> act(GameAction action, {int? round}) async {
    if (stepsDisabled) return;
    final showsNext = action == GameAction.showNextStep;
    // So that a second console does not make the projection skip a step.
    final shownStep = showsNext ? feed.data?.view?.settlement?.step : null;
    await _request(
      (token) async {
        final view = await _api.act(
          _signedIn(token),
          action,
          shownStep: shownStep,
          round: round,
        );
        if (!_disposed) _pause = Timer(_stepPause, notifyListeners);
        return view;
      },
      onFailure: (failure) {
        // Someone else has moved on; the fresh view says where to.
        final overtaken =
            showsNext &&
            failure is RefusedException &&
            failure.code == ApiErrorCode.actionNotPossible;
        if (!overtaken) _failure = failure;
      },
    );
  }

  Future<void> selectAttack(String id) => _request(
    (token) => _api.selectAttack(_signedIn(token), id),
    onFailure: (failure) => _failure = failure,
  );

  Future<void> changeSettings(GameSettings settings) => _request(
    (token) => _api.changeSettings(_signedIn(token), settings),
    onFailure: (failure) => _settingsFailure = failure,
  );

  Future<void> holdCompany(String slug, {required bool held}) => _request(
    (token) => _api.holdCompany(
      _signedIn(token),
      HoldCompanyRequest(slug: slug, held: held),
    ),
    onFailure: (failure) => _companyFailure = (slug: slug, failure: failure),
  );

  Future<HistoryView> history() async {
    final token = _token;
    try {
      return await _api.history(_signedIn(token));
    } on RefusedException catch (refusal) {
      if (refusal.code == ApiErrorCode.unauthorized) {
        await _forget(token);
        if (!_disposed) await feed.refresh();
      }
      rethrow;
    }
  }

  Future<void> selectAddress(String address) => _request(
    (token) => _api.selectAddress(_signedIn(token), address),
    onFailure: (failure) => _addressFailure = failure,
  );

  Future<void> refreshAddresses() => _request(
    (token) => _api.refreshAddresses(_signedIn(token)),
    onFailure: (failure) => _addressFailure = failure,
  );

  Future<void> resetOnboarding(String slug) => _request(
    (token) => _api.resetOnboarding(_signedIn(token), slug),
    onFailure: (failure) => _companyFailure = (slug: slug, failure: failure),
  );

  void forgetCompanyFailure() {
    _companyFailure = null;
    notifyListeners();
  }

  String _signedIn(String? token) =>
      token ?? (throw const RefusedException(ApiErrorCode.unauthorized));

  /// Sends one request at a time, with the token it was started with.
  Future<void> _request(
    Future<ConsoleView> Function(String? token) send, {
    required void Function(ApiException failure) onFailure,
  }) async {
    if (_busy) return;
    _busy = true;
    _failure = _addressFailure = _settingsFailure = null;
    _companyFailure = null;
    notifyListeners();
    final token = _token;
    try {
      final view = await send(token);
      if (!_disposed) feed.put((view: view));
    } on RefusedException catch (refusal) {
      if (refusal.code == ApiErrorCode.unauthorized) {
        await _forget(token);
      } else {
        onFailure(refusal);
      }
      if (!_disposed) await feed.refresh();
    } on NoConnectionException catch (failure) {
      onFailure(failure);
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  /// Gives up the [refused] token, unless another one has taken its place here or
  /// in another tab.
  Future<void> _forget(String? refused) async {
    final stored = await _preferences.getString(_tokenKey);
    if (_token != refused) return;
    if (stored != null && stored != refused) {
      _token = stored;
      return;
    }
    _token = null;
    _sessionLost = true;
    await _preferences.remove(_tokenKey);
  }

  @override
  void dispose() {
    _disposed = true;
    _pause?.cancel();
    feed.dispose();
    super.dispose();
  }
}

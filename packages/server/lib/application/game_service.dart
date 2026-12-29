import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../domain/game/game.dart';
import 'certificate_details.dart';

/// All addresses under which the server can be reached in the network, and the
/// one most likely to be right.
typedef GameAddresses = ({List<String> all, String preselected});

/// Looks up the addresses the computer has now.
typedef AddressLookup = Future<GameAddresses> Function();

/// The use cases of the server: what companies, projection and console can ask
/// for. Every refused request throws a [Refusal].
class GameService {
  GameService({
    required Clock clock,
    required Random random,
    required this.password,
    required GameAddresses addresses,
    required this._findAddresses,
    required Authorities authorities,
    GameConfig config = const GameConfig(),
  }) : _random = random,
       _gameAddresses = addresses.all,
       _selectedAddress = addresses.preselected,
       _game = Game(
         clock: clock,
         random: random,
         authorities: authorities,
         config: config,
       );

  /// The console's password.
  final String password;

  final AddressLookup _findAddresses;
  List<String> _gameAddresses;
  String _selectedAddress;
  final Random _random;
  final Game _game;

  final Map<String, Company> _companyTokens = {};
  final Set<String> _consoleTokens = {};

  final _changes = StreamController<void>.broadcast();

  /// Ends the running round when its time is up.
  Timer? _roundEnd;

  /// Says that some view is different now, without saying which or how.
  Stream<void> get changes => _changes.stream;

  Future<void> close() {
    _roundEnd?.cancel();
    return _changes.close();
  }

  CompanySession found(String name) {
    final company = _game.found(name);
    _changes.add(null);
    return _openSession(company);
  }

  CompanySession join(String joinCode) {
    final session = _openSession(_game.companyWithJoinCode(joinCode));
    _changes.add(null);
    return session;
  }

  /// Signs the device with this [token] out of its company.
  void leave(String? token) {
    final company = _companyTokens.remove(token) ?? _unauthorized();
    if (!_companyTokens.containsValue(company)) _game.abandon(company);
    _changes.add(null);
  }

  CompanyView companyView(String? token) => _viewOf(_companyOf(token));

  /// Takes the file with the request for the company's CA.
  CompanyView submitCaRequest(String? token, List<int> file) {
    final company = _companyOf(token);
    _endRoundIfTimeUp();
    _game.submitCaRequest(company, file);
    _changes.add(null);
    return _viewOf(company);
  }

  CompanyView confirmCaImport(String? token, String fingerprint) {
    final company = _companyOf(token);
    _endRoundIfTimeUp();
    _game.confirmCaImport(company, fingerprint);
    _changes.add(null);
    return _viewOf(company);
  }

  DirectoryView directoryView(String? token) {
    final own = _companyOf(token);
    return DirectoryView(
      root: certificateDetails(_game.rootCertificate),
      companies: [
        for (final listing in _game.directory)
          DirectoryEntry(
            name: listing.name,
            namespace: listing.namespace,
            certificate: certificateDetails(listing.certificate),
            own: listing.slug == own.slug,
          ),
      ],
    );
  }

  ProjectionView projectionView() {
    _endRoundIfTimeUp();
    return ProjectionView(
      gameAddress: _selectedAddress,
      companies: _summaries(),
      game: _game.status,
    );
  }

  ConsoleSession logInToConsole(String enteredPassword) {
    if (enteredPassword != password) {
      throw const Refusal(ApiErrorCode.wrongPassword);
    }
    final token = _newToken();
    _consoleTokens.add(token);
    return ConsoleSession(token: token, view: _consoleView());
  }

  ConsoleView consoleView(String? token) {
    _requireConsole(token);
    return _consoleView();
  }

  ConsoleView act(String? token, GameAction action) {
    _requireConsole(token);
    _endRoundIfTimeUp();
    _game.apply(action);
    _scheduleRoundEnd();
    _changes.add(null);
    return _consoleView();
  }

  ConsoleView selectAddress(String? token, String address) {
    _requireConsole(token);
    if (!_gameAddresses.contains(address)) {
      throw const Refusal(ApiErrorCode.unknownAddress);
    }
    _selectedAddress = address;
    _changes.add(null);
    return _consoleView();
  }

  ConsoleView resetOnboarding(String? token, String slug) {
    _requireConsole(token);
    _endRoundIfTimeUp();
    _game.resetOnboarding(slug);
    _changes.add(null);
    return _consoleView();
  }

  /// Looks for the addresses again, as the network may have changed since the
  /// start.
  Future<ConsoleView> refreshAddresses(String? token) async {
    _requireConsole(token);
    final found = await _findAddresses();
    _gameAddresses = found.all;
    if (!_gameAddresses.contains(_selectedAddress)) {
      _selectedAddress = found.preselected;
    }
    _changes.add(null);
    return _consoleView();
  }

  Company _companyOf(String? token) => _companyTokens[token] ?? _unauthorized();

  int _deviceCount(Company company) =>
      _companyTokens.values.where((other) => other == company).length;

  void _requireConsole(String? token) {
    if (!_consoleTokens.contains(token)) _unauthorized();
  }

  void _endRoundIfTimeUp() {
    if (_game.endRoundIfTimeUp()) _changes.add(null);
  }

  void _scheduleRoundEnd() {
    _roundEnd?.cancel();
    final left = _game.remaining;
    if (left == null || _game.isPaused) return;
    _roundEnd = Timer(left, () {
      _endRoundIfTimeUp();
      // The timer may run a moment ahead of the clock.
      _scheduleRoundEnd();
    });
  }

  ConsoleView _consoleView() {
    _endRoundIfTimeUp();
    return ConsoleView(
      game: _game.status,
      possibleActions: _game.possibleActions,
      gameAddresses: _gameAddresses,
      selectedAddress: _selectedAddress,
      companies: [
        for (final company in _game.companies)
          ConsoleCompany(
            name: company.name,
            slug: company.slug,
            joinCode: company.joinCode,
            deviceCount: _deviceCount(company),
            operational: company.operational,
            onboardingResettable: _game.onboardingResettable(company),
          ),
      ],
    );
  }

  CompanySession _openSession(Company company) {
    final token = _newToken();
    _companyTokens[token] = company;
    return CompanySession(token: token, view: _viewOf(company));
  }

  CompanyView _viewOf(Company company) {
    _endRoundIfTimeUp();
    return CompanyView(
      name: company.name,
      slug: company.slug,
      namespace: company.namespace,
      joinCode: company.joinCode,
      vanishesOnLeaving:
          _game.abandonedCompaniesVanish && _deviceCount(company) == 1,
      onboarding: _onboardingOf(company),
      game: _game.status,
    );
  }

  OnboardingView _onboardingOf(Company company) {
    final pending = company.pendingCa;
    return OnboardingView(
      state: company.onboarding,
      submissionPossible: _game.onboardingPossible(company),
      issued: company.onboarding != OnboardingState.signed || pending == null
          ? null
          : IssuedCa(
              root: certificateDetails(_game.rootCertificate),
              certificate: certificateDetails(pending.certificate),
              nameChanged: pending.nameChanged,
            ),
    );
  }

  List<CompanySummary> _summaries() => [
    for (final company in _game.companies)
      CompanySummary(name: company.name, operational: company.operational),
  ];

  String _newToken() =>
      base64Url.encode(List.generate(32, (_) => _random.nextInt(256)));

  Never _unauthorized() => throw const Refusal(ApiErrorCode.unauthorized);
}

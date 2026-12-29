import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide SignatureSteps;
import 'package:trustnet_shared/trustnet_shared.dart'
    as shared
    show SignatureSteps;

import '../domain/catalog/gate_entries.dart';
import '../domain/game/game.dart' hide ConnectionCase;
import '../domain/scoring/network_trust.dart';
import 'case_resolution.dart';
import 'certificate_details.dart';
import 'desk_view.dart';
import 'settlement_views.dart';
import 'signature_steps.dart';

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
    required KeySource keys,
    GameConfig config = const GameConfig(),
  }) : _random = random,
       _gameAddresses = addresses.all,
       _selectedAddress = addresses.preselected,
       _game = Game(
         clock: clock,
         random: random,
         authorities: authorities,
         keys: keys,
         config: config,
       ) {
    _keyArrivals = keys.arrivals.listen((_) => _advance());
  }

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

  /// Fires when the game has something to do next.
  Timer? _nextEvent;

  /// A place may have been waiting for a key.
  late final StreamSubscription<void> _keyArrivals;

  /// Says that some view is different now, without saying which or how.
  Stream<void> get changes => _changes.stream;

  /// Requests still being answered afterwards are neither announced nor do
  /// they schedule anything.
  Future<void> close() async {
    final changesClosed = _changes.close();
    _nextEvent?.cancel();
    await _keyArrivals.cancel();
    await changesClosed;
  }

  CompanySession found(String name) {
    final company = _game.found(name);
    _notify();
    return _openSession(company);
  }

  CompanySession join(String joinCode) {
    final session = _openSession(_game.companyWithJoinCode(joinCode));
    _notify();
    return session;
  }

  /// Signs the device with this [token] out of its company.
  void leave(String? token) {
    final company = _companyTokens.remove(token) ?? _unauthorized();
    if (!_companyTokens.containsValue(company)) _game.abandon(company);
    _notify();
  }

  CompanyView companyView(String? token) => _viewOf(_companyOf(token));

  /// Takes the file with the request for the company's CA.
  CompanyView submitCaRequest(String? token, List<int> file) {
    final company = _companyOf(token);
    _advance();
    _game.submitCaRequest(company, file);
    _announce();
    return _viewOf(company);
  }

  CompanyView confirmCaImport(String? token, String fingerprint) {
    final company = _companyOf(token);
    _advance();
    _game.confirmCaImport(company, fingerprint);
    _announce();
    return _viewOf(company);
  }

  /// Takes the certificate a company has issued for a request at its counter.
  CompanyView issueCertificate(String? token, String caseId, List<int> file) {
    final company = _companyOf(token);
    _advance();
    _game.issueCertificate(company, caseId, file);
    _announce();
    return _viewOf(company);
  }

  /// The verdict of a company on a connection request.
  CompanyView judgeConnection(
    String? token,
    String caseId,
    Decision decision,
    RejectionReason? reason,
  ) {
    final company = _companyOf(token);
    _advance();
    _game.judgeConnection(company, caseId, decision, reason);
    _announce();
    return _viewOf(company);
  }

  /// The company has read the briefings up to that of the [round].
  CompanyView confirmBriefings(String? token, int round) {
    final company = _companyOf(token);
    _advance();
    _game.confirmBriefings(company, round);
    _announce();
    return _viewOf(company);
  }

  /// The company has read what a briefing case was about.
  CompanyView closeBriefing(String? token, String caseId) {
    final company = _companyOf(token);
    _advance();
    _game.closeBriefing(company, caseId);
    _announce();
    return _viewOf(company);
  }

  SettlementsView settlements(String? token) {
    final company = _companyOf(token);
    _advance();
    if (_game.status.state == GameState.round) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    return settlementsView(_game.scores, company);
  }

  /// Checks one signature at the gate. A finished check is kept with the case
  /// and shown to all devices of the company.
  shared.SignatureSteps checkSignature(
    String? token,
    SignatureCheckRequest request,
  ) {
    final company = _companyOf(token);
    _advance();
    final (:signature, :steps) = _game.checkSignature(
      company,
      request.caseId,
      certificate: request.certificate,
      keyOrigin: request.keyOrigin,
      keyCertificate: request.keyCertificate,
      completed: request.completed,
    );
    if (request.completed) _announce();
    return signatureStepsView(signature, steps);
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
    _advance();
    return ProjectionView(
      gameAddress: _selectedAddress,
      companies: _summaries(),
      game: _game.status,
      trust: rounded(_game.scores.trust.now),
      handledCases: _game.scores.handledCases,
      settlement: projectedSettlement(_game),
      standings: finalStandings(_game),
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

  /// See [Game.apply].
  ConsoleView act(
    String? token,
    GameAction action, {
    SettlementStep? shownStep,
  }) {
    _requireConsole(token);
    _advance();
    _game.apply(action, shownStep: shownStep);
    _announce();
    return _consoleView();
  }

  /// Chooses what the projection explains as the attack of the round.
  ConsoleView selectAttack(String? token, String attack) {
    _requireConsole(token);
    _advance();
    _game.featureAttack(attack);
    _announce();
    return _consoleView();
  }

  ConsoleView selectAddress(String? token, String address) {
    _requireConsole(token);
    if (!_gameAddresses.contains(address)) {
      throw const Refusal(ApiErrorCode.unknownAddress);
    }
    _selectedAddress = address;
    _notify();
    return _consoleView();
  }

  ConsoleView resetOnboarding(String? token, String slug) {
    _requireConsole(token);
    _advance();
    _game.resetOnboarding(slug);
    _announce();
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
    _notify();
    return _consoleView();
  }

  Company _companyOf(String? token) => _companyTokens[token] ?? _unauthorized();

  int _deviceCount(Company company) =>
      _companyTokens.values.where((other) => other == company).length;

  void _requireConsole(String? token) {
    if (!_consoleTokens.contains(token)) _unauthorized();
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  /// Does what is due and tells the others if that changed anything.
  void _advance() {
    if (_game.advance()) _notify();
    _scheduleNextEvent();
  }

  /// After a request that changed something: does what follows from it and
  /// tells the others, once for both.
  void _announce() {
    _game.advance();
    _scheduleNextEvent();
    _notify();
  }

  void _scheduleNextEvent() {
    _nextEvent?.cancel();
    if (_changes.isClosed) return;
    final left = _game.untilNextEvent;
    // A timer may run a moment ahead of the clock; then this schedules again.
    _nextEvent = left == null ? null : Timer(left, _advance);
  }

  ConsoleView _consoleView() {
    _advance();
    return ConsoleView(
      game: _game.status,
      possibleActions: _game.possibleActions,
      gameAddresses: _gameAddresses,
      selectedAddress: _selectedAddress,
      companies: [
        for (final company in _game.companies) _consoleCompany(company),
      ],
      trust: rounded(_game.scores.trust.now),
      runningDamage: rounded(_game.scores.runningDamage),
      settlement: consoleSettlement(_game),
    );
  }

  ConsoleCompany _consoleCompany(Company company) {
    final counter = _counterRecordOf(company);
    final gate = _gateRecordOf(company);
    DeskTally tally(Desk desk, int open) {
      final (:right, :wrong, :expired) = _game.scores.tallyOf(company, desk);
      return DeskTally(
        right: right,
        wrong: wrong,
        expired: expired,
        open: open,
      );
    }

    return ConsoleCompany(
      name: company.name,
      slug: company.slug,
      joinCode: company.joinCode,
      deviceCount: _deviceCount(company),
      operational: company.operational,
      onboardingResettable: _game.onboardingResettable(company),
      counter: counter,
      gate: gate,
      counterTally: tally(Desk.counter, counter.open),
      gateTally: tally(Desk.gate, gate.open),
      points: _game.scores.pointsOf(company, withRunning: true),
      sinceLastVerdict: _game.sinceLastVerdict(company),
    );
  }

  CounterRecord _counterRecordOf(Company company) {
    final (:open, :expired, :issued) = _game.counterRecordOf(company);
    return CounterRecord(
      open: open,
      expired: expired,
      issued: [
        for (final certificate in issued.reversed)
          IssuedRecord(
            round: certificate.round,
            customerName: certificate.answered.request.customer.name,
            hostName: certificate.answered.request.hostName,
            defects: [
              for (final defect in certificate.defects)
                DefectNote(
                  text: issuedDefectTexts(company, certificate, [
                    defect,
                  ]).single,
                  effectiveFromRound: effectiveFromRound(defect),
                ),
            ],
            complaint: certificate.complaint,
          ),
      ],
    );
  }

  GateRecord _gateRecordOf(Company company) {
    final (:open, :expired, :verdicts) = _game.gateRecordOf(company);
    return GateRecord(
      open: open,
      expired: expired,
      verdicts: [
        for (final verdict in verdicts.reversed)
          GateVerdictRecord(
            round: verdict.connection.round,
            target: verdict.connection.target,
            source: switch (verdict.connection.source) {
              AttackSource(:final attack) => attack.title,
              NeighbourSource() => neighbourSourceName,
              StudentSource(:final issuer) => studentSourceName(issuer.name),
            },
            decision: verdict.decision,
            decisionRight: verdict.decisionRight,
            reasonRight: verdict.reasonRight,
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
    _advance();
    final issued = _game.issuedBriefings;
    return CompanyView(
      name: company.name,
      slug: company.slug,
      namespace: company.namespace,
      joinCode: company.joinCode,
      vanishesOnLeaving:
          _game.abandonedCompaniesVanish && _deviceCount(company) == 1,
      onboarding: _onboardingOf(company),
      game: _game.status,
      points: _game.scores.pointsOf(company),
      trust: rounded(_game.scores.trust.now),
      briefings: issued,
      unreadBriefings: [
        for (final briefing in issued)
          if (briefing.round > company.briefedUpTo) briefing.round,
      ],
      desk: deskView(_game, company),
      standings: finalStandings(_game),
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

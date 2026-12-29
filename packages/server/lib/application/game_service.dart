import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide SignatureSteps;
import 'package:trustnet_shared/trustnet_shared.dart'
    as shared
    show SignatureSteps;

import '../domain/game/game.dart' hide ConnectionCase;
import '../domain/scoring/network_trust.dart';
import '../domain/sidetasks/side_task_type.dart';
import 'certificate_details.dart';
import 'console_records.dart';
import 'desk_view.dart';
import 'history_view.dart';
import 'settlement_views.dart';
import 'signature_steps.dart';
import 'tutorial_view.dart';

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
    required List<SideTaskType> sideTaskTypes,
    required SideTaskDraws sideTaskDraws,
    GameConfig config = const GameConfig(),
  }) : _random = random,
       _gameAddresses = addresses.all,
       _selectedAddress = addresses.preselected,
       _game = Game(
         clock: clock,
         random: random,
         authorities: authorities,
         keys: keys,
         sideTaskTypes: sideTaskTypes,
         sideTaskDraws: sideTaskDraws,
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
  Game _game;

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
  CompanyView submitCaRequest(String? token, List<int> file) =>
      _change(token, (company) => _game.submitCaRequest(company, file));

  CompanyView confirmCaImport(String? token, String fingerprint) =>
      _change(token, (company) => _game.confirmCaImport(company, fingerprint));

  /// Checks what a company hands in for a step of the tutorial; the [file] is
  /// null for a step without one.
  TutorialResult submitTutorialStep(
    String? token,
    TutorialStep step,
    List<int>? file,
  ) {
    final company = _companyOf(token);
    _advance();
    final (:faults, :notes) = _game.submitTutorialStep(company, step, file);
    _announce();
    return TutorialResult(faults: faults, notes: notes, view: _viewOf(company));
  }

  /// A click or an answer at a workbench station.
  CompanyView useStation(String? token, StationRequest request) {
    return _change(token, (company) {
      final StationRequest(:station, :stage, :action, :answer) = request;
      switch ((action, answer)) {
        case (final action?, null):
          _game.actAtStation(company, station, action, stage: stage);
        case (null, final answer?):
          _game.answerAtStation(company, station, answer, stage: stage);
        case _:
          throw const Refusal(ApiErrorCode.invalidRequest);
      }
    });
  }

  /// Takes the certificate a company has issued for a request at its counter.
  CompanyView issueCertificate(String? token, String caseId, List<int> file) =>
      _change(
        token,
        (company) => _game.issueCertificate(company, caseId, file),
      );

  /// Takes the revocation list a company publishes.
  CompanyView publishRevocationList(String? token, List<int> file) =>
      _change(token, (company) => _game.publishRevocationList(company, file));

  /// The verdict "refuse" of a company on a request at its counter.
  CompanyView refuseRequest(
    String? token,
    String caseId,
    RefusalReason reason,
  ) =>
      _change(token, (company) => _game.refuseRequest(company, caseId, reason));

  /// The verdict of a company on a connection request.
  CompanyView judgeConnection(
    String? token,
    String caseId,
    Decision decision,
    RejectionReason? reason,
  ) => _change(
    token,
    (company) => _game.judgeConnection(company, caseId, decision, reason),
  );

  /// Buys the next [level] of the hints on a case.
  CompanyView buyHint(String? token, String caseId, int level) =>
      _change(token, (company) => _game.buyHint(company, caseId, level));

  /// Enters one choice into the answer to the side task.
  CompanyView chooseInSideTask(String? token, SideTaskChoiceRequest request) =>
      _change(
        token,
        (company) => _game.chooseInSideTask(
          company,
          request.id,
          request.row,
          request.choice,
        ),
      );

  /// Hands the side task in.
  CompanyView submitSideTask(String? token, String id, List<int?> answer) =>
      _change(token, (company) => _game.submitSideTask(company, id, answer));

  /// Leaves the side task alone.
  CompanyView dismissSideTask(String? token, String id) =>
      _change(token, (company) => _game.dismissSideTask(company, id));

  /// Checks one signature on the board of the side task.
  SideTaskCheckResult checkSideTaskSignature(
    String? token,
    SideTaskCheckRequest request,
  ) {
    final company = _companyOf(token);
    _advance();
    return SideTaskCheckResult(
      matches: _game.checkSideTaskSignature(
        company,
        request.id,
        certificate: request.certificate,
        keyCertificate: request.keyCertificate,
      ),
    );
  }

  /// The company has read the briefings up to that of the [round].
  CompanyView confirmBriefings(String? token, int round) =>
      _change(token, (company) => _game.confirmBriefings(company, round));

  /// The company has read what a briefing case was about.
  CompanyView closeBriefing(String? token, String caseId) =>
      _change(token, (company) => _game.closeBriefing(company, caseId));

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
      showsRevocationLists: _game.showsRevocationLists,
      companies: [
        for (final listing in _game.directory)
          DirectoryEntry(
            name: listing.name,
            namespace: listing.namespace,
            certificate: certificateDetails(listing.certificate),
            own: listing.slug == own.slug,
            revocationList: revocationListView(listing.revocationList),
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
      sideTask: switch (_game.sideTaskTitle) {
        null => null,
        final title => ProjectedSideTask(
          title: title,
          solved: _game.sideTasksSolved,
        ),
      },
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
    int? round,
  }) {
    _requireConsole(token);
    _advance();
    if (action == GameAction.newGame) {
      _startNewGame();
    } else {
      _game.apply(action, shownStep: shownStep, round: round);
    }
    _announce();
    return _consoleView();
  }

  /// The devices of the companies are signed out; the console stays.
  void _startNewGame() {
    _game = _game.successor();
    _companyTokens.clear();
  }

  /// The results of all companies in all rounds.
  HistoryView history(String? token) {
    _requireConsole(token);
    _advance();
    return historyView(_game);
  }

  /// Chooses what the projection explains as the attack of the round.
  ConsoleView selectAttack(String? token, String attack) {
    _requireConsole(token);
    _advance();
    _game.featureAttack(attack);
    _announce();
    return _consoleView();
  }

  /// Chooses how the next round will be.
  ConsoleView changeSettings(String? token, GameSettings settings) {
    _requireConsole(token);
    _advance();
    _game.changeSettings(settings);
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

  /// Stops a company or lets it go on.
  ConsoleView holdCompany(String? token, String slug, {required bool held}) {
    _requireConsole(token);
    _advance();
    _game.holdCompany(slug, held: held);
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

  /// What a company does to the game; its view follows from that.
  CompanyView _change(String? token, void Function(Company) change) {
    final company = _companyOf(token);
    _advance();
    change(company);
    _announce();
    return _viewOf(company);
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
      possibleActions: [..._game.possibleActions, GameAction.newGame],
      gameAddresses: _gameAddresses,
      selectedAddress: _selectedAddress,
      companies: [
        for (final company in _game.companies) _consoleCompany(company),
      ],
      trust: rounded(_game.scores.trust.now),
      runningDamage: rounded(_game.scores.runningDamage),
      settings: _game.settings,
      settingsChangeable: _game.settingsChangeable,
      sideTask: _game.sideTaskTitle,
      settlement: consoleSettlement(_game),
    );
  }

  ConsoleCompany _consoleCompany(Company company) {
    final counter = counterRecord(_game, company);
    final gate = gateRecord(_game, company);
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
      tutorialPassed: _game.tutorial.passedCount(company),
      tutorialStep: _game.tutorial.nextStep(company),
      onboardingResettable: _game.onboardingResettable(company),
      counter: counter,
      gate: gate,
      counterTally: tally(Desk.counter, counter.open),
      gateTally: tally(Desk.gate, gate.open),
      points: _game.scores.pointsOf(company, withRunning: true),
      sinceLastVerdict: _game.sinceLastVerdict(company),
      notice: noticeRecord(_game, company),
      held: company.clock.held,
      hints: _game.scores.hintsOf(company),
      sideTask: _game.scores.rounds.lastOrNull?.sideTasks[company]?.state,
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
      held: company.clock.held,
      points: _game.scores.pointsOf(company),
      trust: rounded(_game.scores.trust.now),
      briefings: issued,
      unreadBriefings: [
        for (final briefing in issued)
          if (briefing.round > company.briefedUpTo) briefing.round,
      ],
      canPublishRevocationList: _game.revocationPossible(company),
      revocationList: revocationListView(company.revocationList),
      tutorial: tutorialView(_game, company),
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
      CompanySummary(
        name: company.name,
        operational: company.operational,
        tutorialPassed: _game.tutorial.passedCount(company),
      ),
  ];

  String _newToken() =>
      base64Url.encode(List.generate(32, (_) => _random.nextInt(256)));

  Never _unauthorized() => throw const Refusal(ApiErrorCode.unauthorized);
}

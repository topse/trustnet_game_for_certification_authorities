import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart' hide SignatureSteps;
import 'package:trustnet_shared/trustnet_shared.dart'
    as shared
    show SignatureSteps;

import '../domain/game/game.dart' hide ConnectionCase;
import '../domain/scoring/network_trust.dart';
import '../domain/tutorial/tutorial.dart' show Checked;
import 'certificate_details.dart';
import 'console_records.dart';
import 'desk_view.dart';
import 'history_view.dart';
import 'recorded_game.dart';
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
    required this._record,
    required this._random,
    required this.password,
    required GameAddresses addresses,
    required this._findAddresses,
    required KeySource keys,
  }) : _gameAddresses = addresses.all,
       _selectedAddress = addresses.preselected {
    _keyArrivals = keys.arrivals.listen((_) => _advance());
    _scheduleNextEvent();
  }

  /// All changes of the game go through it.
  final RecordedGame _record;
  Game get _game => _record.game;

  /// The console's password.
  final String password;

  final AddressLookup _findAddresses;
  List<String> _gameAddresses;
  String _selectedAddress;

  /// For the tokens of the console, which don't belong to the game: after a
  /// restart the facilitator logs in again.
  final Random _random;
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

  CompanySession found(String name) =>
      _openSession(_step(GameChange.found, {'name': name}));

  CompanySession join(String joinCode) {
    final company = _game.companyWithJoinCode(joinCode);
    return _openSession(_step(GameChange.join, {'company': company.slug}));
  }

  /// Signs the device with this [token] out of its company.
  void leave(String? token) {
    _companyOf(token);
    _step<void>(GameChange.leave, {'token': token});
  }

  CompanyView companyView(String? token) {
    final company = _companyOf(token);
    _advance();
    return _viewOf(company);
  }

  /// Takes the file with the request for the company's CA.
  CompanyView submitCaRequest(String? token, List<int> file) =>
      _change(token, GameChange.submitCaRequest, {'content': _encoded(file)});

  CompanyView confirmCaImport(String? token, String fingerprint) =>
      _change(token, GameChange.confirmCaImport, {'fingerprint': fingerprint});

  /// Checks what a company hands in for a step of the tutorial; the [file] is
  /// null for a step without one.
  TutorialResult submitTutorialStep(
    String? token,
    TutorialStep step,
    List<int>? file,
  ) {
    final company = _companyOf(token);
    final (:faults, :notes) = _step<Checked>(GameChange.submitTutorialStep, {
      'company': company.slug,
      'step': step.name,
      if (file != null) 'content': _encoded(file),
    });
    return TutorialResult(faults: faults, notes: notes, view: _viewOf(company));
  }

  /// A click or an answer at a workbench station.
  CompanyView useStation(String? token, StationRequest request) =>
      _change(token, GameChange.useStation, {'request': request.toMap()});

  /// Takes the certificate a company has issued for a request at its counter.
  CompanyView issueCertificate(String? token, String caseId, List<int> file) =>
      _change(token, GameChange.issueCertificate, {
        'caseId': caseId,
        'content': _encoded(file),
      });

  /// Takes the revocation list a company publishes.
  CompanyView publishRevocationList(String? token, List<int> file) => _change(
    token,
    GameChange.publishRevocationList,
    {'content': _encoded(file)},
  );

  /// The verdict "refuse" of a company on a request at its counter.
  CompanyView refuseRequest(String? token, RefuseRequestRequest request) =>
      _change(token, GameChange.refuseRequest, {'request': request.toMap()});

  /// The verdict of a company on a connection request.
  CompanyView judgeConnection(String? token, GateVerdictRequest request) =>
      _change(token, GameChange.judgeConnection, {'request': request.toMap()});

  /// Buys the next level of the hints on a case.
  CompanyView buyHint(String? token, BuyHintRequest request) =>
      _change(token, GameChange.buyHint, {'request': request.toMap()});

  /// Enters one choice into the answer to the side task.
  CompanyView chooseInSideTask(String? token, SideTaskChoiceRequest request) =>
      _change(token, GameChange.chooseInSideTask, {'request': request.toMap()});

  /// Hands the side task in.
  CompanyView submitSideTask(String? token, SubmitSideTaskRequest request) =>
      _change(token, GameChange.submitSideTask, {'request': request.toMap()});

  /// Leaves the side task alone.
  CompanyView dismissSideTask(String? token, String id) =>
      _change(token, GameChange.dismissSideTask, {'id': id});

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

  /// Computes a checksum on the board of the side task.
  SideTaskChecksum sideTaskChecksum(
    String? token,
    SideTaskChecksumRequest request,
  ) {
    final company = _companyOf(token);
    _advance();
    return SideTaskChecksum(
      _game.sideTaskChecksum(company, request.id, request.content),
    );
  }

  /// The company has read the briefings up to that of the [round].
  CompanyView confirmBriefings(String? token, int round) =>
      _change(token, GameChange.confirmBriefings, {'round': round});

  /// The company has read what a briefing case was about.
  CompanyView closeBriefing(String? token, String caseId) =>
      _change(token, GameChange.closeBriefing, {'caseId': caseId});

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
    if (request.completed) {
      _step<void>(GameChange.checkSignature, {
        'company': company.slug,
        'request': request.toMap(),
      });
    } else {
      _advance();
    }
    final (:signature, :steps) = _game.checkSignature(
      company,
      request.caseId,
      certificate: request.certificate,
      keyOrigin: request.keyOrigin,
      keyCertificate: request.keyCertificate,
      completed: false,
    );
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
    final token = newToken(_random);
    _consoleTokens.add(token);
    _advance();
    return ConsoleSession(token: token, view: _consoleView());
  }

  ConsoleView consoleView(String? token) {
    _requireConsole(token);
    _advance();
    return _consoleView();
  }

  /// See [Game.apply]. A new game signs the devices of the companies out; the
  /// console stays.
  ConsoleView act(String? token, GameActionRequest request) {
    if (request.action != GameAction.newGame) {
      return _steer(token, GameChange.act, {'request': request.toMap()});
    }
    _requireConsole(token);
    _record.startNew();
    _scheduleNextEvent();
    _notify();
    return _consoleView();
  }

  /// The results of all companies in all rounds.
  HistoryView history(String? token) {
    _requireConsole(token);
    _advance();
    return historyView(_game);
  }

  /// Chooses what the projection explains as the attack of the round.
  ConsoleView selectAttack(String? token, String attack) =>
      _steer(token, GameChange.selectAttack, {'attack': attack});

  /// Chooses how the next round will be.
  ConsoleView changeSettings(String? token, GameSettings settings) =>
      _steer(token, GameChange.changeSettings, {'request': settings.toMap()});

  ConsoleView selectAddress(String? token, String address) {
    _requireConsole(token);
    if (!_gameAddresses.contains(address)) {
      throw const Refusal(ApiErrorCode.unknownAddress);
    }
    _selectedAddress = address;
    _notify();
    _advance();
    return _consoleView();
  }

  ConsoleView resetOnboarding(String? token, String slug) =>
      _steer(token, GameChange.resetOnboarding, {'company': slug});

  /// Stops a company or lets it go on.
  ConsoleView holdCompany(String? token, String slug, {required bool held}) =>
      _steer(token, GameChange.holdCompany, {'company': slug, 'held': held});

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
    _advance();
    return _consoleView();
  }

  /// What a company does to the game; its view follows from that.
  CompanyView _change(
    String? token,
    GameChange change,
    Map<String, Object?> arguments,
  ) {
    final company = _companyOf(token);
    _step<void>(change, {'company': company.slug, ...arguments});
    return _viewOf(company);
  }

  /// What the facilitator does to the game.
  ConsoleView _steer(
    String? token,
    GameChange change,
    Map<String, Object?> arguments,
  ) {
    _requireConsole(token);
    _step<void>(change, arguments);
    return _consoleView();
  }

  Company _companyOf(String? token) =>
      _record.companyOf(token) ?? _unauthorized();

  int _deviceCount(Company company) => _record.deviceCount(company);

  void _requireConsole(String? token) {
    if (!_consoleTokens.contains(token)) _unauthorized();
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  /// Every request begins with a step, if only this one: does what is due.
  void _advance() => _step<void>(GameChange.time);

  /// Changes the game and tells the others if that has changed anything. The
  /// time of the step is also that of the answer.
  T _step<T>(GameChange change, [Map<String, Object?> arguments = const {}]) {
    final outcome = _record.run(change, arguments);
    _scheduleNextEvent();
    if (outcome.changed) _notify();
    return outcome.value();
  }

  void _scheduleNextEvent() {
    _nextEvent?.cancel();
    if (_changes.isClosed) return;
    final left = _game.untilNextEvent;
    // A timer may run a moment ahead of the clock; then this schedules again.
    _nextEvent = left == null ? null : Timer(left, _advance);
  }

  ConsoleView _consoleView() {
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
      sideTask: _game.scores.rounds.lastOrNull?.sideTasks[company]?.progress,
    );
  }

  CompanySession _openSession(String token) =>
      CompanySession(token: token, view: _viewOf(_companyOf(token)));

  CompanyView _viewOf(Company company) {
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

  static String _encoded(List<int> file) => base64.encode(file);

  Never _unauthorized() => throw const Refusal(ApiErrorCode.unauthorized);
}

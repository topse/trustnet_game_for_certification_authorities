import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

final origin = Uri.parse('http://192.168.1.20:4211');

const addresses = ['http://192.168.1.20:4211', 'http://10.0.0.5:4211'];

const password = 'kennwort';

GameStatus status(
  GameState state, {
  int number = 1,
  Duration? remaining,
  bool paused = false,
  Duration? untilHalftime,
}) => GameStatus(
  state: state,
  round: state == GameState.lobby || state == GameState.tutorial
      ? null
      : RoundStatus(
          number: number,
          topic: 'Kette und Vertrauensanker',
          remaining: state == GameState.round
              ? remaining ?? const Duration(minutes: 12)
              : null,
          untilHalftime: untilHalftime,
          paused: paused,
        ),
);

/// A certificate with made-up but recognisable values.
CertificateDetails certificate(
  String commonName, {
  bool isCa = true,
  List<String>? nameConstraints,
  String issuer = 'TrustNet Root',
}) => CertificateDetails(
  subject: 'CN=$commonName, O=$commonName',
  issuer: 'CN=$issuer, O=$issuer',
  serialNumber: '4A:01',
  validFrom: DateTime(2026, 12, 28, 14, 30).toUtc(),
  validUntil: DateTime(2028, 12, 28, 9, 5).toUtc(),
  subjectAltNames: null,
  basicConstraints: BasicConstraints(isCa: isCa, pathLength: isCa ? 0 : null),
  keyUsage: const ['keyCertSign', 'cRLSign'],
  extendedKeyUsage: null,
  nameConstraints: nameConstraints,
  subjectKeyId: 'AA:BB',
  authorityKeyId: 'CC:DD',
  fingerprint: 'FP:$commonName',
  pem: '-----BEGIN CERTIFICATE-----\n$commonName\n-----END CERTIFICATE-----\n',
);

/// What the server tells about a company whose CSR it has signed.
OnboardingView signed(
  String company, {
  bool nameChanged = false,
  bool submissionPossible = true,
  String? fingerprintSuffix,
}) => OnboardingView(
  state: OnboardingState.signed,
  submissionPossible: submissionPossible,
  issued: IssuedCa(
    root: certificate('TrustNet Root'),
    certificate: certificate('$company CA${fingerprintSuffix ?? ''}'),
    nameChanged: nameChanged,
  ),
);

/// What a customer has handed in, with recognisable values.
CustomerRequest customerRequest(
  String id,
  String customer, {
  CertificatePurpose purpose = CertificatePurpose.tlsServer,
  CsrContent? csr,
}) => CustomerRequest(
  coverLetter: 'Guten Tag, hier schreibt $customer.',
  purpose: purpose,
  customer: CustomerFile(
    number: 12345,
    name: customer,
    subtree: '$id.nordcert.trustnet.game',
  ),
  hostName: 'www.$id.nordcert.trustnet.game',
  csrPem: '-----BEGIN CERTIFICATE REQUEST-----\n$id\n',
  csrFileName: '$id.csr',
  csr: csr,
);

/// A request at the counter.
RequestCase requestCase(
  String id,
  String customer, {
  Duration remaining = const Duration(minutes: 6),
  CertificatePurpose purpose = CertificatePurpose.tlsServer,
  bool briefing = false,
  CsrContent? csr,
  Hints? hints,
}) => RequestCase(
  id: id,
  request: customerRequest(id, customer, purpose: purpose, csr: csr),
  briefing: briefing,
  remaining: briefing ? null : remaining,
  hints: hints,
);

ComplaintCase complaintCase(
  String id,
  String customer, {
  List<String> retryDefects = const [],
  bool? revoked,
  bool replaced = false,
}) => ComplaintCase(
  id: id,
  rejectedBy: 'SüdCert',
  request: customerRequest(id, customer),
  certificate: certificate(
    'www.$id.nordcert.trustnet.game',
    isCa: false,
    issuer: 'NordCert CA',
  ),
  defects: const ['Das Zertifikat darf selbst Zertifikate ausstellen.'],
  chain: chainPicture('www.$id.nordcert.trustnet.game'),
  retryDefects: retryDefects,
  revoked: revoked,
  replaced: replaced,
);

/// An urgent notice about `www.<id>.nordcert.trustnet.game`.
UrgentNotice urgentNotice(
  String id,
  String customer, {
  Duration sinceReceived = Duration.zero,
  Duration? revokedAfter,
  bool? revoked,
}) => UrgentNotice(
  id: id,
  customerName: customer,
  hostName: 'www.$id.nordcert.trustnet.game',
  certificate: certificate(
    'www.$id.nordcert.trustnet.game',
    isCa: false,
    issuer: 'NordCert CA',
  ),
  sinceReceived: sinceReceived,
  revokedAfter: revokedAfter,
  revoked: revoked ?? revokedAfter != null,
);

/// A list published at a fixed time.
PublishedRevocationList revocationList(List<String> serialNumbers) =>
    PublishedRevocationList(
      publishedAt: DateTime(2026, 12, 29, 10, 15).toUtc(),
      serialNumbers: serialNumbers,
    );

/// A connection request to `shop.<id>.trustnet.game`.
ConnectionCase connectionCase(
  String id, {
  Duration remaining = const Duration(minutes: 3),
  List<SignatureCheck> checks = const [],
  bool briefing = false,
}) => ConnectionCase(
  id: id,
  target: 'shop.$id.trustnet.game',
  chain: [
    certificate('shop.$id.trustnet.game', isCa: false, issuer: 'SüdCert CA'),
    certificate('SüdCert CA'),
  ],
  checks: checks,
  briefing: briefing,
  remaining: briefing ? null : remaining,
);

/// The result of checking the first certificate of [connection] against the
/// second.
SignatureCheck signatureCheck(
  ConnectionCase connection, {
  KeyOrigin origin = KeyOrigin.sentAlong,
  bool matches = true,
}) => SignatureCheck(
  certificate: connection.chain.first.fingerprint,
  certificateName: connection.target,
  keyOrigin: origin,
  keyCertificate: connection.chain.last.fingerprint,
  keyName: 'SüdCert CA',
  matches: matches,
);

/// The chain of a certificate for [host] issued by NordCert; with [defect] its
/// signature does not match.
ChainPicture chainPicture(
  String host, {
  String? defect,
  String? missingAnchor,
}) => ChainPicture(
  boxes: [
    ChainBox(
      certificate: certificate(host, isCa: false, issuer: 'NordCert CA'),
      name: host,
      origin: ChainOrigin.presented,
      signatureMatches: defect == null,
      defects: [?defect],
    ),
    ChainBox(
      certificate: certificate('NordCert CA'),
      name: 'NordCert CA',
      origin: ChainOrigin.directory,
      signatureMatches: missingAnchor == null ? true : null,
      defects: const [],
    ),
    if (missingAnchor == null)
      ChainBox(
        certificate: certificate('TrustNet Root'),
        name: 'TrustNet Root',
        origin: ChainOrigin.directory,
        signatureMatches: null,
        defects: const [],
      ),
  ],
  missingAnchor: missingAnchor,
);

/// What a CSR asks for that wants to issue certificates itself.
const caRequest = CsrContent(
  subject: 'CN=www.a.nordcert.trustnet.game, O=Müller GmbH',
  subjectAltNames: ['www.a.nordcert.trustnet.game'],
  basicConstraints: BasicConstraints(isCa: true, pathLength: null),
  keyUsage: ['digitalSignature', 'keyCertSign'],
  extendedKeyUsage: null,
);

/// The resolution of a request that was to be refused.
const refusedResolution = CaseResolution(
  rightVerdict: 'ablehnen (unzulässige Rechte beantragt)',
  explanation: ['Der Kunde wollte selbst Zertifikate ausstellen.'],
  csr: caRequest,
  highlighted: {CertificateField.basicConstraints},
);

CaseResolution resolution({
  String rightVerdict = 'abweisen (Kette führt nicht zur TrustNet Root)',
  ChainPicture? chain,
  bool withCertificate = true,
}) => CaseResolution(
  rightVerdict: rightVerdict,
  explanation: const ['Die Kette endet nicht bei der Root.'],
  certificate: withCertificate
      ? certificate('shop.x.trustnet.game', isCa: false)
      : null,
  highlighted: const {CertificateField.issuer},
  chain: chain,
);

Briefing briefing(int round) => Briefing(
  round: round,
  topic: 'Thema $round',
  principle: 'Merksatz $round.',
  sections: [
    BriefingSection(heading: 'Abschnitt $round', text: 'Regeltext $round.'),
  ],
);

SettledCase settledCase(
  String id, {
  Desk desk = Desk.gate,
  bool right = true,
  bool briefing = false,
  bool complaint = false,
  bool notice = false,
  Verdict? verdict,
  RejectionReason? reason,
  RefusalReason? refusalReason,
  int points = 10,
  int damage = 0,
  CaseResolution? why,
}) => SettledCase(
  id: id,
  desk: desk,
  briefing: briefing,
  complaint: complaint,
  notice: notice,
  subject: 'shop.$id.trustnet.game',
  verdict: verdict ?? (desk == Desk.gate ? Verdict.trusted : Verdict.issued),
  reason: reason,
  refusalReason: refusalReason,
  right: right,
  points: points,
  damage: damage,
  resolution: why ?? resolution(chain: chainPicture('shop.$id.trustnet.game')),
);

RoundSettlement roundSettlement(
  int round, {
  List<SettledCase> cases = const [],
}) => RoundSettlement(
  round: round,
  topic: 'Thema $round',
  points: 20,
  total: 45,
  rank: 2,
  companyCount: 5,
  trustBefore: 100,
  trustAfter: 76,
  cases: cases,
  ownCertificates: const OwnCertificates(trusted: 3, rejected: 1),
);

const digest =
    '9f3a41c708de55b29f3a41c708de55b29f3a41c708de55b29f3a41c708de55b2';

/// The values of a check that succeeds.
const matchingSteps = SignatureSteps(
  available: true,
  signature: '6b02e19c7f4a11226b02e19c7f4a1122',
  digestOfContent: digest,
  digestFromSignature: digest,
  rawOpened: digest,
  matches: true,
);

/// A side task with rows to choose for, keys by default.
SideTaskView sideTaskView({
  SideTaskKind kind = SideTaskKind.keyMatch,
  SideTaskBoard board = const ChoiceBoard(
    rows: ['Antrag signieren', 'Antrag prüfen'],
    options: ['privater Schlüssel', 'öffentlicher Schlüssel'],
  ),
  List<int?> answer = const [null, null],
  SideTaskState state = SideTaskState.open,
  Duration remaining = const Duration(minutes: 4),
  SideTaskResolution? resolution,
  String id = 'task',
  Duel? duel,
}) => SideTaskView(
  id: id,
  duel: duel,
  kind: kind,
  title: 'Schlüsselwahl',
  task: 'Ordne jeder Zeile einen Schlüssel zu.',
  reward: 10,
  board: board,
  answer: answer,
  state: state,
  remaining: state == SideTaskState.open ? remaining : null,
  resolution: resolution,
);

/// The resolution of [sideTaskView] with its usual board.
const keyResolution = SideTaskResolution(
  points: 0,
  solution: [0, 1],
  notes: [null, 'Geprüft wird öffentlich.'],
  explanation: 'Signiert wird privat.',
);

/// What the server says about an attack that waits for the others.
const attackWaiting = SideTaskResolution(
  points: 0,
  solution: [null, null],
  notes: [null, null],
  explanation: 'Dein Angriff steht. Gleich wird abgewehrt.',
);

/// Stands in for the server at the HTTP and the socket boundary.
class FakeServer {
  GameStatus game = status(GameState.lobby);
  List<CompanySummary> companies = [];

  /// Where each company stands; open if not named.
  final onboarding = <String, OnboardingView>{};

  /// Whether the next signed CSR asked for another name.
  bool nameChanged = false;

  /// Tells the next signed certificate apart from the one before.
  String? fingerprintSuffix;

  /// The steps each company has passed, besides the onboarding.
  final tutorialDone = <String, List<TutorialStep>>{};

  /// What is handed in for a step of the tutorial.
  final handedIn = <TutorialSubmission>[];

  /// What is wrong with the next file of the tutorial, and what is said about
  /// it.
  List<TutorialFault> tutorialFaults = const [];
  List<TutorialNote> tutorialNotes = const [];

  /// The runs under way and the stations got through, for every company.
  final stationRuns = <Station, StationRun>{};
  final completedStations = <Station>{};

  /// The clicks at the stations.
  final stationRequests = <StationRequest>[];

  /// The run a click leads to; null if the test expects none.
  StationRun Function(StationRequest request)? onStation;

  /// The step of the tutorial the console shows for a company.
  final consoleSteps = <String, TutorialStep>{};

  /// The files submitted, as Base64.
  final submitted = <String>[];

  /// The fingerprints of the imports confirmed.
  final confirmed = <String>[];

  /// The counter of every operational company during a round.
  List<CounterSlot> counter = const [CounterSlot(), CounterSlot()];

  /// The open complaints of every operational company during a round.
  List<ComplaintCase> complaints = const [];

  /// The gate of every operational company during a round.
  List<GateSlot> gate = const [GateSlot(), GateSlot()];

  List<RejectionReason> rejectionReasons = const [
    RejectionReason.chain,
    RejectionReason.signature,
  ];

  List<RefusalReason> refusalReasons = const [];

  /// Whether round 4 has begun.
  bool canPublishRevocationList = false;

  /// What a company has published.
  final revocationLists = <String, PublishedRevocationList>{};

  /// The serial numbers on the next list published.
  List<String> nextSerialNumbers = const ['4A:01'];

  /// The lists handed in and accepted, as Base64.
  final publishedLists = <String>[];

  /// The urgent notice of every operational company during a round.
  UrgentNotice? notice;

  /// The requests refused.
  final refusals = <RefuseRequestRequest>[];

  GameSettings settings = const GameSettings(
    difficulty: Difficulty.normal,
    roundMinutes: 20,
    sideTasks: SideTaskMode.single,
  );

  /// The names of the companies the facilitator has stopped.
  final held = <String>{};

  /// The side task of every operational company during a round.
  SideTaskView? sideTask;

  /// The kind the console is told about.
  String? drawnSideTask;

  /// The choices, submissions and dismissals of side tasks.
  final sideTaskChoices = <SideTaskChoiceRequest>[];
  final sideTaskSubmissions = <SubmitSideTaskRequest>[];
  final sideTaskDismissals = <String>[];

  /// What the company has after leaving its side task alone.
  SideTaskView? afterDismissal;

  /// What a submitted side task turns into.
  SideTaskResolution? sideTaskResolution;

  /// The signature checks asked for on a chain board, and their answer.
  final sideTaskChecks = <SideTaskCheckRequest>[];
  bool sideTaskCheckMatches = true;

  /// The checksums asked for, and what comes out, by content.
  final sideTaskChecksums = <SideTaskChecksumRequest>[];
  Map<int?, String> checksums = const {};

  /// The hints bought.
  final boughtHints = <BuyHintRequest>[];

  /// What the console's history shows.
  HistoryView history = const HistoryView(companies: []);

  /// The round sent along with each of the [actions].
  final startedRounds = <int?>[];

  bool checksByHand = true;

  int points = 0;
  int trust = 100;
  List<Briefing> briefings = const [];
  List<int> unreadBriefings = const [];
  FinalStandings? standings;
  List<RoundSettlement> settlements = const [];

  /// Refuses the requests for the settlements with this code.
  ApiErrorCode? refuseSettlements;
  int runningDamage = 0;
  int handledCases = 0;
  ProjectedSideTask? projectedSideTask;
  ConsoleSettlement? consoleSettlement;
  ProjectedSettlement? projectedSettlement;

  /// What the console tells about a company beyond its records.
  final consoleStats = <String, ConsoleStats>{};

  /// The briefing cases closed with "Weiter".
  final closedBriefings = <String>[];

  /// What a briefing case is judged to be, by its id; its verdict then leaves
  /// it on its place until it is closed.
  final judgements = <String, JudgedBriefing>{};

  /// The attacks chosen at the console.
  final selectedAttacks = <String>[];

  /// The verdicts given at the gate.
  final verdicts = <GateVerdictRequest>[];

  /// The signature checks asked for.
  final checksAsked = <SignatureCheckRequest>[];

  /// What a signature check answers.
  SignatureSteps steps = matchingSteps;

  /// What is wrong with the next replacement for a complaint.
  List<String> replacementDefects = const [];

  /// What the console tells about a company's gate; nothing if not named.
  final gateRecords = <String, GateRecord>{};

  /// The certificates handed in and accepted.
  final issued = <IssueCertificateRequest>[];

  /// What the console tells about a company's counter; nothing if not named.
  final counterRecords = <String, CounterRecord>{};

  /// The slugs whose onboarding the console has reset.
  final resets = <String>[];

  List<DirectoryEntry> directory = [];
  List<GameAction> possibleActions = [
    GameAction.openTutorial,
    GameAction.skipTutorial,
  ];
  List<String> gameAddresses = [addresses.first];
  String selectedAddress = addresses.first;

  /// What the server finds when it looks for its addresses again.
  List<String>? addressesInNetwork;
  bool xcaAvailable = false;

  /// Whether HTTP requests get through.
  bool online = true;

  /// Whether the live channel can be opened.
  bool channelsWork = true;

  /// Carries out the next POST but loses its answer on the way.
  bool loseAnswer = false;

  /// Refuses the next request with this code.
  ApiErrorCode? refuseNext;

  /// Every request as "METHOD path".
  final requests = <String>[];
  final actions = <GameAction>[];

  /// The settlement step sent along with each of the [actions].
  final shownSteps = <SettlementStep?>[];
  final channels = <FakeChannel>[];
  final channelUris = <Uri>[];

  /// The name of the company behind each token.
  final companyTokens = <String, String>{};
  final consoleTokens = <String>{};
  final joinCodes = <String, String>{};
  int _companySessions = 0;

  /// Holds back the answers to requests until completed.
  Completer<void>? hold;

  /// How long every answer takes, as in a slow network.
  Duration? delay;

  late final client = MockClient(_answer);

  int get fetches => requests.where((r) => r.startsWith('GET ')).length;

  WebSocketChannel openChannel(Uri uri) {
    channelUris.add(uri);
    final channel = FakeChannel(connects: channelsWork);
    channels.add(channel);
    return channel;
  }

  /// Tells every open channel that something changed.
  void change() {
    for (final channel in channels) {
      channel.send();
    }
  }

  void dropChannels() {
    for (final channel in channels) {
      channel.drop();
    }
  }

  void addCompany(String name, {bool operational = false, int passed = 0}) {
    companies = [
      ...companies,
      CompanySummary(
        name: name,
        operational: operational,
        tutorialPassed: passed,
      ),
    ];
  }

  TutorialView? _tutorialView(String name) => switch (game.state) {
    GameState.tutorial ||
    GameState.ready ||
    GameState.settlement => TutorialView(
      passed: [
        ...tutorialDone[name] ?? const <TutorialStep>[],
        if (onboarding[name]?.state == OnboardingState.completed)
          TutorialStep.onboarding,
      ],
      stations: [
        for (final station in Station.values)
          StationView(
            station: station,
            completed: completedStations.contains(station),
            run: stationRuns[station],
          ),
      ],
    ),
    GameState.lobby || GameState.round || GameState.ended => null,
  };

  /// Founds a company as another device would, and returns its join code.
  String found(String name) {
    addCompany(name);
    final code = '${482913 + joinCodes.length}';
    joinCodes[code] = name;
    return code;
  }

  /// Forgets all sessions, as a restart of the server does.
  void restart() {
    companyTokens.clear();
    consoleTokens.clear();
  }

  static String slugOf(String name) => name
      .toLowerCase()
      .replaceAll('ä', 'ae')
      .replaceAll('ö', 'oe')
      .replaceAll('ü', 'ue')
      .replaceAll('ß', 'ss')
      .replaceAll(RegExp('[^a-z0-9]'), '');

  void completeOnboarding(String name) =>
      onboarding[name] = const OnboardingView(
        state: OnboardingState.completed,
        submissionPossible: true,
        issued: null,
      );

  /// Takes a case off its place, as the server does when it is decided or
  /// its deadline passes.
  void close(String id, CaseOutcome outcome) => counter = [
    for (final slot in counter)
      if (slot.request case final request? when request.id == id)
        CounterSlot(
          lastClosed: ClosedCase(
            id: id,
            customerName: request.request.customer.name,
            outcome: outcome,
          ),
        )
      else
        slot,
  ];

  /// Takes a connection request off its place.
  void closeConnection(String id, GateOutcome outcome) => gate = [
    for (final slot in gate)
      if (slot.connection case final connection? when connection.id == id)
        GateSlot(
          lastClosed: ClosedConnection(
            id: id,
            target: connection.target,
            outcome: outcome,
          ),
        )
      else
        slot,
  ];

  DirectoryEntry addToDirectory(
    String name, {
    bool own = false,
    PublishedRevocationList? list,
  }) {
    final entry = DirectoryEntry(
      name: name,
      namespace: '${slugOf(name)}.trustnet.game',
      certificate: certificate('$name CA'),
      own: own,
      revocationList: list,
    );
    directory = [...directory, entry];
    return entry;
  }

  CompanyView companyView(String name) {
    final slug = slugOf(name);
    return CompanyView(
      name: name,
      slug: slug,
      namespace: '$slug.trustnet.game',
      joinCode: joinCodes.entries.firstWhere((e) => e.value == name).key,
      vanishesOnLeaving:
          companyTokens.values.where((other) => other == name).length == 1 &&
          game.round?.remaining == null,
      onboarding:
          onboarding[name] ??
          const OnboardingView(
            state: OnboardingState.open,
            submissionPossible: true,
            issued: null,
          ),
      game: game,
      held: held.contains(name),
      points: points,
      trust: trust,
      briefings: briefings,
      unreadBriefings: unreadBriefings,
      standings: standings,
      canPublishRevocationList: canPublishRevocationList,
      revocationList: revocationLists[name],
      tutorial: _tutorialView(name),
      desk:
          unreadBriefings.isEmpty &&
              game.state == GameState.round &&
              onboarding[name]?.state == OnboardingState.completed
          ? DeskView(
              counter: counter,
              notice: notice,
              complaints: complaints,
              gate: gate,
              refusalReasons: refusalReasons,
              rejectionReasons: rejectionReasons,
              checksByHand: checksByHand,
              sideTask: sideTask,
            )
          : null,
    );
  }

  ConsoleView get consoleView => ConsoleView(
    game: game,
    possibleActions: possibleActions,
    gameAddresses: gameAddresses,
    selectedAddress: selectedAddress,
    trust: trust,
    runningDamage: runningDamage,
    settlement: consoleSettlement,
    settings: settings,
    // The server's rule.
    settingsChangeable: game.state != GameState.round,
    sideTask: drawnSideTask,
    companies: [
      for (final company in companies)
        ConsoleCompany(
          counterTally:
              consoleStats[company.name]?.counter ?? ConsoleStats.none,
          gateTally: consoleStats[company.name]?.gate ?? ConsoleStats.none,
          points: consoleStats[company.name]?.points ?? 0,
          sinceLastVerdict: consoleStats[company.name]?.since,
          name: company.name,
          slug: slugOf(company.name),
          joinCode: joinCodes.entries
              .firstWhere(
                (e) => e.value == company.name,
                orElse: () => const MapEntry('000000', ''),
              )
              .key,
          deviceCount: companyTokens.values
              .where((name) => name == company.name)
              .length,
          operational: company.operational,
          tutorialPassed: company.tutorialPassed,
          tutorialStep: consoleSteps[company.name],
          counter:
              counterRecords[company.name] ??
              const CounterRecord(open: 0, expired: 0, issued: [], refused: []),
          gate:
              gateRecords[company.name] ??
              const GateRecord(open: 0, expired: 0, verdicts: []),
          notice: consoleStats[company.name]?.notice,
          held: held.contains(company.name),
          hints: consoleStats[company.name]?.hints ?? 0,
          sideTask: consoleStats[company.name]?.sideTask,
          // The server's rule.
          onboardingResettable:
              company.operational &&
              game.state != GameState.round &&
              game.state != GameState.ended,
        ),
    ],
  );

  Future<http.Response> _answer(http.Request request) async {
    final path = request.url.path;
    requests.add('${request.method} $path');
    if (!online) throw http.ClientException('offline', request.url);

    // The answer is fixed when the request arrives, however late it gets out.
    final response = _respond(request);
    final lost = loseAnswer && request.method == 'POST';
    if (lost) loseAnswer = false;
    await hold?.future;
    if (delay case final delay?) await Future<void>.delayed(delay);
    if (lost) throw http.ClientException('lost', request.url);
    return response;
  }

  http.Response _respond(http.Request request) {
    if (refuseNext case final code?) {
      refuseNext = null;
      return _refuse(code);
    }
    final body = request.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    final token = request.headers['authorization']?.replaceFirst('Bearer ', '');
    final company = companyTokens[token];
    final console = consoleTokens.contains(token);

    switch ((request.method, request.url.path)) {
      case ('GET', ApiPaths.joinOptions):
        return _ok(JoinOptions(xcaAvailable: xcaAvailable).toJson());
      case ('POST', ApiPaths.companies):
        final name = body['name'] as String;
        found(name);
        return _session(name);
      case ('POST', ApiPaths.joinCompany):
        final name = joinCodes[body['joinCode']];
        if (name == null) return _refuse(ApiErrorCode.unknownJoinCode);
        return _session(name);
      case ('GET', ApiPaths.company):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.leaveCompany):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        companyTokens.remove(token);
        // The real server tells the browser before the answer arrives.
        change();
        return _ok('{}');
      case ('POST', ApiPaths.submitCaRequest):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        submitted.add(body['content'] as String);
        onboarding[company] = signed(
          company,
          nameChanged: nameChanged,
          fingerprintSuffix: fingerprintSuffix,
        );
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.confirmCaImport):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final fingerprint = body['fingerprint'] as String;
        if (fingerprint !=
            onboarding[company]?.issued?.certificate.fingerprint) {
          return _refuse(ApiErrorCode.actionNotPossible);
        }
        confirmed.add(fingerprint);
        completeOnboarding(company);
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.tutorial):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final submission = TutorialSubmissionMapper.fromJson(request.body);
        handedIn.add(submission);
        if (tutorialFaults.isEmpty) {
          // Handed in again, the steps after it are open again.
          tutorialDone[company] = [
            for (final step in tutorialDone[company] ?? const <TutorialStep>[])
              if (step.index < submission.step.index) step,
            submission.step,
          ];
        }
        return _ok(
          TutorialResult(
            faults: tutorialFaults,
            notes: tutorialNotes,
            view: companyView(company),
          ).toJson(),
        );
      case ('POST', ApiPaths.station):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final click = StationRequestMapper.fromJson(request.body);
        stationRequests.add(click);
        if (click.action != StationAction.start &&
            click.stage != stationRuns[click.station]?.stage) {
          return _refuse(ApiErrorCode.actionNotPossible);
        }
        stationRuns[click.station] = onStation!(click);
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.issueCertificate):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final handedIn = IssueCertificateRequestMapper.fromJson(request.body);
        if (complaints.any((c) => c.id == handedIn.caseId)) {
          issued.add(handedIn);
          complaints = [
            for (final complaint in complaints)
              if (complaint.id != handedIn.caseId)
                complaint
              else if (replacementDefects.isNotEmpty)
                complaint.copyWith(retryDefects: replacementDefects),
          ];
          return _ok(companyView(company).toJson());
        }
        if (counter.every((slot) => slot.request?.id != handedIn.caseId)) {
          return _refuse(ApiErrorCode.caseClosed);
        }
        issued.add(handedIn);
        if (judgements[handedIn.caseId] case final judged?) {
          counter = [
            for (final slot in counter)
              if (slot.request?.id == handedIn.caseId)
                CounterSlot(briefing: judged)
              else
                slot,
          ];
        } else {
          close(handedIn.caseId, CaseOutcome.issued);
        }
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.refuseRequest):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final refusal = RefuseRequestRequestMapper.fromJson(request.body);
        if (counter.every((slot) => slot.request?.id != refusal.caseId)) {
          return _refuse(ApiErrorCode.caseClosed);
        }
        refusals.add(refusal);
        if (judgements[refusal.caseId] case final judged?) {
          counter = [
            for (final slot in counter)
              if (slot.request?.id == refusal.caseId)
                CounterSlot(briefing: judged)
              else
                slot,
          ];
        } else {
          close(refusal.caseId, CaseOutcome.refused);
        }
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.gateVerdict):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final verdict = GateVerdictRequestMapper.fromJson(request.body);
        if (gate.every((slot) => slot.connection?.id != verdict.caseId)) {
          return _refuse(ApiErrorCode.caseClosed);
        }
        verdicts.add(verdict);
        if (judgements[verdict.caseId] case final judged?) {
          gate = [
            for (final slot in gate)
              if (slot.connection?.id == verdict.caseId)
                GateSlot(briefing: judged)
              else
                slot,
          ];
          return _ok(companyView(company).toJson());
        }
        closeConnection(
          verdict.caseId,
          verdict.decision == Decision.trust
              ? GateOutcome.trusted
              : GateOutcome.rejected,
        );
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.publishRevocationList):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        publishedLists.add(body['content'] as String);
        revocationLists[company] = revocationList(nextSerialNumbers);
        // The server's rule for the notice.
        if (notice case final current?) {
          final listed = nextSerialNumbers.contains(
            current.certificate.serialNumber,
          );
          notice = current.copyWith(
            revoked: listed,
            revokedAfter:
                current.revokedAfter ??
                (listed ? const Duration(seconds: 150) : null),
          );
        }
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.confirmBriefings):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final upTo = ConfirmBriefingsRequestMapper.fromJson(request.body).round;
        unreadBriefings = [...unreadBriefings.where((round) => round > upTo)];
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.closeBriefing):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final id = body['caseId'] as String;
        closedBriefings.add(id);
        counter = [
          for (final slot in counter)
            slot.briefing?.id == id ? const CounterSlot() : slot,
        ];
        gate = [
          for (final slot in gate)
            slot.briefing?.id == id ? const GateSlot() : slot,
        ];
        return _ok(companyView(company).toJson());
      case ('GET', ApiPaths.settlements):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        if (refuseSettlements case final code?) return _refuse(code);
        return _ok(SettlementsView(rounds: settlements).toJson());
      case ('POST', ApiPaths.consoleAttack):
        if (!console) return _refuse(ApiErrorCode.unauthorized);
        selectedAttacks.add(body['id'] as String);
        consoleSettlement = consoleSettlement?.copyWith(
          selectedAttack: body['id'] as String,
        );
        return _ok(consoleView.toJson());
      case ('POST', ApiPaths.signatureCheck):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final check = SignatureCheckRequestMapper.fromJson(request.body);
        final connection = gate
            .map((slot) => slot.connection)
            .nonNulls
            .where((c) => c.id == check.caseId)
            .firstOrNull;
        if (connection == null) return _refuse(ApiErrorCode.caseClosed);
        checksAsked.add(check);
        if (check.completed) _record(connection, check);
        return _ok(steps.toJson());
      case ('GET', ApiPaths.directory):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        return _ok(
          DirectoryView(
            root: certificate('TrustNet Root'),
            companies: directory,
            showsRevocationLists: canPublishRevocationList,
          ).toJson(),
        );
      case ('GET', ApiPaths.projection):
        return _ok(
          ProjectionView(
            gameAddress: selectedAddress,
            companies: companies,
            game: game,
            trust: trust,
            handledCases: handledCases,
            sideTask: projectedSideTask,
            settlement: projectedSettlement,
            standings: standings,
          ).toJson(),
        );
      case ('POST', ApiPaths.consoleLogin):
        if (body['password'] != password) {
          return _refuse(ApiErrorCode.wrongPassword);
        }
        final session = 'console-${consoleTokens.length}';
        consoleTokens.add(session);
        return _ok(ConsoleSession(token: session, view: consoleView).toJson());
      case ('GET', ApiPaths.console):
        if (!console) return _refuse(ApiErrorCode.unauthorized);
        return _ok(consoleView.toJson());
      case ('POST', ApiPaths.consoleAction):
        if (!console) return _refuse(ApiErrorCode.unauthorized);
        final sent = GameActionRequestMapper.fromJson(request.body);
        actions.add(sent.action);
        shownSteps.add(sent.shownStep);
        startedRounds.add(sent.round);
        return _ok(consoleView.toJson());
      case ('POST', ApiPaths.consoleSettings):
        if (!console) return _refuse(ApiErrorCode.unauthorized);
        settings = GameSettingsMapper.fromJson(request.body);
        return _ok(consoleView.toJson());
      case ('POST', ApiPaths.consoleHold):
        if (!console) return _refuse(ApiErrorCode.unauthorized);
        final hold = HoldCompanyRequestMapper.fromJson(request.body);
        final name = companies
            .firstWhere((c) => slugOf(c.name) == hold.slug)
            .name;
        hold.held ? held.add(name) : held.remove(name);
        return _ok(consoleView.toJson());
      case ('GET', ApiPaths.consoleHistory):
        if (!console) return _refuse(ApiErrorCode.unauthorized);
        return _ok(history.toJson());
      case ('POST', ApiPaths.buyHint):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final hint = BuyHintRequestMapper.fromJson(request.body);
        if (!_buy(hint)) return _refuse(ApiErrorCode.actionNotPossible);
        boughtHints.add(hint);
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.sideTaskChoice):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final choice = SideTaskChoiceRequestMapper.fromJson(request.body);
        final task = sideTask;
        if (task == null || task.id != choice.id) {
          return _refuse(ApiErrorCode.actionNotPossible);
        }
        sideTaskChoices.add(choice);
        sideTask = task.copyWith(
          answer: [...task.answer]..[choice.row] = choice.choice,
        );
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.submitSideTask):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final submission = SubmitSideTaskRequestMapper.fromJson(request.body);
        final task = sideTask;
        if (task == null ||
            task.id != submission.id ||
            !listEquals(task.answer, submission.answer)) {
          return _refuse(ApiErrorCode.actionNotPossible);
        }
        sideTaskSubmissions.add(submission);
        if (task.board is AttackBoard) {
          sideTask = task.copyWith(
            state: SideTaskState.solved,
            remaining: null,
            resolution: attackWaiting,
          );
          return _ok(companyView(company).toJson());
        }
        final resolution = sideTaskResolution!;
        sideTask = task.copyWith(
          state: resolution.points > 0
              ? SideTaskState.solved
              : SideTaskState.notSolved,
          remaining: null,
          resolution: resolution,
        );
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.dismissSideTask):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        sideTaskDismissals.add(body['id'] as String);
        sideTask = afterDismissal;
        return _ok(companyView(company).toJson());
      case ('POST', ApiPaths.sideTaskChecksum):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        final checksum = SideTaskChecksumRequestMapper.fromJson(request.body);
        sideTaskChecksums.add(checksum);
        return _ok(SideTaskChecksum(checksums[checksum.content]!).toJson());
      case ('POST', ApiPaths.sideTaskCheck):
        if (company == null) return _refuse(ApiErrorCode.unauthorized);
        sideTaskChecks.add(SideTaskCheckRequestMapper.fromJson(request.body));
        return _ok(SideTaskCheckResult(matches: sideTaskCheckMatches).toJson());
      case ('POST', ApiPaths.consoleAddress):
        if (!console) return _refuse(ApiErrorCode.unauthorized);
        selectedAddress = body['address'] as String;
        return _ok(consoleView.toJson());
      case ('POST', ApiPaths.consoleRefreshAddresses):
        if (!console) return _refuse(ApiErrorCode.unauthorized);
        gameAddresses = addressesInNetwork ?? gameAddresses;
        return _ok(consoleView.toJson());
      case ('POST', ApiPaths.consoleResetOnboarding):
        if (!console) return _refuse(ApiErrorCode.unauthorized);
        final slug = body['slug'] as String;
        resets.add(slug);
        companies = [
          for (final c in companies)
            slugOf(c.name) == slug
                ? CompanySummary(
                    name: c.name,
                    operational: false,
                    tutorialPassed: c.tutorialPassed,
                  )
                : c,
        ];
        return _ok(consoleView.toJson());
      default:
        return http.Response('Not found', 404);
    }
  }

  /// Adds the next hint to the request at the counter; false if there is none.
  bool _buy(BuyHintRequest hint) {
    for (final (index, slot) in counter.indexed) {
      final request = slot.request;
      final hints = request?.hints;
      if (request?.id != hint.caseId || hints == null) continue;
      if (hints.nextPrice == null || hint.level != hints.texts.length + 1) {
        return false;
      }
      counter = [...counter]
        ..[index] = CounterSlot(
          request: request!.copyWith(
            hints: Hints(
              texts: [...hints.texts, 'Hinweis Stufe ${hint.level}'],
              nextPrice: hint.level == 3 ? null : 2,
            ),
          ),
        );
      return true;
    }
    return false;
  }

  void _record(ConnectionCase connection, SignatureCheckRequest check) {
    String name(String fingerprint) => [
      ...connection.chain,
      certificate('TrustNet Root'),
      for (final entry in directory) entry.certificate,
    ].firstWhere((c) => c.fingerprint == fingerprint).fingerprint.substring(3);
    final result = SignatureCheck(
      certificate: check.certificate,
      certificateName: name(check.certificate),
      keyOrigin: check.keyOrigin,
      keyCertificate: check.keyCertificate,
      keyName: name(check.keyCertificate),
      matches: steps.matches,
    );
    gate = [
      for (final slot in gate)
        if (slot.connection?.id == connection.id)
          GateSlot(
            connection: slot.connection!.copyWith(
              checks: [...slot.connection!.checks, result],
            ),
          )
        else
          slot,
    ];
  }

  http.Response _session(String name) {
    final token = 'company-${_companySessions++}';
    companyTokens[token] = name;
    return _ok(CompanySession(token: token, view: companyView(name)).toJson());
  }

  http.Response _ok(String body) => _json(body, 200);

  http.Response _refuse(ApiErrorCode code) => _json(
    ApiError(code).toJson(),
    code == ApiErrorCode.unauthorized ? 401 : 400,
  );

  http.Response _json(String body, int statusCode) => http.Response.bytes(
    utf8.encode(body),
    statusCode,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// The figures of a company at the console.
class ConsoleStats {
  const ConsoleStats({
    this.counter = none,
    this.gate = none,
    this.points = 0,
    this.since,
    this.notice,
    this.hints = 0,
    this.sideTask,
  });

  final int hints;
  final SideTaskState? sideTask;

  final NoticeRecord? notice;

  static const none = DeskTally(right: 0, wrong: 0, expired: 0, open: 0);

  final DeskTally counter;
  final DeskTally gate;
  final int points;
  final Duration? since;
}

class FakeChannel extends Fake implements WebSocketChannel {
  FakeChannel({required bool connects}) {
    if (connects) {
      ready = Future.value();
    } else {
      ready = Future.error(WebSocketChannelException('blocked'))..ignore();
    }
  }

  @override
  late final Future<void> ready;

  final _messages = StreamController<dynamic>();

  bool closed = false;

  @override
  Stream<dynamic> get stream => _messages.stream;

  @override
  late final WebSocketSink sink = _FakeSink(this);

  void send() {
    if (!_messages.isClosed) _messages.add('changed');
  }

  void drop() {
    closed = true;
    if (!_messages.isClosed) _messages.close();
  }
}

class _FakeSink extends Fake implements WebSocketSink {
  _FakeSink(this.channel);

  final FakeChannel channel;

  @override
  Future<void> close([int? closeCode, String? closeReason]) async =>
      channel.drop();
}

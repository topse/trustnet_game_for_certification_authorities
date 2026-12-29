import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/api/api.dart';
import 'package:trustnet_server/application/game_journal.dart';
import 'package:trustnet_server/application/game_service.dart';
import 'package:trustnet_server/application/recorded_game.dart';
import 'package:trustnet_server/application/restoration.dart';
import 'package:trustnet_server/domain/game/game.dart' hide ConnectionCase;
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_type.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide BasicConstraints;

const password = 'kennwort';
const addresses = ['http://192.168.1.20:4211', 'http://10.0.0.5:4211'];

/// One kind of case at the gate and only legitimate requests at the counter, on
/// each level of difficulty.
const attacksAtGate = LevelShares(
  easy: _attacks,
  normal: _attacks,
  hard: _attacks,
);
const neighboursAtGate = LevelShares(
  easy: _neighbours,
  normal: _neighbours,
  hard: _neighbours,
);
const studentsAtGate = LevelShares(
  easy: _students,
  normal: _students,
  hard: _students,
);

/// Only attacks at the counter and neighbours at the gate.
const attacksAtCounter = LevelShares(
  easy: _counterAttacks,
  normal: _counterAttacks,
  hard: _counterAttacks,
);

const _attacks = CaseShares(
  counterAttack: 0,
  gateAttack: 100,
  gateStudent: 0,
  gateNeighbour: 0,
);
const _neighbours = CaseShares(
  counterAttack: 0,
  gateAttack: 0,
  gateStudent: 0,
  gateNeighbour: 100,
);
const _students = CaseShares(
  counterAttack: 0,
  gateAttack: 0,
  gateStudent: 100,
  gateNeighbour: 0,
);
const _counterAttacks = CaseShares(
  counterAttack: 100,
  gateAttack: 0,
  gateStudent: 0,
  gateNeighbour: 100,
);

/// One of the committed test keys; generating keys would be slow.
PrivateKey fixtureKey(String name) => _keys[name] ??= readPrivateKey(
  File('test/pki/fixtures/key_$name.pem').readAsBytesSync(),
);

final _keys = <String, PrivateKey>{};

/// Customer keys without the cost of generating them: the fixtures in turn, or
/// none at all while [empty].
class TestKeys implements KeySource {
  TestKeys({this.empty = false});

  bool empty;

  int _taken = 0;
  final _arrivals = StreamController<void>.broadcast(sync: true);

  /// How many there are although it is [empty].
  int _left = 0;

  @override
  PrivateKey? take() {
    if (empty && _left == 0) return null;
    if (empty) _left--;
    return fixtureKey(const ['customer', 'attacker'][_taken++ % 2]);
  }

  @override
  Stream<void> get arrivals => _arrivals.stream;

  /// A single key is there.
  void arriveOne() {
    _left++;
    _arrivals.add(null);
  }

  /// Keys are there from now on.
  void arrive() {
    empty = false;
    _arrivals.add(null);
  }
}

/// Keeps in memory what a start would find.
class TestJournal implements GameJournal {
  String? _header;
  List<GameStep> _steps = [];

  /// Not written before its first step.
  String? _next;

  /// As it is now; null if there is none.
  StoredGame? get stored => switch (_header) {
    null => null,
    final header => StoredGame(header, [..._steps]),
  };

  set stored(StoredGame? game) {
    _header = game?.header;
    _steps = [...?game?.steps];
  }

  @override
  void begin(String header, {required bool replace}) {
    _next = header;
    if (replace) _write();
  }

  void _write() {
    _header = _next;
    _next = null;
    _steps = [];
  }

  @override
  void append(GameStep step) {
    if (_next != null) _write();
    _steps.add(step);
  }
}

/// Counts the draws of side tasks in memory.
class TestDraws implements SideTaskDraws {
  TestDraws([Map<SideTaskKind, int> counts = const {}]) : _counts = {...counts};

  final Map<SideTaskKind, int> _counts;

  @override
  int countOf(SideTaskKind kind) => _counts[kind] ?? 0;

  @override
  void add(SideTaskKind kind) => _counts[kind] = countOf(kind) + 1;
}

/// A sort of side task with three rows and four options. The last row takes any
/// answer; the solution of the others follows from the random numbers.
class TestTask implements SideTaskType {
  const TestTask(this.kind, {this.minRound = 1});

  @override
  final SideTaskKind kind;
  @override
  final int minRound;
  @override
  String get title => 'Probe ${kind.name}';

  @override
  SideTaskInstance build(SideTaskContext context) => SideTaskInstance(
    task: 'Ordne zu.',
    board: PlainBoard(
      ChoiceBoard(
        rows: ['eins ${context.company.name}', 'zwei', 'drei'],
        options: const ['A', 'B', 'C', 'D'],
      ),
    ),
    choices: const [4, 4, 4],
    start: const [null, null, null],
    solution: [context.random.nextInt(4), context.random.nextInt(4), null],
    notes: const ['weil', null, null],
    explanation: 'Das ist die GEHEIME Erklärung.',
  );
}

/// Root and neighbour companies as a first start at [now] would make them.
Authorities testAuthorities(DateTime now) => createAuthorities(
  rootKey: fixtureKey('root'),
  neighbourKeys: {
    'alpentrust': fixtureKey('other_ca'),
    'hansesign': fixtureKey('second'),
    'rheincert': fixtureKey('other_root'),
  },
  foreignRootKey: fixtureKey('openssl'),
  foreignCaKey: fixtureKey('attacker'),
  sampleRootKey: fixtureKey('customer'),
  sampleCaKey: fixtureKey('second'),
  sampleServerKey: fixtureKey('openssl'),
  now: now,
  random: Random(3),
);

/// A service with deterministic clock and randomness behind its interface.
class TestServer {
  TestServer({
    Clock? clock,
    String downloadsDir = 'gibtsnicht',
    GameConfig config = const GameConfig(),
    List<SideTaskType> sideTaskTypes = const [],
    SideTaskDraws? sideTaskDraws,
  }) {
    surroundings = GameSurroundings(
      clock: clock ?? Clock(() => now),
      random: Random(7),
      authorities: testAuthorities(now),
      keys: keys,
      sideTaskTypes: sideTaskTypes,
      sideTaskDraws: sideTaskDraws ?? TestDraws(),
      journal: journal,
      config: config,
    );
    _serve(RecordedGame(surroundings), downloadsDir, consoleRandom: Random(9));
  }

  /// A server started again after [before] has stopped, with a journal that
  /// holds the [stored] game, by default everything [before] has written.
  TestServer._restarted(
    TestServer before, {
    required StoredGame stored,
    GameConfig? config,
    Authorities? authorities,
  }) : now = before.now {
    journal.stored = stored;
    final old = before.surroundings;
    surroundings = GameSurroundings(
      clock: Clock(() => now),
      random: Random(8),
      authorities: authorities ?? old.authorities,
      keys: keys,
      sideTaskTypes: old.sideTaskTypes,
      sideTaskDraws: old.sideTaskDraws,
      journal: journal,
      config: config ?? old.config,
    );
  }

  /// See [TestServer._restarted].
  Future<TestServer> restarted({
    StoredGame? stored,
    GameConfig? config,
    Authorities? authorities,
  }) async {
    final server = TestServer._restarted(
      this,
      stored: stored ?? journal.stored!,
      config: config,
      authorities: authorities,
    );
    final (record, restoration) = await RecordedGame.restore(
      stored ?? journal.stored!,
      server.surroundings,
    );
    server
      ..restoration = restoration
      .._serve(record, 'gibtsnicht', consoleRandom: Random(10));
    return server;
  }

  void _serve(
    RecordedGame record,
    String downloadsDir, {
    required Random consoleRandom,
  }) {
    service = GameService(
      record: record,
      random: consoleRandom,
      keys: keys,
      password: password,
      addresses: (all: addresses, preselected: addresses.first),
      findAddresses: () async => inNetwork,
    );
    handler = trustnetHandler(
      service: service,
      downloadsDir: downloadsDir,
      client: (request) => Response.ok('client'),
    );
    addTearDown(service.close);
  }

  DateTime now = DateTime.utc(2027, 1, 11, 8);

  final TestKeys keys = TestKeys();
  final TestJournal journal = TestJournal();
  late final GameSurroundings surroundings;

  /// Set after [restarted].
  late final Restoration restoration;

  /// What the service finds when it looks for addresses again.
  GameAddresses inNetwork = (all: addresses, preselected: addresses.first);

  late final GameService service;
  late final Handler handler;

  Future<Response> send(
    String method,
    String path, {
    String? body,
    String? token,
    Map<String, String> headers = const {},
  }) async => handler(
    Request(
      method,
      Uri.parse('http://localhost:4211$path'),
      body: body,
      headers: {
        ...headers,
        if (token != null) HttpHeaders.authorizationHeader: 'Bearer $token',
      },
    ),
  );

  Future<Response> handlePostBytes(String path, List<int> body) async =>
      handler(
        Request('POST', Uri.parse('http://localhost:4211$path'), body: body),
      );

  /// The body of an answer that has to be successful.
  Future<String> get(String path, {String? token}) async =>
      _ok(await send('GET', path, token: token));

  Future<String> post(String path, Object body, {String? token}) async =>
      _ok(await send('POST', path, body: jsonEncode(body), token: token));

  Future<CompanySession> found(String name) async =>
      CompanySessionMapper.fromJson(
        await post(ApiPaths.companies, {'name': name}),
      );

  Future<CompanySession> join(String joinCode) async =>
      CompanySessionMapper.fromJson(
        await post(ApiPaths.joinCompany, {'joinCode': joinCode}),
      );

  /// The file is passed as its bytes.
  Future<Response> submit(String token, List<int> file) => send(
    'POST',
    ApiPaths.submitCaRequest,
    body: jsonEncode({'content': base64.encode(file)}),
    token: token,
  );

  Future<CompanyView> submitted(String token, List<int> file) async =>
      CompanyViewMapper.fromJson(await _ok(await submit(token, file)));

  Future<CompanyView> confirm(String token, String fingerprint) async =>
      CompanyViewMapper.fromJson(
        await post(ApiPaths.confirmCaImport, {
          'fingerprint': fingerprint,
        }, token: token),
      );

  Future<Response> publish(String token, List<int> file) => send(
    'POST',
    ApiPaths.publishRevocationList,
    body: jsonEncode({'content': base64.encode(file)}),
    token: token,
  );

  /// The verdict "issue" with the certificate file as its bytes.
  Future<Response> issue(String token, String caseId, List<int> file) => send(
    'POST',
    ApiPaths.issueCertificate,
    body: jsonEncode({'caseId': caseId, 'content': base64.encode(file)}),
    token: token,
  );

  Future<Response> judge(
    String token,
    String caseId,
    Decision decision, [
    RejectionReason? reason,
  ]) => send(
    'POST',
    ApiPaths.gateVerdict,
    body: GateVerdictRequest(
      caseId: caseId,
      decision: decision,
      reason: reason,
    ).toJson(),
    token: token,
  );

  Future<Response> refuse(String token, String caseId, RefusalReason reason) =>
      send(
        'POST',
        ApiPaths.refuseRequest,
        body: RefuseRequestRequest(caseId: caseId, reason: reason).toJson(),
        token: token,
      );

  /// Confirms the briefings up to that of the [round], by default all of them.
  Future<CompanyView> confirmBriefings(String token, {int? round}) async =>
      CompanyViewMapper.fromJson(
        await post(ApiPaths.confirmBriefings, {
          'round': round ?? (await company(token)).briefings.last.round,
        }, token: token),
      );

  Future<CompanyView> closeBriefing(String token, String caseId) async =>
      CompanyViewMapper.fromJson(
        await post(ApiPaths.closeBriefing, {'caseId': caseId}, token: token),
      );

  /// Founds an operational company; its CA has the key [caKey].
  Future<String> onboarded(String name, {String caKey = 'ca'}) async {
    final token = (await found(name)).token;
    final signed = await submitted(
      token,
      buildCsr(
        subject: DistinguishedName.of(commonName: '$name CA'),
        key: fixtureKey(caKey),
      ).encoded,
    );
    await confirm(token, signed.onboarding.issued!.certificate.fingerprint);
    return token;
  }

  /// Confirms the briefings of the running round and gets its briefing cases
  /// out of the way, both judged rightly. Both desks then hold cases that
  /// count. The certificate issued here goes into circulation.
  Future<void> passBriefing(
    String token, {
    String company = 'NordCert',
    String caKey = 'ca',
  }) async {
    final desk = (await confirmBriefings(token)).desk!;
    if (desk.counter.first.request case RequestCase(
      briefing: true,
      :final id,
      :final request,
    )) {
      if (desk.refusalReasons.isEmpty) {
        final certificate = signRequest(
          request.csrPem,
          now: now,
          company: company,
          signingKey: fixtureKey(caKey),
        );
        await _ok(await issue(token, id, certificate.encoded));
      } else {
        // Z1 in round 2, N1 in round 3.
        final reason = desk.refusalReasons.length == 1
            ? RefusalReason.rights
            : RefusalReason.notOwner;
        await _ok(await refuse(token, id, reason));
      }
      await closeBriefing(token, id);
    }
    if (desk.gate.first.connection case ConnectionCase(
      briefing: true,
      :final id,
    )) {
      // K1, Z2, N5 and S2.
      final reason = switch (desk.rejectionReasons.length) {
        2 => RejectionReason.chain,
        5 => RejectionReason.caRight,
        7 => RejectionReason.targetName,
        _ => RejectionReason.revoked,
      };
      await _ok(await judge(token, id, Decision.reject, reason));
      await closeBriefing(token, id);
    }
  }

  Future<SettlementsView> settlements(String token) async =>
      SettlementsViewMapper.fromJson(
        await get(ApiPaths.settlements, token: token),
      );

  Future<ConsoleView> console(String token) async =>
      ConsoleViewMapper.fromJson(await get(ApiPaths.console, token: token));

  Future<DirectoryView> directory(String token) async =>
      DirectoryViewMapper.fromJson(await get(ApiPaths.directory, token: token));

  Future<void> leave(String token) =>
      post(ApiPaths.leaveCompany, const {}, token: token);

  Future<CompanyView> company(String token) async =>
      CompanyViewMapper.fromJson(await get(ApiPaths.company, token: token));

  Future<ProjectionView> projection() async =>
      ProjectionViewMapper.fromJson(await get(ApiPaths.projection));

  Future<ConsoleSession> login() async => ConsoleSessionMapper.fromJson(
    await post(ApiPaths.consoleLogin, {'password': password}),
  );

  Future<ConsoleView> act(
    String token,
    GameAction action, {
    SettlementStep? shownStep,
    int? round,
  }) async => ConsoleViewMapper.fromJson(
    await _ok(
      await send(
        'POST',
        ApiPaths.consoleAction,
        body: GameActionRequest(
          action,
          shownStep: shownStep,
          round: round,
        ).toJson(),
        token: token,
      ),
    ),
  );

  /// The next rounds will be this hard.
  Future<ConsoleView> select(String token, Difficulty difficulty) async => set(
    token,
    (await console(token)).settings.copyWith(difficulty: difficulty),
  );

  Future<ConsoleView> set(String token, GameSettings settings) async =>
      ConsoleViewMapper.fromJson(
        await post(ApiPaths.consoleSettings, settings.toMap(), token: token),
      );

  Future<ConsoleView> showNextStep(String token) async => act(
    token,
    GameAction.showNextStep,
    shownStep: (await console(token)).settlement!.step,
  );

  Future<String> _ok(Response response) async {
    final body = await response.readAsString();
    expect(response.statusCode, 200, reason: body);
    return body;
  }
}

/// Confirms the briefings of the running round for the [company] and gets its
/// briefing cases out of the way, both judged rightly. Both desks then hold
/// cases that count, and nobody meets the certificate issued here.
void passBriefing(
  Game game,
  Company company, {
  required DateTime now,
  String caKey = 'ca',
}) {
  game
    ..confirmBriefings(company, game.issuedBriefings.last.round)
    ..advance();
  final request = game.deskOf(company)?.first.open;
  if (request != null && request.briefing && request.request.attack != null) {
    game
      ..refuseRequest(
        company,
        request.id,
        request.request.attack!.rightReasons.first,
      )
      ..closeBriefing(company, request.id);
  } else if (request != null && request.briefing) {
    game.issueCertificate(
      company,
      request.id,
      signRequest(
        request.request.csr.toPem(),
        now: now,
        company: company.name,
        signingKey: fixtureKey(caKey),
      ).encoded,
    );
    // As if it had been presented as often as it may be.
    company.counter.issued.last.presentedTo.addAll([
      for (var i = 0; i < game.config.maxPresentations; i++) 'somebody $i',
    ]);
    game.closeBriefing(company, request.id);
  }
  final connection = game.gateOf(company)?.first.open;
  if (connection != null && connection.briefing) {
    game
      ..judgeConnection(
        company,
        connection.id,
        Decision.reject,
        (connection.source as AttackSource).rightReasons.first,
      )
      ..closeBriefing(company, connection.id);
  }
  game.advance();
}

/// The certificate a team makes in XCA for the request [csrPem], by default a
/// flawless one of the company whose CA has the key `ca`. The parameters are
/// what a team can get wrong. The serial number follows from [serialSeed].
Certificate signRequest(
  String csrPem, {
  required DateTime now,
  String company = 'NordCert',
  String? issuerName,
  PrivateKey? signingKey,
  String? hostName,
  bool isCa = false,
  Set<KeyUsage> keyUsage = const {
    KeyUsage.digitalSignature,
    KeyUsage.keyEncipherment,
  },
  Set<ExtendedKeyUsage>? extendedKeyUsage = const {ExtendedKeyUsage.serverAuth},
  int serialSeed = 5,
}) {
  final csr = readCsr(utf8.encode(csrPem));
  final subject = hostName == null
      ? csr.subject
      : DistinguishedName.of(commonName: hostName);
  return buildCertificate(
    subject: subject,
    publicKey: csr.publicKey,
    issuer: DistinguishedName.of(
      commonName: issuerName ?? '$company CA',
      organization: issuerName == null ? company : null,
    ),
    signingKey: signingKey ?? fixtureKey('ca'),
    notBefore: now.subtract(const Duration(days: 1)),
    notAfter: now.add(const Duration(days: 365)),
    random: Random(serialSeed),
    extensions: CertificateExtensions(
      dnsNames: hostName == null ? csr.extensions.dnsNames : [hostName],
      basicConstraints: BasicConstraints(isCa: isCa),
      keyUsage: keyUsage,
      extendedKeyUsage: extendedKeyUsage,
    ),
  );
}

/// Expects a refusal with this status and code.
Future<void> expectRefusal(
  Future<Response> answer,
  int status,
  ApiErrorCode code,
) async {
  final response = await answer;
  final body = await response.readAsString();
  expect(response.statusCode, status, reason: body);
  expect(response.mimeType, 'application/json');
  expect(ApiErrorMapper.fromJson(body).code, code);
}

/// A file of the PKI samples (test/pki/fixtures).
List<int> fixture(String name) =>
    File('test/pki/fixtures/$name').readAsBytesSync();

import 'dart:convert';
import 'dart:math';

import 'package:shelf/shelf.dart' show Response;
import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart' hide ConnectionCase;
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_type.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_types.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide BasicConstraints;

import 'practice_chain.dart';
import 'support.dart';

/// Draws the chain puzzle in round 1: a class can solve it by looking.
TestDraws chainPuzzleFirst() => TestDraws({
  SideTaskKind.keyMatch: 1,
  SideTaskKind.certAssembly: 1,
  SideTaskKind.findOriginal: 1,
  SideTaskKind.breakIn: 1,
});

/// A company played by a program. What it does follows from what it sees, some
/// of it right and some wrong.
class Player {
  Player(this.name, this.caKey);

  final String name;
  String caKey;

  /// Empty until the company is founded.
  String token = '';

  int _requests = 0;
  int _connections = 0;
  int issuedFaulty = 0;
  final _hinted = <String>{};
}

/// A whole game over the interface (Architektur.md §9).
class Playthrough {
  Playthrough({
    int companies = 4,
    GameConfig config = const GameConfig(),
    List<SideTaskType>? types,
    this.tick = const Duration(seconds: 40),
    this.checkpoint,
  }) : server = TestServer(
         config: config,
         sideTaskTypes: types ?? sideTaskTypes,
         sideTaskDraws: chainPuzzleFirst(),
       ),
       players = [
         for (var i = 0; i < companies; i++)
           Player(_names[i], _caKeys[i % _caKeys.length]),
       ];

  static const _names = [
    ...['NordCert', 'SuedCert', 'WestSign', 'OstTrust', 'BergKey'],
    ...['SeeRoot', 'WaldCert', 'HeideSign', 'InselTrust', 'StadtKey'],
    ...['DorfRoot', 'FeldCert', 'MoorSign', 'KliffTrust', 'WattKey'],
  ];
  static const _caKeys = ['ca', 'second', 'other_ca', 'openssl'];

  final TestServer server;
  final List<Player> players;

  /// How much time passes between two looks at the desk.
  final Duration tick;

  /// Called between the steps of the game.
  final Future<void> Function()? checkpoint;

  late final String console;

  Future<void> _pass() async => checkpoint?.call();

  Future<void> run() async {
    console = (await server.login()).token;
    await _lobby();
    await _tutorial();
    for (var round = 1; round <= 4; round++) {
      await _round(round);
      await _settlement(round);
    }
    await act(GameAction.endGame);
  }

  Future<void> act(GameAction action) async {
    await server.act(console, action);
    await _pass();
  }

  /// The answer to a request a player gets wrong now and then, so that it may
  /// be refused. Only a mistake of the server is an error.
  Future<Response> _try(Future<Response> answer) async {
    final response = await answer;
    expect(response.statusCode, anyOf(200, 400, 409));
    await _pass();
    return response;
  }

  /// Why requests have been refused so far.
  final refused = <ApiErrorCode>{};

  /// A request that has to be refused for this [code]. It leaves no trace: the
  /// journal stays as it is, and so does the game, or the next comparison with
  /// a restored one shows it.
  Future<void> _refuse(
    ApiErrorCode code,
    String path,
    Map<String, Object?> body, {
    String? token,
  }) async {
    // Does what is due by now.
    await server.projection();
    final steps = server.journal.stored?.steps.length;
    await expectRefusal(
      server.send('POST', path, body: jsonEncode(body), token: token),
      switch (code) {
        ApiErrorCode.actionNotPossible ||
        ApiErrorCode.notDuringRound ||
        ApiErrorCode.caseClosed => 409,
        _ => 400,
      },
      code,
    );
    expect(server.journal.stored?.steps.length, steps, reason: '$path $code');
    refused.add(code);
    await _pass();
  }

  /// The same for a file handed in.
  Future<void> _refuseFile(
    ApiErrorCode code,
    String path,
    List<int> file, {
    required String token,
    Map<String, Object?> also = const {},
  }) => _refuse(code, path, {
    ...also,
    'content': base64.encode(file),
  }, token: token);

  /// The files no company may hand in for its CA.
  Future<void> _refusedCaRequests(String token) async {
    final wrongSignature = [...fixture('ca_request.der')];
    wrongSignature[wrongSignature.length - 1] ^= 1;
    for (final (code, file) in [
      (ApiErrorCode.notACsr, fixture('ca.pem')),
      (ApiErrorCode.csrSignatureInvalid, wrongSignature),
      (ApiErrorCode.csrKeyUnsuitable, fixture('ec_request.pem')),
      (ApiErrorCode.containsPrivateKey, fixture('key_ca.pem')),
    ]) {
      await _refuseFile(code, ApiPaths.submitCaRequest, file, token: token);
    }
  }

  /// What the console can't do outside of a round.
  Future<void> _refusedActions(Iterable<GameAction> actions) async {
    for (final action in actions) {
      await _refuse(
        ApiErrorCode.actionNotPossible,
        ApiPaths.consoleAction,
        GameActionRequest(action).toMap(),
        token: console,
      );
    }
  }

  Future<void> _refusedInRound(int round) async {
    final player = players.first;
    final token = player.token;
    final desk = (await server.company(token)).desk!;
    final request = [for (final slot in desk.counter) ?slot.request].first;
    final connection = [for (final slot in desk.gate) ?slot.connection].first;
    final [certificate, sentAlong] = connection.chain;

    for (final (code, file) in [
      (ApiErrorCode.notACertificate, utf8.encode('Hallo')),
      (ApiErrorCode.certificateKeyMismatch, fixture('leaf_sha256.pem')),
      (ApiErrorCode.containsPrivateKey, fixture('key_ca.pem')),
    ]) {
      await _refuseFile(
        code,
        ApiPaths.issueCertificate,
        file,
        token: token,
        also: {'caseId': request.id},
      );
    }
    for (final (code, path, body) in [
      (
        ApiErrorCode.caseClosed,
        ApiPaths.issueCertificate,
        {'caseId': 'keiner', 'content': base64.encode(fixture('ca.pem'))},
      ),
      (
        ApiErrorCode.caseClosed,
        ApiPaths.refuseRequest,
        const RefuseRequestRequest(
          caseId: 'keiner',
          reason: RefusalReason.rights,
        ).toMap(),
      ),
      (
        ApiErrorCode.caseClosed,
        ApiPaths.gateVerdict,
        const GateVerdictRequest(
          caseId: 'keiner',
          decision: Decision.trust,
        ).toMap(),
      ),
      (
        ApiErrorCode.invalidRequest,
        ApiPaths.gateVerdict,
        GateVerdictRequest(
          caseId: connection.id,
          decision: Decision.reject,
        ).toMap(),
      ),
      (
        ApiErrorCode.invalidRequest,
        ApiPaths.signatureCheck,
        SignatureCheckRequest(
          caseId: connection.id,
          certificate: 'keins',
          keyOrigin: KeyOrigin.sentAlong,
          keyCertificate: sentAlong.fingerprint,
          completed: true,
        ).toMap(),
      ),
      (
        ApiErrorCode.caseClosed,
        ApiPaths.signatureCheck,
        SignatureCheckRequest(
          caseId: 'keiner',
          certificate: certificate.fingerprint,
          keyOrigin: KeyOrigin.sentAlong,
          keyCertificate: sentAlong.fingerprint,
          completed: true,
        ).toMap(),
      ),
      (
        ApiErrorCode.caseClosed,
        ApiPaths.buyHint,
        const BuyHintRequest(caseId: 'keiner', level: 1).toMap(),
      ),
      (
        ApiErrorCode.actionNotPossible,
        ApiPaths.buyHint,
        BuyHintRequest(caseId: connection.id, level: 3).toMap(),
      ),
      (
        ApiErrorCode.caseClosed,
        ApiPaths.sideTaskChoice,
        const SideTaskChoiceRequest(id: 'keiner', row: 0, choice: 0).toMap(),
      ),
      (
        ApiErrorCode.caseClosed,
        ApiPaths.submitSideTask,
        const SubmitSideTaskRequest(id: 'keiner', answer: []).toMap(),
      ),
      (
        ApiErrorCode.caseClosed,
        ApiPaths.dismissSideTask,
        const DismissSideTaskRequest('keiner').toMap(),
      ),
    ]) {
      await _refuse(code, path, body, token: token);
    }
    if (round == 4) {
      for (final (code, file) in [
        (ApiErrorCode.notARevocationList, fixture('ca.pem')),
        (ApiErrorCode.revocationListSignatureInvalid, fixture('crl.pem')),
      ]) {
        await _refuseFile(
          code,
          ApiPaths.publishRevocationList,
          file,
          token: players[1].token,
        );
      }
    } else {
      await _refuseFile(
        ApiErrorCode.actionNotPossible,
        ApiPaths.publishRevocationList,
        fixture('crl.pem'),
        token: token,
      );
    }
    await _refuse(
      ApiErrorCode.notDuringRound,
      ApiPaths.consoleResetOnboarding,
      {'slug': (await server.company(token)).slug},
      token: console,
    );
    await _refuse(ApiErrorCode.unknownCompany, ApiPaths.consoleHold, {
      'slug': 'keine',
      'held': true,
    }, token: console);
    await _refuse(
      ApiErrorCode.actionNotPossible,
      ApiPaths.consoleSettings,
      (await server.console(console)).settings.toMap(),
      token: console,
    );
    await _refusedActions(const [
      GameAction.startRound,
      GameAction.resumeRound,
      GameAction.showNextStep,
    ]);
  }

  Future<void> _lobby() async {
    for (final player in players) {
      player.token = (await server.found(player.name)).token;
      await _pass();
    }
    for (final (code, name) in [
      (ApiErrorCode.companyNameLength, 'a'),
      (ApiErrorCode.companyNameReserved, 'TrustNet 2'),
      (ApiErrorCode.companyNameUnusable, '??'),
      (ApiErrorCode.companyNameTaken, players.first.name),
    ]) {
      await _refuse(code, ApiPaths.companies, {'name': name});
    }
    await _refuse(ApiErrorCode.unknownJoinCode, ApiPaths.joinCompany, {
      'joinCode': '000000',
    });
    await _refuseFile(
      ApiErrorCode.actionNotPossible,
      ApiPaths.submitCaRequest,
      fixture('ca_request.der'),
      token: players.first.token,
    );
    await _refusedActions(const [GameAction.startRound, GameAction.endGame]);
    // A second device comes, a company nobody wants goes.
    final first = await server.company(players.first.token);
    await server.join(first.joinCode);
    await server.leave((await server.found('Irrtum')).token);
    await _pass();
  }

  Future<void> _tutorial() async {
    await act(GameAction.openTutorial);
    await _refusedCaRequests(players.first.token);
    await _refuse(
      ApiErrorCode.invalidRequest,
      ApiPaths.consoleSettings,
      (await server.console(console)).settings
          .copyWith(roundMinutes: 1000)
          .toMap(),
      token: console,
    );
    for (final player in players) {
      await _onboard(player);
    }
    final chain = PracticeChain(server.now);
    final token = players.first.token;
    Future<TutorialResult> submit(TutorialStep step, [List<int>? file]) async {
      final body = await server.post(ApiPaths.tutorial, {
        'step': step.name,
        'content': file == null ? null : base64.encode(file),
      }, token: token);
      await _pass();
      return TutorialResultMapper.fromJson(body);
    }

    expect((await submit(TutorialStep.database)).faults, isEmpty);
    await _refuse(ApiErrorCode.invalidRequest, ApiPaths.tutorial, {
      'step': TutorialStep.keyPair.name,
      'content': null,
    }, token: token);
    await _refuseFile(
      ApiErrorCode.containsPrivateKey,
      ApiPaths.tutorial,
      fixture('key_ca.pem'),
      token: token,
      also: {'step': TutorialStep.keyPair.name},
    );
    await _refuse(
      ApiErrorCode.actionNotPossible,
      ApiPaths.station,
      const StationRequest(station: Station.sign, stage: 0, answer: 0).toMap(),
      token: token,
    );
    expect(
      (await submit(TutorialStep.keyPair, utf8.encode('Hallo'))).faults,
      isNotEmpty,
    );
    for (final (step, file) in [
      (TutorialStep.keyPair, utf8.encode(chain.publicKey().toPem())),
      (TutorialStep.practiceRoot, chain.root().encoded),
      (TutorialStep.subCaRequest, chain.request().encoded),
      (TutorialStep.subCa, chain.subCa().encoded),
      (TutorialStep.serverCertificate, chain.server().encoded),
      (TutorialStep.revocation, chain.list([chain.server()]).encoded),
    ]) {
      expect((await submit(step, file)).faults, isEmpty, reason: step.name);
    }
    await _station(token, Station.sign);
    await act(GameAction.prepareRounds);
  }

  /// Clicks through a station; every second answer is a guess.
  Future<void> _station(String token, Station station) async {
    Future<void> click(StationRequest request) => _try(
      server.send(
        'POST',
        ApiPaths.station,
        body: request.toJson(),
        token: token,
      ),
    );
    await click(
      StationRequest(station: station, stage: 0, action: StationAction.start),
    );
    for (var guess = 0; guess < 60; guess++) {
      final run = (await server.company(token)).tutorial!.stations
          .singleWhere((s) => s.station == station)
          .run!;
      if (run.finished) return;
      final choice = run.choice;
      final action = run.possibleActions
          .where((a) => a != StationAction.start)
          .firstOrNull;
      await click(
        choice != null && choice.right == null
            ? StationRequest(
                station: station,
                stage: run.stage,
                answer: guess % choice.answers.length,
              )
            : StationRequest(
                station: station,
                stage: run.stage,
                action: action,
              ),
      );
    }
    fail('The station has no end.');
  }

  Future<void> _onboard(Player player) async {
    await _try(server.submit(player.token, utf8.encode('Hallo')));
    final signed = await server.submitted(
      player.token,
      buildCsr(
        subject: DistinguishedName.of(commonName: '${player.name} CA'),
        key: fixtureKey(player.caKey),
      ).encoded,
    );
    await _pass();
    await server.confirm(
      player.token,
      signed.onboarding.issued!.certificate.fingerprint,
    );
    await _pass();
  }

  Future<void> _round(int round) async {
    if (round == 3) await server.select(console, Difficulty.hard);
    await act(round == 1 ? GameAction.startRound : GameAction.startNextRound);
    for (final player in players) {
      await server.passBriefing(
        player.token,
        company: player.name,
        caKey: player.caKey,
      );
      await _pass();
    }
    await _refusedInRound(round);
    if (round == 1) await act(GameAction.extendRound);
    final held = (await server.console(console)).companies[1].slug;
    Future<void> hold(bool held_) async {
      await server.post(ApiPaths.consoleHold, {
        'slug': held,
        'held': held_,
      }, token: console);
      await _pass();
    }

    for (var i = 0; ; i++) {
      if (round == 2 && i == 3) await hold(true);
      if (round == 2 && i == 6) await hold(false);
      if (round == 3 && i == 4) {
        await act(GameAction.pauseRound);
        await _refusedActions(const [GameAction.pauseRound]);
        server.now = server.now.add(const Duration(minutes: 10));
        await _pass();
        await act(GameAction.resumeRound);
      }
      server.now = server.now.add(tick);
      for (final player in players) {
        if (!await _work(player, round)) return;
        await _pass();
      }
    }
  }

  /// Does what the desk of the [player] asks for; says whether it has one.
  Future<bool> _work(Player player, int round) async {
    final token = player.token;
    final view = await server.company(token);
    if (view.game.state != GameState.round) return false;
    final desk = view.desk!;
    for (final slot in desk.counter) {
      if (slot.request case final request?) {
        await _answer(player, desk, request);
      }
    }
    for (final slot in desk.gate) {
      if (slot.connection case final connection?) {
        await _judge(player, desk, connection, round);
      }
    }
    for (final complaint in desk.complaints) {
      await _try(
        server.issue(
          token,
          complaint.id,
          _certificate(player, complaint.request).encoded,
        ),
      );
    }
    if (desk.notice case final notice? when notice.revokedAfter == null) {
      await _buyHint(player, notice.id);
      await _publish(player, [
        notice.certificate,
        for (final complaint in desk.complaints) complaint.certificate,
      ]);
    }
    if (desk.sideTask case final task? when task.state == SideTaskState.open) {
      await _sideTask(player, task);
    }
    return true;
  }

  Certificate _certificate(
    Player player,
    CustomerRequest request, {
    bool faulty = false,
  }) => signRequest(
    request.csrPem,
    now: server.now,
    company: player.name,
    signingKey: fixtureKey(player.caKey),
    isCa: faulty,
    extendedKeyUsage: {
      request.purpose == CertificatePurpose.tlsClient
          ? ExtendedKeyUsage.clientAuth
          : ExtendedKeyUsage.serverAuth,
    },
    // Serial numbers have to differ within a company.
    serialSeed: player._requests + 100 * players.indexOf(player),
  );

  Future<void> _answer(Player player, DeskView desk, RequestCase request) {
    final turn = player._requests++;
    final reasons = desk.refusalReasons;
    if (turn % 4 == 3 && reasons.isNotEmpty) {
      return _try(
        server.refuse(
          player.token,
          request.id,
          reasons[turn ~/ 4 % reasons.length],
        ),
      );
    }
    // Left alone.
    if (turn % 9 == 5) return Future.value();
    final faulty = turn % 5 == 2;
    if (faulty) player.issuedFaulty++;
    return _try(
      server.issue(
        player.token,
        request.id,
        _certificate(player, request.request, faulty: faulty).encoded,
      ),
    );
  }

  Future<void> _judge(
    Player player,
    DeskView desk,
    ConnectionCase connection,
    int round,
  ) async {
    final turn = player._connections++;
    if (turn % 7 == 3) await _buyHint(player, connection.id);
    if (turn % 5 == 1) {
      for (final completed in [false, true]) {
        final [certificate, sentAlong] = connection.chain;
        await _try(
          server.send(
            'POST',
            ApiPaths.signatureCheck,
            body: SignatureCheckRequest(
              caseId: connection.id,
              certificate: certificate.fingerprint,
              keyOrigin: KeyOrigin.sentAlong,
              keyCertificate: sentAlong.fingerprint,
              completed: completed,
            ).toJson(),
            token: player.token,
          ),
        );
      }
    }
    // Left alone.
    if (turn % 11 == 6) return;
    final reasons = desk.rejectionReasons;
    final caRight = connection.chain.first.basicConstraints?.isCa ?? false;
    final reason = caRight && reasons.contains(RejectionReason.caRight)
        ? RejectionReason.caRight
        : turn.isEven
        ? reasons[turn ~/ 2 % reasons.length]
        : null;
    await _try(
      server.judge(
        player.token,
        connection.id,
        reason == null ? Decision.trust : Decision.reject,
        reason,
      ),
    );
  }

  Future<void> _buyHint(Player player, String caseId) async {
    if (!player._hinted.add(caseId)) return;
    await _try(
      server.send(
        'POST',
        ApiPaths.buyHint,
        body: BuyHintRequest(caseId: caseId, level: 1).toJson(),
        token: player.token,
      ),
    );
  }

  Future<void> _publish(Player player, List<CertificateDetails> revoked) =>
      _try(
        server.publish(
          player.token,
          buildCrl(
            issuer: DistinguishedName.of(commonName: '${player.name} CA'),
            signingKey: fixtureKey(player.caKey),
            revoked: {
              for (final certificate in revoked)
                readCertificate(utf8.encode(certificate.pem)).serialNumber:
                    server.now,
            },
            thisUpdate: server.now,
            nextUpdate: server.now.add(const Duration(days: 30)),
          ).encoded,
        ),
      );

  Future<void> _sideTask(Player player, SideTaskView task) async {
    final token = player.token;
    if (players.indexOf(player) == 1) {
      await _try(
        server.send(
          'POST',
          ApiPaths.dismissSideTask,
          body: DismissSideTaskRequest(task.id).toJson(),
          token: token,
        ),
      );
      return;
    }
    final answer = switch (task.board) {
      final ChainBoard board => await _solve(player, task.id, board),
      final OriginalBoard board => [await _original(player, task.id, board)],
      final AttackBoard board => [
        board.attacks.length - 1,
        players.indexOf(player) % board.positions,
      ],
      final DefenceBoard board => await _defend(player, task.id, board),
      _ => List.filled(task.answer.length, 0),
    };
    for (final (row, choice) in answer.indexed) {
      await _try(
        server.send(
          'POST',
          ApiPaths.sideTaskChoice,
          body: SideTaskChoiceRequest(
            id: task.id,
            row: row,
            choice: choice,
          ).toJson(),
          token: token,
        ),
      );
    }
    await _try(
      server.send(
        'POST',
        ApiPaths.submitSideTask,
        body: SubmitSideTaskRequest(id: task.id, answer: answer).toJson(),
        token: token,
      ),
    );
  }

  /// The content whose checksum is the one in the signature.
  Future<int> _original(Player player, String id, OriginalBoard board) async {
    Future<String> checksum(int? content) async =>
        SideTaskChecksumMapper.fromJson(
          await server.post(
            ApiPaths.sideTaskChecksum,
            SideTaskChecksumRequest(id: id, content: content).toMap(),
            token: player.token,
          ),
        ).checksum;
    final signed = await checksum(null);
    for (var i = 0; i < board.contents.length; i++) {
      if (await checksum(i) == signed) return i;
    }
    fail('The original is missing.');
  }

  /// The first connection whose certificate the sent along one has not signed,
  /// for its signature; else the first one for the first reason.
  Future<List<int>> _defend(
    Player player,
    String id,
    DefenceBoard board,
  ) async {
    for (final (index, connection) in board.connections.indexed) {
      final [certificate, sentAlong] = connection.chain;
      final result = SideTaskCheckResultMapper.fromJson(
        await server.post(
          ApiPaths.sideTaskCheck,
          SideTaskCheckRequest(
            id: id,
            certificate: certificate.fingerprint,
            keyCertificate: sentAlong.fingerprint,
          ).toMap(),
          token: player.token,
        ),
      );
      if (!result.matches) return [index, 1];
    }
    return [0, 0];
  }

  /// The issuer and the anchor, found with the signature check.
  Future<List<int>> _solve(Player player, String id, ChainBoard board) async {
    Future<int> signerOf(CertificateDetails certificate) async {
      for (final (index, card) in board.cards.indexed) {
        final body = SideTaskCheckRequest(
          id: id,
          certificate: certificate.fingerprint,
          keyCertificate: card.fingerprint,
        ).toMap();
        final answer = await server.post(
          ApiPaths.sideTaskCheck,
          body,
          token: player.token,
        );
        if (SideTaskCheckResultMapper.fromJson(answer).matches) return index;
      }
      fail('Nobody has signed ${certificate.subject}.');
    }

    final issuer = await signerOf(board.certificate);
    return [issuer, await signerOf(board.cards[issuer])];
  }

  Future<void> _settlement(int round) async {
    await _refuse(ApiErrorCode.invalidRequest, ApiPaths.consoleAttack, {
      'id': 'keiner',
    }, token: console);
    await _refusedActions(const [GameAction.pauseRound]);
    while (true) {
      final settlement = (await server.console(console)).settlement!;
      if (settlement.step == SettlementStep.outage && settlement.outage) {
        await act(GameAction.continueAfterOutage);
      }
      if (settlement.step == SettlementStep.attackOfRound) {
        for (final attack in settlement.attacks.reversed) {
          await server.post(ApiPaths.consoleAttack, {
            'id': attack.id,
          }, token: console);
          await _pass();
        }
      }
      final view = await server.console(console);
      if (!view.possibleActions.contains(GameAction.showNextStep)) break;
      await server.showNextStep(console);
      await _pass();
    }
    if (round == 2) {
      // The last company starts over with another key.
      final player = players.last;
      final slug = (await server.company(player.token)).slug;
      await server.post(ApiPaths.consoleResetOnboarding, {
        'slug': slug,
      }, token: console);
      player.caKey = 'attacker';
      await _onboard(player);
    }
  }
}

/// Everything anyone can see of the game, as the server sends it: for each
/// company, the projection and the console, whose tokens are given.
Future<Map<String, String>> allViews(
  TestServer server, {
  required Iterable<String> companies,
  required String console,
}) async {
  Future<String> answer(String path, [String? token]) async {
    final response = await server.send('GET', path, token: token);
    return '${response.statusCode} ${await response.readAsString()}';
  }

  return {
    'projection': await answer(ApiPaths.projection),
    'console': await answer(ApiPaths.console, console),
    'history': await answer(ApiPaths.consoleHistory, console),
    for (final (index, token) in companies.indexed) ...{
      'company $index': await answer(ApiPaths.company, token),
      'directory $index': await answer(ApiPaths.directory, token),
      'settlements $index': await answer(ApiPaths.settlements, token),
    },
  };
}

/// So that a failing test names only what differs.
void expectSameViews(Map<String, String> actual, Map<String, String> expected) {
  expect(actual.keys, expected.keys);
  for (final MapEntry(:key, :value) in expected.entries) {
    final other = actual[key]!;
    if (other == value) continue;
    final at = Iterable<int>.generate(min(value.length, other.length))
        .firstWhere((i) => value[i] != other[i], orElse: () => 0);
    String around(String text) =>
        text.substring(max(0, at - 80), min(text.length, at + 80));
    fail('$key differs:\n${around(other)}\ninstead of\n${around(value)}');
  }
}

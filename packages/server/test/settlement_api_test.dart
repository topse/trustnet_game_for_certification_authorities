import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

const _attacks = GameConfig(shares: attacksAtGate);
const _students = GameConfig(shares: studentsAtGate);

const _expiry = 'Die Frist ist abgelaufen, bevor ihr geurteilt habt.';

void main() {
  late TestServer server;
  late String nord;
  late String sued;
  late String console;

  /// Two companies at the start of round 1, their briefings unread.
  Future<void> open(GameConfig config) async {
    server = TestServer(config: config);
    console = (await server.login()).token;
    await server.act(console, GameAction.openTutorial);
    nord = await server.onboarded('NordCert');
    sued = await server.onboarded('SuedCert', caKey: 'customer');
    await server.act(console, GameAction.prepareRounds);
    await server.act(console, GameAction.startRound);
  }

  Future<void> passBriefings() async {
    await server.passBriefing(nord);
    await server.passBriefing(sued, company: 'SuedCert', caKey: 'customer');
  }

  Future<DeskView> desk(String token) async =>
      (await server.company(token)).desk!;

  /// NordCert's certificate for a request.
  Future<CompanyView> issue(
    RequestCase request, {
    String key = 'ca',
    bool isCa = false,
  }) async {
    final answer = await server.issue(
      nord,
      request.id,
      signRequest(
        request.request.csrPem,
        now: server.now,
        signingKey: fixtureKey(key),
        isCa: isCa,
      ).encoded,
    );
    final body = await answer.readAsString();
    expect(answer.statusCode, 200, reason: body);
    return CompanyViewMapper.fromJson(body);
  }

  Future<CompanyView> judge(
    String token,
    ConnectionCase connection,
    Decision decision, [
    RejectionReason? reason,
  ]) async {
    final answer = await server.judge(token, connection.id, decision, reason);
    final body = await answer.readAsString();
    expect(answer.statusCode, 200, reason: body);
    return CompanyViewMapper.fromJson(body);
  }

  /// Until new connections have replaced the ones at all gates.
  Future<void> nextConnections() async {
    server.now = server.now.add(const Duration(minutes: 3));
    await server.projection();
    server.now = server.now.add(const Duration(seconds: 5));
    await server.projection();
  }

  Future<ConsoleView> act(GameAction action, {SettlementStep? shownStep}) =>
      server.act(console, action, shownStep: shownStep);

  Future<RoundSettlement> settled(String token) async =>
      (await server.settlements(token)).rounds.last;

  group('the briefing', () {
    setUp(() => open(_attacks));

    test('comes before the desk', () async {
      final before = await server.company(nord);
      expect(before.briefings.map((b) => b.round), [1]);
      expect(before.unreadBriefings, [1]);
      expect(before.desk, isNull);

      final after = await server.confirmBriefings(nord);

      expect(after.unreadBriefings, isEmpty);
      expect(after.briefings, hasLength(1));
      expect(after.desk, isNotNull);
    });

    test('is not there before the first round', () async {
      final fresh = TestServer();
      final token = (await fresh.found('NordCert')).token;

      expect((await fresh.company(token)).briefings, isEmpty);
      await expectRefusal(
        fresh.send(
          'POST',
          ApiPaths.confirmBriefings,
          body: const ConfirmBriefingsRequest(1).toJson(),
          token: token,
        ),
        409,
        ApiErrorCode.actionNotPossible,
      );
    });

    test('is confirmed only up to the round the company names', () async {
      Future<void> refused(int round) => expectRefusal(
        server.send(
          'POST',
          ApiPaths.confirmBriefings,
          body: ConfirmBriefingsRequest(round).toJson(),
          token: nord,
        ),
        409,
        ApiErrorCode.actionNotPossible,
      );
      await refused(2);
      await refused(0);
      await act(GameAction.endRound);
      await act(GameAction.startNextRound);

      var view = await server.confirmBriefings(nord, round: 1);
      expect(view.unreadBriefings, [2]);
      expect(view.desk, isNull);

      view = await server.confirmBriefings(nord, round: 2);
      expect(view.unreadBriefings, isEmpty);
      expect(view.desk, isNotNull);

      // A second device was slower.
      view = await server.confirmBriefings(nord, round: 1);
      expect(view.unreadBriefings, isEmpty);
    });

    test(
      'of all rounds so far is due for a company that starts late',
      () async {
        await act(GameAction.endRound);
        await act(GameAction.startNextRound);

        expect((await server.company(nord)).unreadBriefings, [1, 2]);
        final view = await server.confirmBriefings(nord);

        expect(view.unreadBriefings, isEmpty);
        // Only the running round has its briefing cases: Z1 and Z2.
        expect(
          view.desk!.counter.first.request!.request.coverLetter,
          endsWith('Bitte mit CA-Recht.'),
        );
        final [leaf, _] = view.desk!.gate.first.connection!.chain;
        expect(leaf.basicConstraints!.isCa, isTrue);
      },
    );

    test('case is alone on each desk and has no deadline', () async {
      await server.confirmBriefings(nord);
      server.now = server.now.add(const Duration(minutes: 11));

      final view = await desk(nord);

      final request = view.counter.first.request!;
      expect(request.briefing, isTrue);
      expect(request.remaining, isNull);
      final connection = view.gate.first.connection!;
      expect(connection.briefing, isTrue);
      expect(connection.remaining, isNull);
      expect(view.counter.last, const CounterSlot());
      expect(view.gate.last, const GateSlot());
    });

    test('case at the counter is explained with the checklist', () async {
      final request = (await server.confirmBriefings(nord))
          .desk!
          .counter
          .first
          .request!;

      final slots = (await issue(request, key: 'openssl')).desk!.counter;

      expect(slots.first.request, isNull);
      expect(slots.last, const CounterSlot());
      final judged = slots.first.briefing!;
      expect(judged.id, request.id);
      expect(judged.subject, request.request.hostName);
      expect(judged.verdict, Verdict.issued);
      expect(judged.right, isFalse);
      expect(judged.resolution.rightVerdict, 'ausstellen');
      expect(judged.resolution.chain, isNull);
      expect(judged.resolution.highlighted, {CertificateField.issuer});
      // Chain, signature and validity are what round 1 is about.
      expect(judged.checklist.map((item) => item.passed), [false, false, true]);

      final closed = await server.closeBriefing(nord, request.id);

      for (final slot in closed.desk!.counter) {
        expect(slot.briefing, isNull);
        expect(slot.request!.briefing, isFalse);
        expect(slot.request!.remaining, const Duration(minutes: 6));
      }
    });

    test('case at the gate is K1, explained with its chain', () async {
      final connection = (await server.confirmBriefings(nord))
          .desk!
          .gate
          .first
          .connection!;
      expect(connection.chain.first.issuer, connection.chain.first.subject);

      final slots = (await judge(nord, connection, Decision.trust)).desk!.gate;

      expect(slots.last, const GateSlot());
      final judged = slots.first.briefing!;
      expect(judged.verdict, Verdict.trusted);
      expect(judged.right, isFalse);
      expect(
        judged.resolution.rightVerdict,
        'abweisen (Kette führt nicht zur TrustNet Root)',
      );
      expect(
        judged.resolution.explanation.single,
        startsWith('Dieses Zertifikat hat sich selbst unterschrieben'),
      );
      final chain = judged.resolution.chain!;
      expect(chain.missingAnchor, 'selbst signiert');
      expect(chain.boxes.single.name, connection.target);
      expect(chain.boxes.single.signatureMatches, isNull);
      expect(chain.boxes.single.defects, hasLength(1));
      expect(judged.checklist, isEmpty);
      expect((await server.projection()).trust, 100);

      final closed = await server.closeBriefing(nord, connection.id);
      expect(closed.desk!.gate.map((slot) => slot.connection!.briefing), [
        false,
        false,
      ]);
      await expectRefusal(
        server.send(
          'POST',
          ApiPaths.closeBriefing,
          body: CloseBriefingRequest(connection.id).toJson(),
          token: nord,
        ),
        409,
        ApiErrorCode.caseClosed,
      );
    });

    test('case that was judged is not repeated, an open one is', () async {
      final view = await server.confirmBriefings(nord);
      await judge(
        nord,
        view.desk!.gate.first.connection!,
        Decision.reject,
        RejectionReason.chain,
      );
      await act(GameAction.endRound);
      await act(GameAction.repeatRound);

      final again = await server.company(nord);

      expect(again.unreadBriefings, isEmpty);
      expect(again.desk!.counter.first.request!.briefing, isTrue);
      expect(again.desk!.gate.map((slot) => slot.connection!.briefing), [
        false,
        false,
      ]);
    });

    test('case of another company cannot be closed', () async {
      final connection = (await server.confirmBriefings(nord))
          .desk!
          .gate
          .first
          .connection!;
      await judge(nord, connection, Decision.trust);

      await expectRefusal(
        server.send(
          'POST',
          ApiPaths.closeBriefing,
          body: CloseBriefingRequest(connection.id).toJson(),
          token: sued,
        ),
        409,
        ApiErrorCode.caseClosed,
      );
    });
  });

  group('the settlement of a company', () {
    test('is refused during a round, paused or not', () async {
      await open(_attacks);
      Future<void> refused() => expectRefusal(
        server.send('GET', ApiPaths.settlements, token: nord),
        409,
        ApiErrorCode.actionNotPossible,
      );
      await refused();
      await act(GameAction.pauseRound);
      await refused();
    });

    test('explains every verdict in the order of closing', () async {
      await open(_attacks);
      await passBriefings();
      final view = await desk(nord);
      final [first, second] = [for (final slot in view.gate) slot.connection!];
      await judge(nord, first, Decision.trust);
      await issue(view.counter.first.request!);
      server.now = server.now.add(const Duration(minutes: 3));
      expect((await server.company(nord)).points, 0);
      await act(GameAction.endRound);

      final round = await settled(nord);

      expect(round.round, 1);
      expect(round.topic, 'Kette und Vertrauensanker');
      expect(
        round.cases.map((c) => (c.desk, c.briefing, c.verdict, c.points)),
        [
          (Desk.counter, true, Verdict.issued, 0),
          (Desk.gate, true, Verdict.rejected, 0),
          (Desk.gate, false, Verdict.trusted, -20),
          (Desk.counter, false, Verdict.issued, 20),
          (Desk.gate, false, Verdict.expired, -5),
        ],
      );
      expect(round.cases.map((c) => c.right), [true, true, false, true, false]);
      expect(round.cases.map((c) => c.damage), [0, 0, 16, 0, 0]);
      expect(round.cases[2].id, first.id);
      expect(round.cases[2].subject, first.target);
      expect(round.cases[4].id, second.id);
      for (final settledCase in [round.cases[2], round.cases[4]]) {
        expect(settledCase.resolution.rightVerdict, startsWith('abweisen ('));
        expect(settledCase.resolution.explanation, isNotEmpty);
        expect(settledCase.resolution.chain, isNotNull);
        expect(settledCase.resolution.certificate, isNotNull);
      }
      expect(round.cases[2].resolution.explanation, isNot(contains(_expiry)));
      final [lead, ...explanation] = round.cases[4].resolution.explanation;
      expect(lead, _expiry);
      expect(explanation, isNotEmpty);
      expect(round.points, -5);
      expect(round.total, -5);
      // SuedCert has let both connections pass.
      expect(round.rank, 1);
      expect(round.companyCount, 2);
      expect(round.trustBefore, 100);
      expect(round.trustAfter, 84);
      final after = await server.company(nord);
      expect(after.points, -5);
      expect(after.trust, 84);
    });

    test('explains an expired request', () async {
      await open(_attacks);
      await passBriefings();
      final request = (await desk(nord)).counter.first.request!;
      server.now = server.now.add(const Duration(minutes: 6));
      await server.projection();
      await act(GameAction.endRound);

      final expired = (await settled(nord)).cases
          .singleWhere((c) => c.id == request.id);

      expect(expired.verdict, Verdict.expired);
      expect(expired.resolution.rightVerdict, 'ausstellen');
      expect(expired.resolution.explanation, [
        _expiry,
        'Der Antrag war zulässig.',
      ]);
      expect(expired.resolution.certificate, isNull);
    });

    test(
      'charges a faulty certificate on its case or leaves it at 0',
      () async {
        await open(_students);
        await passBriefings();
        final slots = (await desk(nord)).counter;
        await issue(slots.first.request!, key: 'openssl');
        await nextConnections();
        await judge(
          sued,
          (await desk(sued)).gate.first.connection!,
          Decision.reject,
          RejectionReason.signature,
        );
        await issue(slots.last.request!, key: 'openssl');
        await act(GameAction.endRound);

        final round = await settled(nord);

        final own = [
          for (final settledCase in round.cases)
            if (settledCase.desk == Desk.counter && !settledCase.briefing)
              settledCase,
        ];
        expect(own.map((c) => (c.right, c.points)), [(false, -10), (false, 0)]);
        for (final settledCase in own) {
          expect(settledCase.verdict, Verdict.issued);
          expect(settledCase.resolution.rightVerdict, 'ausstellen');
          expect(
            settledCase.resolution.explanation.first,
            'Dieses Zertifikat führt nicht zur TrustNet Root.',
          );
        }
        expect(round.ownCertificates.rejected, 1);
        final examined = (await settled(sued)).cases.firstWhere(
          (c) => c.id != own.first.id && c.subject == own.first.subject,
        );
        expect(examined.points, 10);
        expect(
          examined.resolution.explanation.single,
          startsWith('Dieses Zertifikat von NordCert hatte einen Fehler: '),
        );
        expect(examined.resolution.explanation.single, isNot(contains('eure')));
      },
    );

    test('charges it on its own if it is due in a later round', () async {
      await open(_students);
      await passBriefings();
      final request = (await desk(nord)).counter.first.request!;
      await issue(request, key: 'openssl');
      await act(GameAction.endRound);
      expect((await settled(nord)).cases.last.points, 0);

      await act(GameAction.repeatRound);
      await judge(
        sued,
        (await desk(sued)).gate.first.connection!,
        Decision.reject,
        RejectionReason.chain,
      );
      final complaint = (await desk(nord)).complaints.single;
      expect(complaint.chain.boxes.first.signatureMatches, isFalse);
      await issue(
        RequestCase(
          id: complaint.id,
          request: complaint.request,
          briefing: false,
          remaining: null,
        ),
      );
      await act(GameAction.endRound);

      final rounds = (await server.settlements(nord)).rounds;
      expect(rounds.map((r) => r.round), [1, 1]);
      expect(rounds.first.cases.last.points, 0);
      final [due, resolved] = rounds.last.cases;
      expect((due.complaint, due.right, due.points), (false, false, -10));
      expect(due.subject, request.request.hostName);
      expect(
        (resolved.complaint, resolved.right, resolved.points),
        (true, true, 10),
      );
      expect(resolved.id, complaint.id);
      expect(resolved.resolution.chain, complaint.chain);
    });
  });

  test('a certificate whose defect counts from round 2 on is charged there, on '
      'a line of its own', () async {
    await open(_students);
    await passBriefings();
    final request = (await desk(nord)).counter.first.request!;
    await issue(request, isCa: true);
    await act(GameAction.endRound);
    final issued = (await settled(nord)).cases.last;
    expect((issued.id, issued.right, issued.points), (request.id, true, 20));

    await act(GameAction.startNextRound);
    await passBriefings();
    final connection = (await desk(sued)).gate.first.connection!;
    expect(connection.target, request.request.hostName);
    await judge(sued, connection, Decision.reject, RejectionReason.caRight);
    await act(GameAction.endRound);

    final rounds = (await server.settlements(nord)).rounds;
    expect(rounds.map((r) => (r.round, r.points, r.total)), [
      (1, 20, 20),
      (2, -10, 10),
    ]);
    expect(rounds.first.cases.last, issued);
    final due = rounds.last.cases.singleWhere((c) => !c.briefing);
    expect((due.right, due.points), (false, -10));
    expect(due.subject, request.request.hostName);
    expect(due.resolution.explanation, isNotEmpty);
  });

  test('a company that never had a CA has no settlement and no rank', () async {
    await open(_attacks);
    final late = (await server.found('OstCert')).token;
    await act(GameAction.endRound);

    expect((await server.settlements(late)).rounds, isEmpty);
    expect((await settled(nord)).companyCount, 2);
    await act(GameAction.endGame);
    expect(
      (await server.projection()).standings!.ranking.map((c) => c.name),
      unorderedEquals(['NordCert', 'SuedCert']),
    );
  });

  group('the projection', () {
    setUp(() async {
      await open(_attacks);
      await passBriefings();
      // Who trusts one of the two attacks, whatever it is.
      final [first, second] = [
        for (final slot in (await desk(nord)).gate) slot.connection!,
      ];
      await judge(nord, first, Decision.trust);
      await judge(nord, second, Decision.reject, RejectionReason.chain);
    });

    test('counts the cases of the round and tells nothing else', () async {
      final view = await server.projection();

      expect(view.handledCases, 2);
      expect(view.trust, 100);
      expect(view.settlement, isNull);
    });

    test('shows each step when it is its turn and no company but in the '
        'ranking', () async {
      await act(GameAction.endRound);
      Future<(ProjectedSettlement, String)> shown() async => (
        (await server.projection()).settlement!,
        await server.get(ApiPaths.projection),
      );

      var (settlement, body) = await shown();
      expect(settlement.step, SettlementStep.damage);
      expect((settlement.trustBefore, settlement.trustAfter), (100, 84));
      expect(
        settlement.incidents.map(
          (i) => (i.deceived, i.companyCount, i.desk, i.trustAfter),
        ),
        [(0, 1, Desk.gate, 100), (1, 1, Desk.gate, 84)],
      );
      expect(settlement.attackOfRound, isNull);
      expect(settlement.ranking, isNull);
      expect(settlement.outlook, isNull);

      await server.showNextStep(console);
      (settlement, body) = await shown();
      expect(settlement.step, SettlementStep.attackOfRound);
      final attack = settlement.attackOfRound!;
      expect(attack.name, settlement.incidents.last.name);
      expect(attack.resolution.chain, isNotNull);
      expect(attack.resolution.rightVerdict, startsWith('abweisen ('));
      // The names in "companies" are written otherwise.
      expect(body, isNot(contains('nordcert.trustnet.game')));
      expect(body, isNot(contains('suedcert.trustnet.game')));
      expect(body, isNot(contains('NordCert CA')));
      expect(settlement.ranking, isNull);

      await server.showNextStep(console);
      (settlement, body) = await shown();
      expect(settlement.attackOfRound, isNull);
      expect(settlement.ranking!.map((c) => (c.rank, c.name, c.previousRank)), [
        (1, 'SuedCert', null),
        (2, 'NordCert', null),
      ]);

      final last = await server.showNextStep(console);
      (settlement, body) = await shown();
      expect(settlement.step, SettlementStep.outlook);
      expect(settlement.outlook!.round, 2);
      expect(settlement.ranking, isNull);
      expect(last.possibleActions, isNot(contains(GameAction.showNextStep)));
    });

    test('goes on only from the step the console has shown', () async {
      await act(GameAction.endRound);
      Future<void> refused(SettlementStep? shownStep) => expectRefusal(
        server.send(
          'POST',
          ApiPaths.consoleAction,
          body: GameActionRequest(
            GameAction.showNextStep,
            shownStep: shownStep,
          ).toJson(),
          token: console,
        ),
        409,
        ApiErrorCode.actionNotPossible,
      );
      await refused(null);

      await act(GameAction.showNextStep, shownStep: SettlementStep.damage);
      // Pressed twice, or on a second console.
      await refused(SettlementStep.damage);

      expect(
        (await server.projection()).settlement!.step,
        SettlementStep.attackOfRound,
      );
    });

    test('explains the attack the facilitator chooses', () async {
      var view = await act(GameAction.endRound);
      final settlement = view.settlement!;
      expect(settlement.outage, isFalse);
      expect(settlement.trustAfterOutage, 50);
      expect(settlement.attacks.map((a) => (a.wrong, a.verdicts)), [
        (1, 1),
        (0, 1),
      ]);
      expect(settlement.selectedAttack, settlement.attacks.first.id);

      await server.showNextStep(console);
      final other = settlement.attacks.last;
      view = ConsoleViewMapper.fromJson(
        await server.post(ApiPaths.consoleAttack, {
          'id': other.id,
        }, token: console),
      );

      expect(view.settlement!.selectedAttack, other.id);
      expect(
        (await server.projection()).settlement!.attackOfRound!.name,
        other.name,
      );
      await expectRefusal(
        server.send(
          'POST',
          ApiPaths.consoleAttack,
          body: const SelectAttackRequest('K9').toJson(),
          token: console,
        ),
        400,
        ApiErrorCode.invalidRequest,
      );
    });

    test('and the companies see how the game ended', () async {
      await act(GameAction.endRound);
      await act(GameAction.repeatRound);
      // SuedCert falls behind NordCert, twice.
      for (final slot in (await desk(sued)).gate) {
        await judge(sued, slot.connection!, Decision.trust);
      }
      await act(GameAction.endRound);
      await act(GameAction.endGame);

      final standings = (await server.projection()).standings!;

      expect(standings.trust, 84 - 2 * 16);
      expect(standings.result, ClassResult.damaged);
      expect(
        standings.ranking.map(
          (c) => (c.rank, c.name, c.points, c.previousRank),
        ),
        [(1, 'NordCert', -10, 2), (2, 'SuedCert', -40, 1)],
      );
      expect((await server.company(nord)).standings, standings);
      expect((await server.projection()).settlement, isNull);
      expect((await server.settlements(sued)).rounds, hasLength(2));
    });

    test('names faulty certificates of pupils together', () async {
      await open(_students);
      await passBriefings();
      await issue((await desk(nord)).counter.first.request!, key: 'openssl');
      await nextConnections();
      await judge(
        sued,
        (await desk(sued)).gate.first.connection!,
        Decision.trust,
      );
      final view = await act(GameAction.endRound);

      final incident = (await server.projection()).settlement!.incidents.single;
      expect(incident.name, 'Ausstellungsfehler');
      expect((incident.deceived, incident.companyCount), (1, 1));
      expect(incident.trustAfter, 92);
      expect(view.settlement!.attacks, isEmpty);
      expect(view.settlement!.selectedAttack, isNull);
    });
  });

  test('the console sees the running round', () async {
    await open(_attacks);
    Future<ConsoleCompany> company() async =>
        (await server.console(console)).companies
            .firstWhere((c) => c.name == 'NordCert');
    expect((await company()).sinceLastVerdict, isNull);
    await passBriefings();
    server.now = server.now.add(const Duration(minutes: 1));
    expect((await company()).sinceLastVerdict, const Duration(minutes: 1));

    await judge(
      nord,
      (await desk(nord)).gate.first.connection!,
      Decision.trust,
    );
    server.now = server.now.add(const Duration(seconds: 30));
    await act(GameAction.pauseRound);
    server.now = server.now.add(const Duration(hours: 1));

    final view = await server.console(console);
    expect(view.trust, 100);
    expect(view.runningDamage, 16);
    final seen = await company();
    expect(seen.sinceLastVerdict, const Duration(seconds: 30));
    expect(seen.points, -20);
    expect(
      seen.gateTally,
      const DeskTally(right: 0, wrong: 1, expired: 0, open: 2),
    );
    expect(
      seen.counterTally,
      const DeskTally(right: 0, wrong: 0, expired: 0, open: 2),
    );
  });
}

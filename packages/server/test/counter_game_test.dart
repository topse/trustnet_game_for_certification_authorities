import 'dart:math';

import 'package:clock/clock.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

void main() {
  late DateTime now;
  late TestKeys keys;
  late Game game;
  late Company company;

  setUp(() {
    now = DateTime.utc(2027, 1, 11, 8);
    keys = TestKeys();
    game = Game(
      clock: Clock(() => now),
      random: Random(1),
      authorities: testAuthorities(now),
      keys: keys,
      sideTaskTypes: const [],
      sideTaskDraws: TestDraws(),
    );
    company = game.found('Nord Cert');
  });

  void onboard(Company company) {
    game.submitCaRequest(
      company,
      buildCsr(
        subject: DistinguishedName.of(commonName: '${company.name} CA'),
        key: fixtureKey('ca'),
      ).encoded,
    );
    game.confirmCaImport(
      company,
      hexWithColons(company.pendingCa!.certificate.fingerprint),
    );
  }

  void startRound() {
    game
      ..apply(GameAction.skipTutorial)
      ..apply(GameAction.startRound)
      ..advance();
  }

  void wait(Duration duration) {
    now = now.add(duration);
    game.advance();
  }

  /// Without the one of the briefing case.
  List<IssuedCertificate> issued() => [
    for (final certificate in game.counterRecordOf(company).issued)
      if (!certificate.answered.briefing) certificate,
  ];

  /// The places of a company that has a desk.
  List<SlotState> slots() => game.deskOf(company)!;

  CounterCase first() => slots().first.open!;

  Matcher refused(ApiErrorCode code) =>
      throwsA(isA<Refusal>().having((r) => r.code, 'code', code));

  void upload(String caseId, CounterCase answered, {Company? of}) =>
      game.issueCertificate(
        of ?? company,
        caseId,
        signRequest(
          answered.request.csr.toPem(),
          now: now,
          company: 'Nord Cert',
        ).encoded,
      );

  group('a round', () {
    setUp(() {
      game.apply(GameAction.openTutorial);
      onboard(company);
      game.apply(GameAction.prepareRounds);
      game
        ..apply(GameAction.startRound)
        ..advance();
      passBriefing(game, company, now: now);
    });

    test('starts with both places filled by requests for a server', () {
      expect(slots(), hasLength(2));
      for (final slot in slots()) {
        final request = slot.open!.request;
        final host = request.hostName;
        expect(
          host,
          matches(
            r'^(www|shop|mail|portal|api|intern)\.[a-z]+\.nordcert\.'
            r'trustnet\.game$',
          ),
        );
        expect(host, endsWith('.${request.customer.subtree}'));
        expect(
          request.coverLetter,
          '${request.customer.name} beantragt ein Zertifikat für den Server '
          '$host. Zweck: TLS-Server.',
        );
        expect(request.purpose, Purpose.tlsServer);
        expect(request.csrFileName, '$host.csr');
        expect(request.csr.subject.commonName, host);
        expect(request.csr.subject.organization, request.customer.name);
        expect(request.csr.extensions.dnsNames, [host]);
        expect(request.csr.extensions.basicConstraints, isNull);
        expect(request.csr.extensions.keyUsage, isNull);
        expect(request.csr.extensions.extendedKeyUsage, isNull);
        expect(verifySignature(request.csr, request.csr.publicKey), isTrue);
        expect(slot.remaining, const Duration(minutes: 6));
        expect(slot.lastClosed, isNull);
      }
      expect(first().id, isNot(slots().last.open!.id));
      expect(
        first().request.hostName,
        isNot(slots().last.open!.request.hostName),
      );
    });

    test('keeps a case until the deadline and not a moment longer', () {
      final id = first().id;
      wait(const Duration(minutes: 6) - const Duration(milliseconds: 1));
      expect(first().id, id);

      wait(const Duration(milliseconds: 1));

      final slot = slots().first;
      expect(slot.open, isNull);
      expect(slot.lastClosed!.id, id);
      expect(slot.lastClosed!.outcome, CaseOutcome.expired);
      expect(game.counterRecordOf(company).expired, 2);
    });

    test('refills a free place after five seconds', () {
      final id = first().id;
      wait(const Duration(minutes: 6, seconds: 4));
      expect(slots().first.open, isNull);

      wait(const Duration(seconds: 1));

      expect(first().id, isNot(id));
      expect(slots().first.remaining, const Duration(minutes: 6));
      expect(slots().first.lastClosed, isNull);
    });

    test('holds deadlines and refill still during a pause', () {
      wait(const Duration(minutes: 2));
      game.apply(GameAction.pauseRound);
      wait(const Duration(hours: 1));
      expect(slots().first.remaining, const Duration(minutes: 4));
      expect(game.untilNextEvent, isNull);

      game.apply(GameAction.resumeRound);
      wait(const Duration(minutes: 4, seconds: 3));
      game.apply(GameAction.pauseRound);
      wait(const Duration(hours: 1));
      expect(slots().first.open, isNull);
      game.apply(GameAction.resumeRound);
      wait(const Duration(seconds: 1));
      expect(slots().first.open, isNull);
      wait(const Duration(seconds: 1));

      expect(slots().first.open, isNotNull);
    });

    test('tells when something happens next', () {
      // The deadline at the gate comes first.
      expect(game.untilNextEvent, const Duration(minutes: 3));
      wait(const Duration(minutes: 6));
      expect(game.untilNextEvent, const Duration(seconds: 5));
    });

    test('takes a certificate until the deadline', () {
      final answered = first();
      now = now.add(
        const Duration(minutes: 6) - const Duration(milliseconds: 1),
      );

      upload(answered.id, answered);

      final slot = slots().first;
      expect(slot.open, isNull);
      expect(slot.lastClosed!.outcome, CaseOutcome.issued);
      expect(issued().single.answered, same(answered));
      expect(issued().single.defects, isEmpty);
    });

    test('takes none from the deadline on, even unadvanced', () {
      final answered = first();
      now = now.add(const Duration(minutes: 6));

      expect(
        () => upload(answered.id, answered),
        refused(ApiErrorCode.caseClosed),
      );
      expect(issued(), isEmpty);
    });

    test('takes no certificate for the case of another company', () {
      final other = game.found('Sued Cert');
      final answered = first();

      expect(
        () => upload(answered.id, answered, of: other),
        refused(ApiErrorCode.caseClosed),
      );
      expect(first(), same(answered));
    });

    test('takes nothing while paused and nothing once it is over', () {
      final answered = first();
      game.apply(GameAction.pauseRound);
      expect(
        () => upload(answered.id, answered),
        refused(ApiErrorCode.actionNotPossible),
      );

      game.apply(GameAction.endRound);

      expect(
        () => upload(answered.id, answered),
        refused(ApiErrorCode.caseClosed),
      );
    });

    test('that is extended keeps the deadlines and goes on refilling', () {
      wait(const Duration(minutes: 2));
      game.apply(GameAction.extendRound);
      expect(slots().first.remaining, const Duration(minutes: 4));

      wait(const Duration(minutes: 4));
      wait(const Duration(seconds: 5));
      wait(const Duration(minutes: 6));
      wait(const Duration(seconds: 5));

      // Ten seconds past the end the round had before.
      expect(game.status.state, GameState.round);
      expect(slots().first.remaining, const Duration(minutes: 6));
      expect(game.counterRecordOf(company).expired, 4);
    });

    test('ends with empty places and the next starts with new cases', () {
      final id = first().id;
      game.apply(GameAction.endRound);
      expect(game.deskOf(company), isNull);
      expect(game.counterRecordOf(company).open, 0);
      expect(game.counterRecordOf(company).expired, 0);

      game
        ..apply(GameAction.startNextRound)
        ..advance();
      passBriefing(game, company, now: now);

      expect(first().id, isNot(id));
      expect(first().round, 2);
    });

    test('that runs out empties the places, counting what had expired', () {
      wait(const Duration(minutes: 12));

      expect(game.status.state, GameState.settlement);
      expect(game.counterRecordOf(company).open, 0);
      // Two cases expired after six minutes; the next two were cut off.
      expect(game.counterRecordOf(company).expired, 2);
    });

    test('uses no host name again before all the others', () {
      final hosts = [
        // Of the briefing case.
        game.counterRecordOf(company).issued.single.answered.request.hostName,
      ];
      // Six customers with six server prefixes, two cases at a time.
      for (var pair = 0; pair < 18; pair++) {
        hosts.addAll([for (final slot in slots()) slot.open!.request.hostName]);
        game
          ..apply(GameAction.endRound)
          ..apply(GameAction.repeatRound)
          ..advance();
      }

      expect(hosts.take(36).toSet(), hasLength(36));
    });

    test('has open cases of different customers', () {
      // Later on, the unused host names may all belong to one customer.
      for (var pair = 0; pair < 15; pair++) {
        final customers = {
          for (final slot in slots()) slot.open!.request.customer.name,
        };
        expect(customers, hasLength(2));
        game
          ..apply(GameAction.endRound)
          ..apply(GameAction.repeatRound)
          ..advance();
      }
    });
  });

  test('every company gets six customers of its own with five digits', () {
    final customers = company.counter.customers;

    expect(customers.map((c) => c.name).toSet(), hasLength(6));
    expect(customers.map((c) => c.number).toSet(), hasLength(6));
    for (final customer in customers) {
      expect(customer.number, inInclusiveRange(10000, 99999));
      expect(customer.subtree, matches(r'^[a-z]+\.nordcert\.trustnet\.game$'));
    }
  });

  test('a company without a CA certificate has no desk', () {
    startRound();

    expect(game.deskOf(company), isNull);
    expect(game.counterRecordOf(company).open, 0);
  });

  test('without a key a place stays empty until there is one', () {
    game.apply(GameAction.openTutorial);
    onboard(company);
    game.apply(GameAction.prepareRounds);
    game
      ..apply(GameAction.startRound)
      ..advance();
    passBriefing(game, company, now: now);
    keys.empty = true;
    wait(const Duration(minutes: 6));
    wait(const Duration(minutes: 2));
    expect(slots().first.open, isNull);
    // Only the end of the round is left to wait for.
    expect(game.untilNextEvent, const Duration(minutes: 4));

    keys.arrive();
    expect(game.advance(), isTrue);

    expect(slots().first.remaining, const Duration(minutes: 6));
  });

  test('a company that becomes operational in a round gets cases at once', () {
    startRound();
    wait(const Duration(minutes: 3));
    expect(game.deskOf(company), isNull);

    onboard(company);
    passBriefing(game, company, now: now);

    expect(slots().first.remaining, const Duration(minutes: 6));
    expect(slots().last.open, isNotNull);
  });
}

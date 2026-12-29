import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide BasicConstraints;

import 'support.dart';

/// The request for the CA of a company with the fixture key [keyName].
List<int> _caRequest(String company, String keyName) => buildCsr(
  subject: DistinguishedName.of(commonName: '$company CA'),
  key: fixtureKey(keyName),
).encoded;

/// A company in a running round.
class _Round {
  _Round(this.server, this.token, this.console);

  final TestServer server;
  final String token;
  final String console;

  static Future<_Round> start(TestServer server) async {
    final token = (await server.found('NordCert')).token;
    final console = (await server.login()).token;
    await server.act(console, GameAction.openTutorial);
    final signed = await server.submitted(token, fixture('ca_request.pem'));
    await server.confirm(
      token,
      signed.onboarding.issued!.certificate.fingerprint,
    );
    await server.act(console, GameAction.prepareRounds);
    await server.act(console, GameAction.startRound);
    await server.passBriefing(token);
    return _Round(server, token, console);
  }

  Future<List<CounterSlot>> counter() async =>
      (await server.company(token)).desk!.counter;

  Future<RequestCase> first() async => (await counter()).first.request!;

  Future<CounterRecord> record() async => ConsoleViewMapper.fromJson(
    await server.get(ApiPaths.console, token: console),
  ).companies.first.counter;

  /// The latest first, without the one of the briefing case.
  Future<List<IssuedRecord>> issued() async {
    final all = (await record()).issued;
    return all.sublist(0, all.length - 1);
  }

  Future<IssuedRecord> issuedFor(
    RequestCase request,
    Certificate certificate,
  ) async {
    final answer = await server.issue(token, request.id, certificate.encoded);
    expect(answer.statusCode, 200, reason: await answer.readAsString());
    return (await issued()).first;
  }
}

void main() {
  late TestServer server;
  late _Round round;

  setUp(() async {
    server = TestServer();
    round = await _Round.start(server);
  });

  Certificate sign(RequestCase request) =>
      signRequest(request.request.csrPem, now: server.now);

  test('the desk holds two requests with all a team needs', () async {
    final slots = await round.counter();

    expect(slots, hasLength(2));
    final request = slots.first.request!;
    final host = readCsr(utf8.encode(request.request.csrPem))
        .subject
        .commonName!;
    expect(request.request.purpose, CertificatePurpose.tlsServer);
    expect(request.request.csrFileName, '$host.csr');
    expect(request.request.coverLetter, contains(host));
    expect(
      request.request.coverLetter,
      contains(request.request.customer.name),
    );
    expect(host, endsWith('.${request.request.customer.subtree}'));
    expect(request.remaining, const Duration(minutes: 6));
  });

  test('there is no desk outside a round', () async {
    await server.act(round.console, GameAction.endRound);

    expect((await server.company(round.token)).desk, isNull);
  });

  test('a company that is not operational has no desk', () async {
    final other = await server.found('SuedCert');

    expect((await server.company(other.token)).desk, isNull);
  });

  test('a view never shows a case whose deadline has passed', () async {
    final id = (await round.first()).id;
    server.now = server.now.add(const Duration(minutes: 6));

    final slot = (await round.counter()).first;

    expect(slot.request, isNull);
    expect(slot.lastClosed!.id, id);
    expect(slot.lastClosed!.outcome, CaseOutcome.expired);
    expect((await round.record()).expired, 2);
    expect((await round.record()).open, 0);
  });

  test('a flawless certificate is stored without defects', () async {
    final request = await round.first();

    final issued = await round.issuedFor(request, sign(request));

    expect(issued.round, 1);
    expect(issued.customerName, request.request.customer.name);
    expect('${issued.hostName}.csr', request.request.csrFileName);
    expect(issued.defects, isEmpty);
    final slot = (await round.counter()).first;
    expect(slot.request, isNull);
    expect(slot.lastClosed!.outcome, CaseOutcome.issued);
    expect(slot.lastClosed!.customerName, request.request.customer.name);
    expect((await round.record()).open, 1);
  });

  group('the silent check finds', () {
    Future<List<DefectNote>> defects(
      Certificate Function(RequestCase) make,
    ) async {
      final request = await round.first();
      return (await round.issuedFor(request, make(request))).defects;
    }

    const notTrusted = DefectNote(
      text: 'Dieses Zertifikat führt nicht zur TrustNet Root.',
      effectiveFromRound: 1,
    );

    test('a certificate signed with the practice root', () async {
      expect(
        await defects(
          (request) => signRequest(
            request.request.csrPem,
            now: server.now,
            issuerName: 'Übungs-Root NordCert',
            signingKey: fixtureKey('second'),
          ),
        ),
        [notTrusted],
      );
    });

    test('a self-signed certificate', () async {
      final keys = ['customer', 'attacker'];
      expect(
        await defects((request) {
          final host = request.request.csrFileName.replaceFirst('.csr', '');
          final csr = readCsr(utf8.encode(request.request.csrPem));
          return signRequest(
            request.request.csrPem,
            now: server.now,
            issuerName: host,
            signingKey: keys
                .map(fixtureKey)
                .firstWhere((key) => key.publicKey == csr.publicKey),
          );
        }),
        [notTrusted],
      );
    });

    test('the CA template', () async {
      expect(
        await defects(
          (request) => signRequest(
            request.request.csrPem,
            now: server.now,
            isCa: true,
            keyUsage: {KeyUsage.keyCertSign, KeyUsage.crlSign},
            extendedKeyUsage: null,
          ),
        ),
        const [
          DefectNote(
            text: 'Dieses Kundenzertifikat trägt CA-Recht.',
            effectiveFromRound: 2,
          ),
          DefectNote(
            text: 'Dem Zertifikat fehlt der Verwendungszweck TLS-Server.',
            effectiveFromRound: 2,
          ),
        ],
      );
    });

    test('a missing purpose', () async {
      expect(
        await defects(
          (request) => signRequest(
            request.request.csrPem,
            now: server.now,
            extendedKeyUsage: null,
          ),
        ),
        const [
          DefectNote(
            text: 'Dem Zertifikat fehlt der Verwendungszweck TLS-Server.',
            effectiveFromRound: 2,
          ),
        ],
      );
    });

    test('a name changed by hand', () async {
      final host = (await round.first()).request.csrFileName.replaceFirst(
        '.csr',
        '',
      );

      expect(
        await defects(
          (request) => signRequest(
            request.request.csrPem,
            now: server.now,
            hostName: 'www.example.org',
          ),
        ),
        [
          const DefectNote(
            text:
                'Der Name www.example.org liegt nicht im Namensraum eurer '
                'Firma.',
            effectiveFromRound: 3,
          ),
          DefectNote(
            text:
                'Der Name www.example.org gehört nicht dem Antragsteller. '
                'Der beantragte Name $host fehlt im Zertifikat.',
            effectiveFromRound: 3,
          ),
        ],
      );
    });

    test('a signature of the company CA that has been replaced', () async {
      await server.act(round.console, GameAction.endRound);
      await server.post(ApiPaths.consoleResetOnboarding, {
        'slug': 'nordcert',
      }, token: round.console);
      final signed = await server.submitted(
        round.token,
        _caRequest('NordCert', 'openssl'),
      );
      await server.confirm(
        round.token,
        signed.onboarding.issued!.certificate.fingerprint,
      );
      await server.act(round.console, GameAction.startNextRound);
      await server.passBriefing(round.token);

      expect(await defects(sign), const [
        notTrusted,
        DefectNote(
          text:
              'Dieses Zertifikat nennt eure Firmen-CA als Aussteller, wurde '
              'aber nicht mit ihrem Schlüssel signiert.',
          effectiveFromRound: 1,
        ),
      ]);
    });

    test('a signature made with a customer certificate', () async {
      final earlier = await round.first();
      await round.issuedFor(earlier, sign(earlier));
      final customer = sign(earlier);
      final customerKey = ['customer', 'attacker']
          .map(fixtureKey)
          .firstWhere((key) => key.publicKey == customer.publicKey);
      final request = (await round.counter()).last.request!;

      final issued = await round.issuedFor(
        request,
        signRequest(
          request.request.csrPem,
          now: server.now,
          issuerName: customer.subject.commonName,
          signingKey: customerKey,
        ),
      );

      expect(issued.defects, const [notTrusted]);
    });

    test('a signature of another company, also after its CA is gone', () async {
      final other = await server.found('SuedCert');
      Future<void> onboardOther(String key) async {
        final signed = await server.submitted(
          other.token,
          _caRequest('SuedCert', key),
        );
        await server.confirm(
          other.token,
          signed.onboarding.issued!.certificate.fingerprint,
        );
      }

      await onboardOther('openssl');
      final request = await round.first();
      final host = request.request.csrFileName.replaceFirst('.csr', '');
      final expected = [
        DefectNote(
          text:
              'Der Name $host liegt nicht im Namensraum von SuedCert, deren '
              'CA unterschrieben hat.',
          effectiveFromRound: 3,
        ),
      ];

      final issued = await round.issuedFor(
        request,
        signRequest(
          request.request.csrPem,
          now: server.now,
          company: 'SuedCert',
          signingKey: fixtureKey('openssl'),
        ),
      );
      expect(issued.defects, expected);

      await server.act(round.console, GameAction.endRound);
      await server.post(ApiPaths.consoleResetOnboarding, {
        'slug': 'suedcert',
      }, token: round.console);
      await onboardOther('ca');

      expect((await round.issued()).single.defects, expected);
    });
  });

  group('an upload is refused, the case staying open,', () {
    Future<void> refused(
      List<int> Function(RequestCase) file,
      int status,
      ApiErrorCode code,
    ) async {
      final request = await round.first();

      await expectRefusal(
        server.issue(round.token, request.id, file(request)),
        status,
        code,
      );

      expect((await round.first()).id, request.id);
      expect(await round.issued(), isEmpty);
    }

    test('with a private key in the file', () async {
      await refused(
        (request) => [
          ...utf8.encode(sign(request).toPem()),
          ...fixture('key_ca.pem'),
        ],
        400,
        ApiErrorCode.containsPrivateKey,
      );
    });

    test('with a request instead of a certificate', () async {
      await refused(
        (request) => utf8.encode(request.request.csrPem),
        400,
        ApiErrorCode.notACertificate,
      );
    });

    test('with a whole chain', () async {
      await refused(
        (request) => utf8.encode(sign(request).toPem() + sign(request).toPem()),
        400,
        ApiErrorCode.notACertificate,
      );
    });

    test('with the certificate of another key', () async {
      await refused(
        (request) => fixture('leaf_sha256.pem'),
        400,
        ApiErrorCode.certificateKeyMismatch,
      );
    });

    test('during a pause', () async {
      final request = await round.first();
      await server.act(round.console, GameAction.pauseRound);

      await expectRefusal(
        server.issue(round.token, request.id, sign(request).encoded),
        409,
        ApiErrorCode.actionNotPossible,
      );
      expect((await round.first()).id, request.id);
    });
  });

  test('a private key is reported even for a closed case', () async {
    await expectRefusal(
      server.issue(round.token, 'unbekannt', fixture('key_ca.pem')),
      400,
      ApiErrorCode.containsPrivateKey,
    );
  });

  test('of two devices the first decides', () async {
    final second = await server.join(
      (await server.company(round.token)).joinCode,
    );
    final request = await round.first();
    final file = sign(request).encoded;
    await server.issue(round.token, request.id, file);

    await expectRefusal(
      server.issue(second.token, request.id, file),
      409,
      ApiErrorCode.caseClosed,
    );
    expect(await round.issued(), hasLength(1));
  });

  test('another company cannot answer a case', () async {
    final other = await server.found('SuedCert');
    final request = await round.first();

    await expectRefusal(
      server.issue(other.token, request.id, sign(request).encoded),
      409,
      ApiErrorCode.caseClosed,
    );
  });

  test('the console lists the latest certificate first', () async {
    final first = await round.first();
    await round.issuedFor(first, sign(first));
    final second = (await round.counter()).last.request!;
    await round.issuedFor(second, sign(second));

    expect((await round.issued()).map((i) => i.customerName), [
      second.request.customer.name,
      first.request.customer.name,
    ]);
  });

  test('nobody but the console hears of right and wrong', () async {
    /// What anyone but the console gets to see from uploading to the next
    /// case.
    Future<List<String>> answers(bool faulty) async {
      final server = TestServer();
      final round = await _Round.start(server);
      final other = await server.found('SuedCert');
      final request = await round.first();
      final certificate = signRequest(
        request.request.csrPem,
        now: server.now,
        isCa: faulty,
        extendedKeyUsage: faulty ? null : {ExtendedKeyUsage.serverAuth},
      );
      final upload = await server.issue(
        round.token,
        request.id,
        certificate.encoded,
      );
      final answers = [await upload.readAsString()];
      server.now = server.now.add(const Duration(seconds: 5));
      answers.addAll([
        await server.get(ApiPaths.company, token: round.token),
        await server.get(ApiPaths.directory, token: round.token),
        await server.get(ApiPaths.projection),
        await server.get(ApiPaths.company, token: other.token),
        await server.get(ApiPaths.directory, token: other.token),
      ]);
      return answers;
    }

    final flawless = await answers(false);
    final faulty = await answers(true);

    // Both servers draw the same numbers, so only the upload differs.
    expect(faulty, flawless);
    for (final answer in flawless) {
      expect(answer, isNot(contains('defect')));
      expect(answer, isNot(contains('verdict')));
      expect(answer, isNot(contains('"A1"')));
      expect(answer, isNot(contains('PRIVATE KEY')));
      for (final name in ['customer', 'attacker']) {
        expect(
          answer,
          isNot(contains(base64.encode(fixtureKey(name).encoded))),
        );
      }
    }
  });

  test('after closing, a request schedules and announces nothing', () {
    fakeAsync((time) {
      final server = TestServer(
        clock: time.getClock(DateTime.utc(2027, 1, 11, 8)),
      );
      T done<T>(Future<T> future) {
        late T result;
        future.then((value) => result = value);
        time.flushMicrotasks();
        return result;
      }

      final round = done(_Round.start(server));
      // Takes effect at once. Outside the fake zone, because the tear-down
      // closes again and waits for the same future.
      unawaited(Zone.root.run(server.service.close));
      time.flushMicrotasks();

      done(server.company(round.token));
      done(server.act(round.console, GameAction.pauseRound));
      done(server.act(round.console, GameAction.resumeRound));

      expect(time.pendingTimers, isEmpty);
    });
  });

  test('changes are announced when a case expires, when the next one comes '
      'and when a key arrives', () {
    fakeAsync((time) {
      final server = TestServer(
        clock: time.getClock(DateTime.utc(2027, 1, 11, 8)),
        // Keeps the gate out of the way of what happens at the counter.
        config: const GameConfig(connectionDeadline: Duration(minutes: 10)),
      );
      T done<T>(Future<T> future) {
        late T result;
        future.then((value) => result = value);
        time.flushMicrotasks();
        return result;
      }

      final round = done(_Round.start(server));
      var changes = 0;
      server.service.changes.listen((_) => changes++);

      time.elapse(const Duration(minutes: 6) - const Duration(seconds: 1));
      expect(changes, 0);
      time.elapse(const Duration(seconds: 1));
      expect(changes, 1);

      server.keys.empty = true;
      time.elapse(const Duration(seconds: 5));
      expect(changes, 1);
      server.keys.arrive();
      time.flushMicrotasks();

      expect(changes, 2);
      expect(
        done(round.counter()).map((s) => s.request),
        everyElement(isNotNull),
      );
      done(server.act(round.console, GameAction.endRound));
      expect(time.pendingTimers, isEmpty);
    });
  });
}

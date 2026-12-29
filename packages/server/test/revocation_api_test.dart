import 'dart:convert';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/domain/pki/pki.dart'
    show buildCrl, readCertificate;
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

/// Revocation in round 4 as the browsers get it.
void main() {
  late TestServer server;
  late String console;
  late String nord;
  late String sued;

  Future<void> passBriefings() async {
    await server.passBriefing(nord);
    await server.passBriefing(sued, company: 'SuedCert', caKey: 'customer');
  }

  Future<void> nextRound() async {
    await server.act(console, GameAction.endRound);
    await server.act(console, GameAction.startNextRound);
    await passBriefings();
  }

  Future<void> open({
    int round = 4,
    LevelShares shares = neighboursAtGate,
  }) async {
    server = TestServer(
      config: GameConfig(
        shares: shares,
        revocation: const RevocationRules(latestNotice: Duration(minutes: 1)),
      ),
    );
    console = (await server.login()).token;
    await server.act(console, GameAction.openTutorial);
    nord = await server.onboarded('NordCert');
    sued = await server.onboarded('SuedCert', caKey: 'customer');
    await server.act(console, GameAction.prepareRounds);
    await server.act(console, GameAction.startRound);
    await passBriefings();
    for (var i = 1; i < round; i++) {
      await nextRound();
    }
  }

  /// NordCert's list with these certificates.
  Future<List<int>> listOf(
    List<CertificateDetails> certificates, {
    String key = 'ca',
  }) async {
    final own = (await server.directory(nord)).companies
        .singleWhere((c) => c.own);
    return buildCrl(
      issuer: readCertificate(utf8.encode(own.certificate.pem)).subject,
      signingKey: fixtureKey(key),
      revoked: {
        for (final certificate in certificates)
          readCertificate(utf8.encode(certificate.pem)).serialNumber:
              server.now,
      },
      thisUpdate: server.now,
      nextUpdate: server.now.add(const Duration(days: 30)),
    ).encoded;
  }

  Future<CompanyView> publish(List<CertificateDetails> certificates) async {
    final answer = await server.publish(nord, await listOf(certificates));
    final body = await answer.readAsString();
    expect(answer.statusCode, 200, reason: body);
    return CompanyViewMapper.fromJson(body);
  }

  Future<UrgentNotice?> notice([String? token]) async =>
      (await server.company(token ?? nord)).desk!.notice;

  Future<List<ConnectionCase>> connections(String token) async => [
    for (final slot in (await server.company(token)).desk!.gate)
      ?slot.connection,
  ];

  group('a revocation list', () {
    test('is no subject before round 4', () async {
      await open(round: 3);
      final view = await server.company(nord);
      expect(view.canPublishRevocationList, isFalse);
      expect(view.revocationList, isNull);
      final directory = await server.directory(nord);
      expect(directory.showsRevocationLists, isFalse);
      expect(
        directory.companies.map((c) => c.revocationList),
        everyElement(isNull),
      );

      await expectRefusal(
        server.publish(nord, await listOf([])),
        409,
        ApiErrorCode.actionNotPossible,
      );
    });

    test('is shown to its company and in the directory', () async {
      await open();
      var directory = await server.directory(sued);
      expect(directory.showsRevocationLists, isTrue);
      DirectoryEntry entry() =>
          directory.companies.singleWhere((c) => c.name == 'NordCert');
      expect(entry().revocationList, isNull);
      expect(
        directory.companies.where((c) => c.revocationList != null),
        hasLength(3),
      );
      expect((await server.company(nord)).canPublishRevocationList, isTrue);
      final other = (await server.join((await server.company(nord)).joinCode))
          .token;

      final shown = entry().certificate;
      server.now = server.now.add(const Duration(seconds: 7));
      final view = await publish([shown]);

      expect(view.revocationList!.publishedAt, server.now);
      expect(view.revocationList!.serialNumbers, [shown.serialNumber]);
      expect((await server.company(other)).revocationList, view.revocationList);
      directory = await server.directory(sued);
      expect(entry().revocationList, view.revocationList);
    });

    test('names its numbers as certificates do, in their order', () async {
      await open();
      final answer = await server.publish(nord, fixture('crl.pem'));
      expect(answer.statusCode, 200);
      expect((await server.company(nord)).revocationList!.serialNumbers, [
        '20:02',
        '20:03',
      ]);
    });

    test('is announced to every browser', () async {
      await open();
      final changed = server.service.changes.first;
      await publish([]);
      await changed;
    });

    test('that is none or not the company\'s own is refused', () async {
      await open();
      await expectRefusal(
        server.publish(nord, fixture('ca.pem')),
        400,
        ApiErrorCode.notARevocationList,
      );
      await expectRefusal(
        server.publish(nord, await listOf([], key: 'openssl')),
        400,
        ApiErrorCode.revocationListSignatureInvalid,
      );
    });

    test('is taken during a pause and between the rounds', () async {
      await open();
      await server.act(console, GameAction.pauseRound);
      await publish([]);
      await server.act(console, GameAction.endRound);
      expect((await server.company(nord)).canPublishRevocationList, isTrue);
      await publish([]);
    });
  });

  group('the urgent notice', () {
    test('reaches both devices, the console and nobody else', () async {
      await open();
      final other = (await server.join((await server.company(nord)).joinCode))
          .token;
      expect(await notice(), isNull);
      server.now = server.now.add(const Duration(minutes: 1, seconds: 10));

      final shown = (await notice())!;
      expect(shown.sinceReceived, Duration.zero);
      expect(shown.revokedAfter, isNull);
      expect(shown.hostName, shown.certificate.subjectAltNames!.single);
      expect(shown.customerName, isNotEmpty);
      expect(await notice(other), shown);
      expect((await notice(sued))!.id, isNot(shown.id));

      server.now = server.now.add(const Duration(minutes: 2));
      expect((await notice())!.sinceReceived, const Duration(minutes: 2));
      final done = (await publish([shown.certificate])).desk!.notice!;
      expect(done.revokedAfter, const Duration(minutes: 2));
      expect(shown.revoked, isFalse);
      expect(done.revoked, isTrue);
      expect(await notice(other), done);

      final record = (await server.console(console)).companies
          .singleWhere((c) => c.name == 'NordCert')
          .notice!;
      expect(record.round, 4);
      expect(record.hostName, shown.hostName);
      expect(record.revokedAfter, const Duration(minutes: 2));
      expect(record.uses, 0);

      final later = (await publish([])).desk!.notice!;
      expect(later.revokedAfter, done.revokedAfter);
      expect(later.revoked, isFalse);
    });
  });

  group('nothing gives away', () {
    /// All keys of a JSON value with the types below them.
    Object? shape(Object? json) => switch (json) {
      Map<String, Object?>() => json.map((k, v) => MapEntry(k, shape(v))),
      List<Object?>() => json.map(shape).toSet().toList(),
      _ => json.runtimeType,
    };

    Future<Map<String, Object?>> raw(String token) async =>
        jsonDecode(await server.get(ApiPaths.company, token: token))
            as Map<String, Object?>;

    /// SuedCert's gate with NordCert's stolen certificate, which it has free
    /// places for.
    Future<ConnectionCase> openWithStolen() async {
      await open();
      server.now = server.now.add(const Duration(minutes: 1));
      final stolen = (await notice())!.certificate;
      server.now = server.now.add(const Duration(minutes: 3));
      for (final connection in await connections(sued)) {
        if (connection.chain.first == stolen) continue;
        await server.judge(sued, connection.id, Decision.trust);
      }
      server.now = server.now.add(const Duration(seconds: 5));
      final shown = await connections(sued);
      expect(shown, hasLength(2));
      return shown.singleWhere((c) => c.chain.first == stolen);
    }

    test('a stolen certificate at the gate', () async {
      final stolen = await openWithStolen();
      final other = (await connections(sued))
          .singleWhere((c) => c.id != stolen.id);

      expect(shape(stolen.toMap()), shape(other.toMap()));
      expect(stolen.id.length, other.id.length);
      expect(stolen.remaining, isNotNull);
      expect(
        jsonEncode((await raw(sued))['desk']),
        isNot(contains(RegExp('gestohlen|gesperrt|Sperrliste'))),
      );

      for (final connection in [stolen, other]) {
        final answer = await server.judge(sued, connection.id, Decision.trust);
        expect(answer.statusCode, 200);
      }
      final closed = [
        for (final slot in (await server.company(sued)).desk!.gate)
          shape(slot.lastClosed!.toMap()),
      ];
      expect(closed.first, closed.last);
    });

    test('to its issuer that somebody has trusted it', () async {
      final stolen = await openWithStolen();
      final before = await raw(nord);
      final directory = await server.get(ApiPaths.directory, token: nord);

      await server.judge(sued, stolen.id, Decision.trust);

      expect(await raw(nord), before);
      expect(await server.get(ApiPaths.directory, token: nord), directory);
      expect(
        (await server.console(console)).companies
            .singleWhere((c) => c.name == 'NordCert')
            .notice!
            .uses,
        1,
      );
    });
  });

  test('a complaint says which half is still missing', () async {
    await open(shares: studentsAtGate);
    // Certificates with a CA right, until SuedCert has one of them.
    ConnectionCase? shown;
    var seed = 50;
    while (shown == null) {
      for (final slot in (await server.company(nord)).desk!.counter) {
        if (slot.request case final request?) {
          await server.issue(
            nord,
            request.id,
            signRequest(
              request.request.csrPem,
              now: server.now,
              serialSeed: seed++,
              isCa: true,
            ).encoded,
          );
        }
      }
      for (final connection in await connections(sued)) {
        if (connection.chain.first.basicConstraints?.isCa ?? false) {
          shown = connection;
        } else {
          await server.judge(sued, connection.id, Decision.trust);
        }
      }
      server.now = server.now.add(const Duration(seconds: 5));
    }
    await server.judge(
      sued,
      shown.id,
      Decision.reject,
      RejectionReason.caRight,
    );
    Future<ComplaintCase> complaint() async =>
        (await server.company(nord)).desk!.complaints.single;
    final waiting = await complaint();
    expect(waiting.revoked, isFalse);
    expect(waiting.replaced, isFalse);

    await server.issue(
      nord,
      waiting.id,
      signRequest(
        waiting.request.csrPem,
        now: server.now,
        serialSeed: seed++,
      ).encoded,
    );
    expect((await complaint()).revoked, isFalse);
    expect((await complaint()).replaced, isTrue);
    expect((await complaint()).retryDefects, isEmpty);

    final view = await publish([waiting.certificate]);
    expect(view.desk!.complaints, isEmpty);
  });
}

import 'dart:convert';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

/// The gate and the complaints in rounds 2 and 3.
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

  Future<void> open(
    LevelShares shares, {
    int round = 1,
    Difficulty difficulty = Difficulty.normal,
  }) async {
    server = TestServer(config: GameConfig(shares: shares));
    console = (await server.login()).token;
    await server.act(console, GameAction.openTutorial);
    await server.post(ApiPaths.consoleDifficulty, {
      'difficulty': difficulty.name,
    }, token: console);
    nord = await server.onboarded('NordCert');
    sued = await server.onboarded('SuedCert', caKey: 'customer');
    await server.act(console, GameAction.prepareRounds);
    await server.act(console, GameAction.startRound);
    await passBriefings();
    for (var i = 1; i < round; i++) {
      await nextRound();
    }
  }

  Future<List<ConnectionCase>> connections(String token) async => [
    for (final slot in (await server.company(token)).desk!.gate)
      ?slot.connection,
  ];

  for (final difficulty in [Difficulty.normal, Difficulty.hard]) {
    test('every attack at the gate is explained in the settlement, '
        '${difficulty.name}', () async {
      final hard = difficulty == Difficulty.hard;
      await open(attacksAtGate, round: 3, difficulty: difficulty);
      final byVerdict = <String, SettledCase>{};
      for (var i = 0; i < 20; i++) {
        for (final connection in await connections(nord)) {
          await server.judge(nord, connection.id, Decision.trust);
        }
        await server.act(console, GameAction.endRound);
        for (final settled in (await server.settlements(
          nord,
        )).rounds.last.cases.where((c) => !c.briefing)) {
          byVerdict['${settled.resolution.rightVerdict} '
                  '${settled.resolution.explanation.first}'] =
              settled;
        }
        await server.act(console, GameAction.repeatRound);
        await server.confirmBriefings(nord);
      }

      CaseResolution explained(String start) => byVerdict.values
          .firstWhere((c) => c.resolution.explanation.first.startsWith(start))
          .resolution;

      final z2 = explained('Kette und Name stimmen. Aber');
      expect(z2.rightVerdict, 'abweisen (unzulässiges CA-Recht)');
      expect(z2.highlighted, {
        CertificateField.basicConstraints,
        CertificateField.keyUsage,
      });
      expect(
        z2.explanation.single,
        matches('(AlpenTrust|HanseSign|RheinCert) hat hier einen schweren'),
      );

      final z3 = explained('Jede Signatur in dieser Kette ist echt.');
      expect(
        z3.rightVerdict,
        hard
            ? 'abweisen (Aussteller ist keine Zertifizierungsstelle oder '
                  'unzulässiges CA-Recht)'
            : 'abweisen (Aussteller ist keine Zertifizierungsstelle)',
      );
      expect(z3.explanation, hasLength(hard ? 2 : 1));
      expect(z3.chain!.boxes.map((box) => box.origin), [
        ChainOrigin.presented,
        ChainOrigin.sentAlong,
        ChainOrigin.directory,
        ChainOrigin.directory,
      ]);
      expect([
        for (final box in z3.chain!.boxes) box.defects.length,
      ], hard ? [0, 0, 1, 0] : [0, 1, 0, 0]);
      expect(z3.chain!.missingAnchor, isNull);

      final z4 = explained('Dieses Zertifikat ist echt, aber nur für');
      expect(z4.rightVerdict, 'abweisen (Verwendungszweck passt nicht)');
      expect(z4.highlighted, {CertificateField.extendedKeyUsage});

      final n5 = explained('Das Zertifikat ist in Ordnung – aber');
      expect(n5.rightVerdict, 'abweisen (Name passt nicht zum Ziel)');
      expect(
        n5.explanation.single,
        contains('gehört zu ${n5.certificate!.subjectAltNames!.single}, und'),
      );

      final n6 = explained('Kette, Zweck und Name passen zum Ziel.');
      expect(
        n6.rightVerdict,
        'abweisen (Name liegt außerhalb des Namensraums des Ausstellers)',
      );
      final issuer = n6.chain!.boxes[1].name.replaceFirst(' CA', '');
      expect(n6.explanation.single, contains('Aber $issuer hat einen Namen'));
      expect(
        n6.chain!.boxes.first.defects.single,
        'Der Name ${n6.certificate!.subjectAltNames!.single} liegt nicht im '
        'Namensraum von $issuer.',
      );
      final owner = RegExp(r'für den (\w+) zuständig')
          .firstMatch(n6.explanation.single)![1]!;
      expect(owner, isNot(issuer));
      expect(
        n6.certificate!.subjectAltNames!.single,
        endsWith('.${owner.toLowerCase()}.trustnet.game'),
      );

      if (hard) {
        expect(
          explained('Die Kette ist in sich schlüssig').rightVerdict,
          'abweisen (Kette führt nicht zur TrustNet Root oder Signatur passt '
          'nicht zum angegebenen Aussteller)',
        );
      }
    });

    test('no certificate at the gate gives itself away by more than its '
        'attack, ${difficulty.name}', () async {
      final secret = RegExp(
        [
          r'\b[KZNP][1-9]\b',
          for (final attack in GateAttack.values)
            RegExp.escape(attack.shortName),
          'disguise',
          'attack',
          'AttackSource',
        ].join('|'),
      );
      await open(attacksAtGate, round: 3, difficulty: difficulty);
      for (var i = 0; i < 10; i++) {
        final body = await server.get(ApiPaths.company, token: nord);
        // Base64 may hold anything.
        final texts = body.replaceAll(RegExp('"(pem|csrPem)":"[^"]*"'), '');
        expect(texts, isNot(contains(secret)));
        for (final connection in await connections(nord)) {
          expect(connection.chain, hasLength(2));
          expect(connection.remaining, const Duration(minutes: 3));
          final leaf = connection.chain.first;
          expect(leaf.serialNumber.split(':'), hasLength(8));
          expect(
            server.now.difference(leaf.validFrom).inMinutes,
            inInclusiveRange(1, 10),
          );
          expect(
            leaf.validUntil.difference(leaf.validFrom),
            const Duration(days: 365),
          );
          expect(leaf.subject, matches(RegExp('^CN=.*O=')));
        }
        await server.act(console, GameAction.endRound);
        await server.act(console, GameAction.repeatRound);
      }
    });
  }

  test('all verdicts on an attack of round 3 get the same answer', () async {
    final answers = <String>[];
    for (final reason in [null, ...RejectionReason.values.take(7)]) {
      await open(attacksAtGate, round: 3);
      final connection = (await connections(nord)).first;
      final answer = await server.judge(
        nord,
        connection.id,
        reason == null ? Decision.trust : Decision.reject,
        reason,
      );
      expect(answer.statusCode, 200);
      answers.add(
        (await answer.readAsString()).replaceAll('"rejected"', '"trusted"'),
      );
    }
    expect(answers.toSet(), hasLength(1));
  });

  test('a complaint shows the CSR from round 3 on', () async {
    await open(studentsAtGate);
    final request = (await server.company(nord)).desk!.counter.first.request!;
    await server.issue(
      nord,
      request.id,
      signRequest(
        request.request.csrPem,
        now: server.now,
        signingKey: fixtureKey('openssl'),
      ).encoded,
    );
    server.now = server.now.add(const Duration(minutes: 3));
    await server.projection();
    server.now = server.now.add(const Duration(seconds: 5));
    final presented = (await connections(sued))
        .firstWhere((c) => c.target == request.request.hostName);
    await server.judge(
      sued,
      presented.id,
      Decision.reject,
      RejectionReason.chain,
    );

    Future<CsrContent?> shown() async =>
        (await server.company(nord)).desk!.complaints.single.request.csr;

    expect(await shown(), isNull);
    await nextRound();
    expect(await shown(), isNull);
    await nextRound();
    expect((await shown())!.subjectAltNames, [request.request.hostName]);
    expect(jsonEncode((await shown())!.toMap()), isNot(contains('CA')));
  });
}

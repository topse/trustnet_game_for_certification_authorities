import 'dart:convert';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import 'support.dart';
import 'table.dart';

/// Publishing revocation lists and what they do at the gate (Spielregeln §8.1
/// and §8.4).
void main() {
  const neighbours = ['alpentrust', 'hansesign', 'rheincert'];
  late GameTable table;
  late Company nord;
  late Company sued;

  Matcher refused(ApiErrorCode code) =>
      throwsA(isA<Refusal>().having((r) => r.code, 'code', code));

  void open(GameConfig config, {int round = 4}) {
    table = GameTable(config: config);
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    table
      ..start()
      ..goTo(round);
  }

  DirectoryListing listing(String slug) =>
      table.game.directory.singleWhere((l) => l.slug == slug);

  group('a published list', () {
    test('stands in the directory with its time and replaces the former '
        'one', () {
      open(onlyNeighbours);
      expect(listing('nordcert').revocationList, isNull);
      final first = readCertificate(fixture('ca.pem'));
      final second = readCertificate(fixture('root.pem'));

      table.publish(nord, [first]);
      expect(listing('nordcert').revocationList!.at, table.now);
      expect(listing('nordcert').revocationList!.crl.revoked.keys, [
        first.serialNumber,
      ]);

      table
        ..wait(const Duration(seconds: 20))
        ..publish(nord, [second]);
      expect(listing('nordcert').revocationList!.at, table.now);
      expect(listing('nordcert').revocationList!.crl.revoked.keys, [
        second.serialNumber,
      ]);
    });

    test('is taken as PEM and DER as OpenSSL writes them', () {
      open(onlyNeighbours);
      // Signed with the key of NordCert's CA.
      for (final name in ['crl.pem', 'crl.der']) {
        table.game.publishRevocationList(nord, fixture(name));
        expect(nord.revocationList!.crl.revoked.keys, [
          BigInt.from(0x2002),
          BigInt.from(0x2003),
        ]);
      }
    });

    test('has to be one and to be signed by the company\'s CA', () {
      open(onlyNeighbours);
      table.publish(nord);
      final before = nord.revocationList;
      final list = table.listOf(nord, const []);
      for (final file in [
        <int>[],
        utf8.encode('Sperrliste'),
        fixture('ca.pem'),
        fixture('ca_request.der'),
        fixture('key_ca.pem'),
        list.encoded.sublist(0, 100),
        utf8.encode(list.toPem() * 2),
      ]) {
        expect(
          () => table.game.publishRevocationList(nord, file),
          refused(ApiErrorCode.notARevocationList),
        );
      }
      expect(
        () => table.game.publishRevocationList(
          nord,
          table.listOf(nord, const [], signingKey: 'openssl').encoded,
        ),
        refused(ApiErrorCode.revocationListSignatureInvalid),
      );
      expect(nord.revocationList, same(before));
    });

    test('is not possible before round 4 and after the end', () {
      open(onlyNeighbours, round: 3);
      void refusedNow() {
        expect(table.game.revocationPossible(nord), isFalse);
        expect(
          () => table.publish(nord),
          refused(ApiErrorCode.actionNotPossible),
        );
      }

      refusedNow();
      table.game.apply(GameAction.endRound);
      refusedNow();

      table.game.apply(GameAction.startNextRound);
      expect(table.game.revocationPossible(nord), isTrue);

      table.game
        ..apply(GameAction.endRound)
        ..apply(GameAction.endGame);
      refusedNow();
    });

    test('is taken during a pause and between the rounds', () {
      open(onlyNeighbours);
      table.game.apply(GameAction.pauseRound);
      table.publish(nord);
      expect(nord.revocationList!.at, table.now);

      table.game.apply(GameAction.endRound);
      table
        ..wait(const Duration(minutes: 1))
        ..publish(nord);
      expect(nord.revocationList!.at, table.now);
    });

    test('vanishes when the CA is replaced', () {
      open(onlyNeighbours);
      table.publish(nord);
      table.game
        ..apply(GameAction.endRound)
        ..resetOnboarding(nord.slug);
      expect(listing('nordcert').revocationList, isNotNull);
      expect(table.game.revocationPossible(nord), isFalse);

      table.game
        ..submitCaRequest(
          nord,
          buildCsr(
            subject: DistinguishedName.of(commonName: 'NordCert CA'),
            key: fixtureKey('openssl'),
          ).encoded,
        )
        ..confirmCaImport(
          nord,
          hexWithColons(nord.pendingCa!.certificate.fingerprint),
        );

      expect(listing('nordcert').revocationList, isNull);
      expect(table.game.revocationPossible(nord), isTrue);
    });
  });

  group('the neighbours', () {
    test('have a list with a few numbers from the start of round 4 on', () {
      open(onlyNeighbours, round: 3);
      table.game.apply(GameAction.endRound);
      for (final slug in neighbours) {
        expect(listing(slug).revocationList, isNull);
      }

      table.game.apply(GameAction.startNextRound);

      for (final slug in neighbours) {
        final list = listing(slug).revocationList!;
        expect(list.at, table.now);
        expect(list.crl.revoked.length, inInclusiveRange(3, 6));
        // Eight random bytes, as every other serial number.
        for (final serial in list.crl.revoked.keys) {
          expect(serial.bitLength, inInclusiveRange(40, 64));
        }
        expect(
          verifySignature(list.crl, listing(slug).certificate.publicKey),
          isTrue,
        );
      }
    });

    test('never present one of those', () {
      const shares = CaseShares(
        counterAttack: 0,
        gateAttack: 50,
        gateStudent: 0,
        gateNeighbour: 50,
      );
      open(const GameConfig(shares: LevelShares(normal: shares)), round: 3);
      table.game
        ..apply(GameAction.endRound)
        ..apply(GameAction.startNextRound);
      final unseen = {
        for (final slug in neighbours)
          ...listing(slug).revocationList!.crl.revoked.keys,
      };
      table.game
        ..confirmBriefings(nord, 4)
        ..advance();
      final presented = <BigInt>{};
      var revoked = 0;
      void look() {
        for (final connection in table.connections(nord)) {
          presented.add(connection.certificate.serialNumber);
          if (table.check(connection).contains(Defect.revoked)) revoked++;
        }
      }

      look();
      passBriefing(table.game, nord, now: table.now);
      for (var i = 0; i < 30; i++) {
        look();
        table.repeatRound();
      }

      expect(revoked, greaterThan(1));
      expect(presented.intersection(unseen), isEmpty);
      final listed = {
        for (final slug in neighbours)
          ...listing(slug).revocationList!.crl.revoked.keys,
      };
      expect(listed, containsAll(unseen));
    });

    test('publish anew with every case of theirs, so that the time tells '
        'nothing', () {
      const shares = CaseShares(
        counterAttack: 0,
        gateAttack: 50,
        gateStudent: 0,
        gateNeighbour: 50,
      );
      open(const GameConfig(shares: LevelShares(normal: shares)));
      final sources = <Object>{};
      for (var i = 0; i < 40; i++) {
        table
          ..wait(const Duration(seconds: 10))
          ..repeatRound();
        for (final connection in table.connections(nord)) {
          final issuer = table.game.directory.singleWhere(
            (l) => l.name == connection.issuer.name,
          );
          expect(issuer.revocationList!.at, table.now);
          sources.add(switch (connection.source) {
            AttackSource(:final attack) => attack,
            final other => other.runtimeType,
          });
        }
      }
      expect(sources, containsAll([GateAttack.revoked, NeighbourSource]));
    });
  });

  group('S2', () {
    test('is flawless but for its number on the list of the neighbour', () {
      open(onlyAttacks);
      final seen = <ConnectionCase>[];
      for (var i = 0; i < 20; i++) {
        seen.addAll([
          for (final connection in table.connections(nord))
            if (connection.source case AttackSource(attack: GateAttack.revoked))
              connection,
        ]);
        table.repeatRound();
      }
      expect(seen, isNotEmpty);
      for (final connection in seen) {
        expect(table.check(connection), [Defect.revoked]);
        final issuer = table.game.directory.singleWhere(
          (l) => l.certificate == connection.sentAlong,
        );
        expect(neighbours, contains(issuer.slug));
        expect(namesLieWithin([connection.target], issuer.namespace), isTrue);
      }
    });

    test('is the briefing case of round 4, which offers its reason', () {
      open(onlyNeighbours, round: 3);
      expect(
        table.game.offeredReasons,
        isNot(contains(RejectionReason.revoked)),
      );
      table.game
        ..apply(GameAction.endRound)
        ..apply(GameAction.startNextRound)
        ..confirmBriefings(nord, 4)
        ..advance();

      final briefing = table.connections(nord).single;
      expect(briefing.briefing, isTrue);
      expect((briefing.source as AttackSource).attack, GateAttack.revoked);
      expect(table.check(briefing), [Defect.revoked]);
      // The counter has none in this round.
      expect(table.requests(nord), hasLength(2));

      expect(table.game.offeredReasons.last, RejectionReason.revoked);
      final verdict = table.judge(
        nord,
        briefing,
        Decision.reject,
        RejectionReason.revoked,
      );
      expect(verdict.reasonRight, isTrue);
    });
  });

  group('a pupils\' certificate', () {
    late ConnectionCase connection;
    late IssuedCertificate issued;

    void present({bool isCa = false}) {
      open(onlyStudents);
      issued = table.issueServer(nord, isCa: isCa);
      for (final shown in table.connections(sued)) {
        table.judge(sued, shown, Decision.trust);
      }
      table.wait(const Duration(seconds: 5));
      connection = table
          .connections(sued)
          .firstWhere(
            (c) => switch (c.source) {
              StudentSource(:final certificate) => certificate == issued,
              _ => false,
            },
          );
    }

    int points(Company company) =>
        table.game.scores.pointsOf(company, withRunning: true);

    test('is judged by the list as it is at the verdict', () {
      present();
      table.publish(nord, [issued.certificate]);
      final before = points(sued);

      final verdict = table.judge(
        sued,
        connection,
        Decision.reject,
        RejectionReason.revoked,
      );

      expect(verdict.effectiveDefects, [Defect.revoked]);
      expect(verdict.reasonRight, isTrue);
      expect(points(sued), before + 10);
      expect(table.game.complaintsOf(nord), isEmpty);
    });

    test('is flawless again once a list without it is published', () {
      present();
      table
        ..publish(nord, [issued.certificate])
        ..publish(nord);

      expect(
        table.judge(sued, connection, Decision.trust).decisionRight,
        isTrue,
      );
    });

    test('that was revoked costs its issuer nothing', () {
      present();
      table.publish(nord, [issued.certificate]);
      final before = points(nord);

      final verdict = table.judge(sued, connection, Decision.trust);

      expect(verdict.decisionRight, isFalse);
      expect(points(nord), before);
      // The lesser damage, for two companies.
      expect(table.game.scores.runningDamage, 80);
    });

    for (final (decision, expected, damage) in [
      (Decision.reject, 10, 0),
      (Decision.trust, -20, 80),
    ]) {
      test('that is faulty and revoked costs its issuer nothing: '
          '${decision.name}', () {
        present(isCa: true);
        table.publish(nord, [issued.certificate]);
        final before = points(nord);
        final examiner = points(sued);

        final verdict = table.judge(
          sued,
          connection,
          decision,
          decision == Decision.reject ? RejectionReason.caRight : null,
        );

        expect(verdict.effectiveDefects, [Defect.caRight, Defect.revoked]);
        expect(table.game.complaintsOf(nord), isEmpty);
        expect(points(nord), before);
        expect(points(sued), examiner + expected);
        expect(table.game.scores.runningDamage, damage);
      });
    }

    test('that is faulty and revoked elsewhere only is complained about', () {
      present(isCa: true);
      table.publish(nord, [nord.caCertificate!]);
      final before = points(nord);

      table.judge(sued, connection, Decision.reject, RejectionReason.caRight);

      expect(table.game.complaintsOf(nord), hasLength(1));
      expect(points(nord), before - 10);
    });
  });
}

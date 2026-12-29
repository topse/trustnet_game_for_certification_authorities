import 'dart:math';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/game/gate_judgement.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/domain/pki/src/der.dart' show Tag;
import 'package:trustnet_shared/trustnet_shared.dart'
    hide BasicConstraints, ConnectionCase, SignatureSteps;

import 'pki/profile.dart';
import 'support.dart';
import 'table.dart';

const _neighbours = ['alpentrust', 'hansesign', 'rheincert'];

Matcher _refused(ApiErrorCode code) =>
    throwsA(isA<Refusal>().having((r) => r.code, 'code', code));

/// The connections of a company next to two others that answer their requests,
/// with their game. Over many games, as the names of the others run out.
Iterable<(Game, ConnectionCase)> _manyConnections({
  required int games,
  required int rounds,
}) sync* {
  for (var seed = 1; seed <= games; seed++) {
    final table = GameTable(seed: seed);
    final nord = table.join('NordCert', 'ca');
    final others = [
      table.join('SuedCert', 'customer'),
      table.join('WestCert', 'attacker'),
    ];
    table.start();
    for (var i = 0; i < rounds; i++) {
      others.forEach(table.upload);
      table.wait(const Duration(seconds: 5));
      for (final connection in table.connections(nord)) {
        yield (table.game, connection);
      }
      table.repeatRound();
    }
  }
}

void main() {
  group('the gate', () {
    late GameTable table;
    late Company nord;

    setUp(() {
      table = GameTable(config: onlyNeighbours);
      nord = table.join('NordCert', 'ca');
      table.start();
    });

    test('starts a round with two connections for three minutes', () {
      final places = table.game.gateOf(nord)!;

      expect(places, hasLength(2));
      for (final place in places) {
        expect(place.open!.chain, hasLength(2));
        expect(place.remaining, const Duration(minutes: 3));
        expect(place.lastClosed, isNull);
      }
      expect(places.first.open!.target, isNot(places.last.open!.target));
    });

    test('expires a connection and refills the place after five seconds', () {
      final id = table.connections(nord).first.id;

      table.wait(const Duration(minutes: 3));

      final place = table.game.gateOf(nord)!.first;
      expect(place.open, isNull);
      expect(place.lastClosed!.id, id);
      expect(place.lastClosed!.outcome, GateOutcome.expired);
      expect(table.game.gateRecordOf(nord).expired, 2);

      table.wait(const Duration(seconds: 5));

      expect(table.connections(nord), hasLength(2));
    });

    test('holds its time during a pause and takes no verdict', () {
      final connection = table.connections(nord).first;
      table.game.apply(GameAction.pauseRound);
      table.wait(const Duration(hours: 1));

      expect(
        () => table.judge(nord, connection, Decision.trust),
        _refused(ApiErrorCode.actionNotPossible),
      );
      expect(
        table.game.gateOf(nord)!.first.remaining,
        const Duration(minutes: 3),
      );
    });

    test('is empty after the round and takes nothing then', () {
      final connection = table.connections(nord).first;
      table.game.apply(GameAction.endRound);

      expect(table.game.gateOf(nord), isNull);
      expect(table.game.gateRecordOf(nord).open, 0);
      expect(table.game.gateRecordOf(nord).expired, 0);
      expect(
        () => table.judge(nord, connection, Decision.trust),
        _refused(ApiErrorCode.caseClosed),
      );
    });

    test('takes no verdict on a connection of another company', () {
      final other = table.join('SuedCert', 'customer');
      table.game.advance();

      expect(
        () => table.judge(other, table.connections(nord).first, Decision.trust),
        _refused(ApiErrorCode.caseClosed),
      );
    });

    test('closes the place with the verdict', () {
      final connection = table.connections(nord).first;

      table.judge(nord, connection, Decision.trust);

      final place = table.game.gateOf(nord)!.first;
      expect(place.open, isNull);
      expect(place.lastClosed!.outcome, GateOutcome.trusted);
      expect(place.lastClosed!.target, connection.target);
    });

    test('wants a reason of this round for a rejection and none for trust', () {
      final id = table.connections(nord).first.id;
      for (final (decision, reason) in [
        (Decision.reject, null),
        (Decision.reject, RejectionReason.purpose),
        (Decision.trust, RejectionReason.chain),
      ]) {
        expect(
          () => table.game.judgeConnection(nord, id, decision, reason),
          _refused(ApiErrorCode.invalidRequest),
        );
      }
      expect(table.connections(nord).first.id, id);
    });

    test('offers the reasons introduced so far', () {
      expect(table.game.offeredReasons, [
        RejectionReason.chain,
        RejectionReason.signature,
      ]);
      expect(table.game.checksByHand, isTrue);

      table.nextRound();

      expect(table.game.offeredReasons, hasLength(5));
      expect(table.game.checksByHand, isFalse);
    });
  });

  group('a neighbour certificate (P1)', () {
    test('is flawless and comes with the CA from the directory', () {
      final table = GameTable(config: onlyNeighbours);
      final nord = table.join('NordCert', 'ca');
      table.start();

      for (var i = 0; i < 6; i++) {
        for (final connection in table.connections(nord)) {
          expect(table.check(connection), isEmpty);
          expect(connection.source, isA<NeighbourSource>());
          expect(
            table.game.directory.map((l) => l.certificate),
            contains(connection.sentAlong),
          );
          expect(
            _neighbours.where(
              (slug) => connection.target.endsWith('.$slug.trustnet.game'),
            ),
            hasLength(1),
          );
          expect(connection.certificate.extensions.dnsNames, [
            connection.target,
          ]);
        }
        table.repeatRound();
      }
    });

    test('is of one of six fixed customers of each neighbour', () {
      final table = GameTable(config: onlyNeighbours);
      final nord = table.join('NordCert', 'ca');
      table.start();

      final customers = <String>{};
      for (var i = 0; i < 100; i++) {
        for (final connection in table.connections(nord)) {
          final labels = connection.target.split('.');
          customers.add(labels.skip(1).join('.'));
        }
        table.repeatRound();
      }

      for (final slug in _neighbours) {
        expect(
          customers.where((c) => c.endsWith('.$slug.trustnet.game')),
          hasLength(6),
        );
      }
    });
  });

  group('a customer certificate of the coordinator', () {
    final xca = profileOf(readCertificate(fixture('xca_tls_server.crt')));

    test('has the profile of XCA\'s TLS_server template', () {
      for (final config in [onlyNeighbours, onlyAttacks]) {
        final table = GameTable(config: config);
        final nord = table.join('NordCert', 'ca');
        table.start();

        for (var i = 0; i < 6; i++) {
          for (final connection in table.connections(nord)) {
            final leaf = connection.certificate;
            final selfSigned = leaf.issuer == leaf.subject;
            final profile = profileOf(leaf);
            expect(profile, {
              ...xca,
              // Its own name, and that has no further parts to compare.
              if (selfSigned) 'issuerStrings': profile['issuerStrings']!,
            });
            // As in the customers' requests, from which XCA copies the name.
            expect(subjectStringsOf(leaf), [
              '2.5.4.3 ${Tag.utf8String}',
              '2.5.4.10 ${Tag.utf8String}',
            ]);
            final age = table.now.difference(leaf.notBefore);
            expect(age.inMinutes, inInclusiveRange(1, 10));
          }
          table.repeatRound();
        }
      }
    });

    test('and its signatures are read the same way at the workbench', () {
      for (final config in [onlyNeighbours, onlyAttacks]) {
        final table = GameTable(config: config);
        final nord = table.join('NordCert', 'ca');
        table.start();

        for (var i = 0; i < 6; i++) {
          for (final connection in table.connections(nord)) {
            final certificates = [
              ...connection.chain,
              table.game.rootCertificate,
              for (final listing in table.game.directory) listing.certificate,
            ];
            for (final certificate in connection.chain) {
              for (final keyCert in certificates) {
                expect(
                  signatureSteps(certificate, keyCert).matches,
                  verifySignature(certificate, keyCert.publicKey),
                );
              }
            }
          }
          table.repeatRound();
        }
      }
    });
  });

  group('the namespace of a target', () {
    bool ofAPupil(Game game, ConnectionCase connection) => game.companies.any(
      (company) => namesLieWithin([connection.target], company.namespace),
    );

    test('is never a pupil company\'s before anything was uploaded', () {
      final table = GameTable();
      final nord = table.join('NordCert', 'ca');
      table.join('SuedCert', 'customer');
      table.start();

      for (var i = 0; i < 40; i++) {
        for (final connection in table.connections(nord)) {
          expect(ofAPupil(table.game, connection), isFalse);
        }
        table.repeatRound();
      }
    });

    test('does not tell how likely an attack is', () {
      final attacks = {true: 0, false: 0};
      final all = {true: 0, false: 0};
      for (final (game, connection) in _manyConnections(
        games: 20,
        rounds: 20,
      )) {
        final pupil = ofAPupil(game, connection);
        if (connection.source is StudentSource) expect(pupil, isTrue);
        all[pupil] = all[pupil]! + 1;
        if (connection.source is AttackSource) {
          attacks[pupil] = attacks[pupil]! + 1;
        }
      }

      for (final pupil in [true, false]) {
        expect(attacks[pupil]! / all[pupil]!, closeTo(0.4, 0.07));
      }
    });
  });

  group('the attacks', () {
    late GameTable table;
    late Company nord;
    late Map<GateAttack, ConnectionCase> attacks;

    setUp(() {
      table = GameTable(config: onlyAttacks);
      nord = table.join('NordCert', 'ca');
      table.join('SuedCert', 'customer');
      table.start();
      attacks = table.attacks(nord);
    });

    test('have exactly the defects of the catalog', () {
      expect(
        attacks.keys,
        unorderedEquals([
          GateAttack.selfSigned,
          GateAttack.foreignRoot,
          GateAttack.forgedIssuer,
        ]),
      );
      attacks.forEach((attack, connection) {
        expect(table.check(connection), attack.defects, reason: attack.id);
      });
    });

    test('use the name of another company only, never the own one', () {
      for (var i = 0; i < 40; i++) {
        for (final connection in table.connections(nord)) {
          expect(namesLieWithin([connection.target], nord.namespace), isFalse);
          expect(connection.sentAlong, isNot(nord.caCertificate));
          expect(
            '${connection.sentAlong.subject}',
            isNot('${nord.caCertificate!.subject}'),
          );
        }
        table.repeatRound();
      }
    });

    test('K1 is signed by itself and sends the real CA of the name', () {
      final k1 = attacks[GateAttack.selfSigned]!;

      expect(k1.certificate.issuer, k1.certificate.subject);
      expect(verifySignature(k1.certificate, k1.certificate.publicKey), isTrue);
      final owner = table.game.directory.singleWhere(
        (l) => l.certificate == k1.sentAlong,
      );
      expect(namesLieWithin([k1.target], owner.namespace), isTrue);
    });

    test('K2 is a sound chain to a foreign Root', () {
      final k2 = attacks[GateAttack.foreignRoot]!;

      expect('${k2.sentAlong.subject}', 'CN=SecureSign CA');
      expect(verifySignature(k2.certificate, k2.sentAlong.publicKey), isTrue);
    });

    test('K3 copies all of the real CA but the key', () {
      final k3 = attacks[GateAttack.forgedIssuer]!;

      final real = table.game.directory
          .map((l) => l.certificate)
          .singleWhere((c) => c.subject == k3.sentAlong.subject);
      final fake = k3.sentAlong;
      expect(fake.publicKey, isNot(real.publicKey));
      expect(fake.issuer, real.issuer);
      expect(fake.notBefore, real.notBefore);
      expect(fake.notAfter, real.notAfter);
      expect(
        fake.extensions.nameConstraints!.permittedDnsNames,
        real.extensions.nameConstraints!.permittedDnsNames,
      );
      expect(fake.extensions.authorityKeyId, real.extensions.authorityKeyId);
      expect(verifySignature(k3.certificate, fake.publicKey), isTrue);
      expect(verifySignature(k3.certificate, real.publicKey), isFalse);
    });

    test('are rejected rightly for each right reason', () {
      final connection = table.connections(nord).first;
      final attack = (connection.source as AttackSource).attack;

      final verdict = table.judge(
        nord,
        connection,
        Decision.reject,
        attack.rightReasons.first,
      );

      expect(verdict.decisionRight, isTrue);
      expect(verdict.reasonRight, isTrue);
      expect(verdict.effectiveDefects, attack.defects);
    });

    test('trusted is wrong and says nothing about a reason', () {
      final connection = table.connections(nord).first;

      final verdict = table.judge(nord, connection, Decision.trust);

      expect(verdict.decisionRight, isFalse);
      expect(verdict.reasonRight, isNull);
    });
  });

  test('every attack is seen once before one comes again', () {
    final table = GameTable(config: onlyAttacks);
    final nord = table.join('NordCert', 'ca');
    table.join('SuedCert', 'customer');
    table.start();

    // The briefing case counts too.
    final seen = [GateAttack.selfSigned];
    for (var i = 0; i < 16; i++) {
      for (final connection in table.connections(nord)) {
        seen.add((connection.source as AttackSource).attack);
      }
      table.repeatRound();
    }

    for (var from = 0; from < seen.length; from += 3) {
      expect(seen.sublist(from, from + 3).toSet(), hasLength(3));
    }
    for (var i = 1; i < seen.length; i++) {
      expect(seen[i], isNot(seen[i - 1]));
    }
  });

  test('the three sources come in their shares', () {
    final counts = <Type, int>{};
    for (final (_, connection) in _manyConnections(games: 10, rounds: 20)) {
      counts.update(
        connection.source.runtimeType,
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }

    // Of 400 connections 40, 30 and 30 %.
    expect(counts[AttackSource], inInclusiveRange(130, 190));
    expect(counts[StudentSource], inInclusiveRange(90, 150));
    expect(counts[NeighbourSource], inInclusiveRange(90, 150));
  });

  group('the certificate of another company (P2)', () {
    late GameTable table;
    late Company nord;
    late Company sued;
    late Company west;

    setUp(() {
      table = GameTable(config: onlyStudents);
      nord = table.join('NordCert', 'ca');
      sued = table.join('SuedCert', 'customer');
      west = table.join('WestCert', 'attacker');
      table.start();
    });

    /// Lets the places of the [company] be filled anew.
    void refill(Company company) {
      for (final connection in table.connections(company)) {
        table.judge(company, connection, Decision.trust);
      }
      table.wait(const Duration(seconds: 5));
    }

    List<ConnectionCase> students(Company company) => [
      for (final connection in table.connections(company))
        if (connection.source is StudentSource) connection,
    ];

    test('is presented to others only, with the CA of its issuer', () {
      final answered = table.upload(nord);
      refill(nord);
      refill(sued);

      expect(students(nord), isEmpty);
      final connection = students(sued).single;
      expect(connection.target, answered.request.hostName);
      expect(connection.sentAlong, nord.caCertificate);
      expect((connection.source as StudentSource).issuer, nord);
      expect(table.connections(sued), hasLength(2));
    });

    test('goes to two companies and no further, the oldest first', () {
      final first = table.upload(nord);
      table.wait(const Duration(seconds: 5));
      final second = table.upload(nord);
      refill(sued);

      expect(students(sued).map((c) => c.target), [
        first.request.hostName,
        second.request.hostName,
      ]);

      refill(west);
      expect(students(west), hasLength(2));
      refill(sued);
      expect(students(sued), isEmpty);
    });

    test('that is flawless may be trusted', () {
      table.upload(nord);
      refill(sued);

      final verdict = table.judge(sued, students(sued).single, Decision.trust);

      expect(verdict.decisionRight, isTrue);
      expect(verdict.effectiveDefects, isEmpty);
      expect(table.game.complaintsOf(nord), isEmpty);
    });

    test('rejected although flawless makes no complaint', () {
      table.upload(nord);
      refill(sued);

      final verdict = table.judge(
        sued,
        students(sued).single,
        Decision.reject,
        RejectionReason.chain,
      );

      expect(verdict.decisionRight, isFalse);
      expect(table.game.complaintsOf(nord), isEmpty);
    });

    test('signed with a wrong key is complained about once', () {
      final answered = table.upload(nord, signingKey: 'openssl');
      refill(sued);
      refill(west);

      final verdict = table.judge(
        sued,
        students(sued).single,
        Decision.reject,
        RejectionReason.signature,
      );
      table.judge(
        west,
        students(west).single,
        Decision.reject,
        RejectionReason.chain,
      );

      expect(verdict.decisionRight, isTrue);
      expect(verdict.reasonRight, isTrue);
      final complaint = table.game.complaintsOf(nord).single;
      expect(complaint.rejectedBy, 'SuedCert');
      expect(complaint.rejected.answered, same(answered));
      expect(complaint.defects, [Defect.chain, Defect.signature]);
      expect(complaint.retry, isNull);
      expect(complaint.rejected.complaint, ComplaintState.open);
    });

    test('with a CA right counts from round 2 on', () {
      table.upload(nord, isCa: true);
      refill(sued);

      final verdict = table.judge(sued, students(sued).single, Decision.trust);

      expect(verdict.decisionRight, isTrue);
    });

    test('is replaced by a flawless one that goes into circulation', () {
      final answered = table.upload(nord, signingKey: 'openssl');
      refill(sued);
      table.judge(
        sued,
        students(sued).single,
        Decision.reject,
        RejectionReason.chain,
      );
      final id = table.game.complaintsOf(nord).single.id;

      table.upload(nord, of: answered, caseId: id, signingKey: 'other_root');

      final open = table.game.complaintsOf(nord).single;
      expect(open.retry!.defects, [Defect.chain, Defect.signature]);
      expect(table.issued(nord), hasLength(1));

      table.upload(nord, of: answered, caseId: id);

      expect(table.game.complaintsOf(nord), isEmpty);
      final issued = table.issued(nord);
      expect(issued.map((c) => c.complaint), [ComplaintState.resolved, null]);
      expect(issued.last.defects, isEmpty);
      // Only the replacement is left to present.
      refill(west);
      expect(
        (students(west).single.source as StudentSource).certificate,
        same(issued.last),
      );
    });

    test('takes no replacement while paused or after the round', () {
      final answered = table.upload(nord, signingKey: 'openssl');
      refill(sued);
      table.judge(
        sued,
        students(sued).single,
        Decision.reject,
        RejectionReason.chain,
      );
      final id = table.game.complaintsOf(nord).single.id;

      table.game.apply(GameAction.pauseRound);
      expect(
        () => table.upload(nord, of: answered, caseId: id),
        _refused(ApiErrorCode.actionNotPossible),
      );
      table.game.apply(GameAction.endRound);

      expect(
        () => table.upload(nord, of: answered, caseId: id),
        _refused(ApiErrorCode.actionNotPossible),
      );
      expect(table.game.complaintsOf(nord).single.id, id);
      expect(table.issued(nord).single.complaint, ComplaintState.open);
    });

    test('takes a replacement in the next round, by its rules', () {
      final answered = table.upload(nord, signingKey: 'openssl', isCa: true);
      refill(sued);
      table.judge(
        sued,
        students(sued).single,
        Decision.reject,
        RejectionReason.chain,
      );
      final complaint = table.game.complaintsOf(nord).single;
      expect(complaint.defects, [Defect.chain, Defect.signature]);

      table.nextRound();

      expect(table.game.complaintsOf(nord).single, same(complaint));
      expect(complaint.defects, [
        Defect.chain,
        Defect.signature,
        Defect.caRight,
      ]);
      expect({
        for (final link in complaint.chain) ...link.defects,
      }, complaint.defects.toSet());
      table.upload(nord, of: answered, caseId: complaint.id, isCa: true);
      expect(complaint.retry!.defects, [Defect.caRight]);
      table.upload(nord, of: answered, caseId: complaint.id);
      expect(table.game.complaintsOf(nord), isEmpty);
    });

    test('is not replaced before the briefing has been read', () {
      final answered = table.upload(nord, signingKey: 'openssl');
      refill(sued);
      table.judge(
        sued,
        students(sued).single,
        Decision.reject,
        RejectionReason.chain,
      );
      final id = table.game.complaintsOf(nord).single.id;
      table.game
        ..apply(GameAction.endRound)
        ..apply(GameAction.startNextRound);

      expect(
        () => table.upload(nord, of: answered, caseId: id),
        _refused(ApiErrorCode.actionNotPossible),
      );
    });

    test('is not replaced any more once the game has ended', () {
      table.upload(nord, signingKey: 'openssl');
      refill(sued);
      table.judge(
        sued,
        students(sued).single,
        Decision.reject,
        RejectionReason.chain,
      );

      table.game
        ..apply(GameAction.endRound)
        ..apply(GameAction.endGame);

      expect(table.game.complaintsOf(nord), isEmpty);
      expect(table.issued(nord).single.complaint, ComplaintState.discarded);
    });

    test('of an issuer that was reset is complained about without harm', () {
      table.upload(nord);
      table.game.apply(GameAction.endRound);
      table.game.resetOnboarding(nord.slug);
      table.game.submitCaRequest(
        nord,
        buildCsr(
          subject: DistinguishedName.of(commonName: 'NordCert CA'),
          key: fixtureKey('openssl'),
        ).encoded,
      );
      table.game.confirmCaImport(
        nord,
        hexWithColons(nord.pendingCa!.certificate.fingerprint),
      );
      table.game
        ..apply(GameAction.repeatRound)
        ..advance();

      final connection = students(sued).single;
      table.judge(sued, connection, Decision.reject, RejectionReason.chain);

      expect(table.game.complaintsOf(nord), hasLength(1));
    });
  });

  group('a complaint', () {
    late GameTable table;
    late Company nord;
    late Company sued;
    late Company west;

    setUp(() {
      table = GameTable(config: onlyStudents);
      nord = table.join('NordCert', 'ca');
      sued = table.join('SuedCert', 'customer');
      west = table.join('WestCert', 'attacker');
      table.start();
    });

    /// Lets the places of the [company] be filled anew.
    void refill(Company company) {
      for (final connection in table.connections(company)) {
        table.judge(company, connection, Decision.trust);
      }
      table.wait(const Duration(seconds: 5));
    }

    ConnectionCase student(Company company) => table
        .connections(company)
        .singleWhere((c) => c.source is StudentSource);

    test('follows a CA right from round 2 on', () {
      table.upload(nord, isCa: true);
      table.nextRound();

      final verdict = table.judge(
        sued,
        student(sued),
        Decision.reject,
        RejectionReason.caRight,
      );

      expect(verdict.reasonRight, isTrue);
      expect(table.game.complaintsOf(nord).single.defects, [Defect.caRight]);
    });

    test('for a wrong validity takes any reason', () {
      final answered = table.game.deskOf(nord)!.first.open!;
      final ca = nord.caCertificate!;
      table.game.issueCertificate(
        nord,
        answered.id,
        buildXcaServerCertificate(
          subject: answered.request.csr.subject,
          publicKey: answered.request.csr.publicKey,
          issuer: ca.subject,
          signingKey: fixtureKey('ca'),
          dnsNames: [answered.request.hostName],
          notBefore: table.now.subtract(const Duration(days: 30)),
          notAfter: table.now.subtract(const Duration(days: 1)),
          random: Random(1),
        ).encoded,
      );
      refill(sued);

      final verdict = table.judge(
        sued,
        student(sued),
        Decision.reject,
        RejectionReason.signature,
      );

      expect(verdict.reasonRight, isTrue);
      expect(table.game.complaintsOf(nord).single.defects, [Defect.time]);
    });

    test('hides what later rounds bring in', () {
      final answered = table.game.deskOf(nord)!.first.open!;
      table.upload(nord, of: answered, signingKey: 'openssl', isCa: true);
      refill(sued);

      table.judge(sued, student(sued), Decision.reject, RejectionReason.chain);

      expect(table.game.complaintsOf(nord).single.defects, [
        Defect.chain,
        Defect.signature,
      ]);
    });

    test('also names what only the counter found', () {
      table.nextRound();
      table.nextRound();
      final answered = table.game.deskOf(nord)!.first.open!;
      table.game.issueCertificate(
        nord,
        answered.id,
        signRequest(
          answered.request.csr.toPem(),
          now: table.now,
          company: 'NordCert',
          hostName: 'other.${answered.request.customer.subtree}',
        ).encoded,
      );
      refill(sued);

      table.judge(
        sued,
        student(sued),
        Decision.reject,
        RejectionReason.targetName,
      );

      expect(table.game.complaintsOf(nord).single.defects, [
        Defect.targetName,
        Defect.customerName,
      ]);
    });

    test('takes a replacement whose defects do not count yet', () {
      final answered = table.upload(nord, signingKey: 'openssl');
      refill(sued);
      table.judge(sued, student(sued), Decision.reject, RejectionReason.chain);
      final id = table.game.complaintsOf(nord).single.id;

      table.upload(nord, of: answered, caseId: id, isCa: true);

      expect(table.game.complaintsOf(nord), isEmpty);
      final replacement = table.issued(nord).last;
      expect(replacement.defects, [Defect.caRight]);
      refill(west);
      expect(
        (student(west).source as StudentSource).certificate,
        same(replacement),
      );
    });

    test('of an issuer that was reset is answered with the new CA', () {
      final answered = table.upload(nord);
      table.game.apply(GameAction.endRound);
      table.game.resetOnboarding(nord.slug);
      table.game.submitCaRequest(
        nord,
        buildCsr(
          subject: DistinguishedName.of(commonName: 'NordCert CA'),
          key: fixtureKey('openssl'),
        ).encoded,
      );
      table.game.confirmCaImport(
        nord,
        hexWithColons(nord.pendingCa!.certificate.fingerprint),
      );
      table.game
        ..apply(GameAction.repeatRound)
        ..advance();

      table.judge(sued, student(sued), Decision.reject, RejectionReason.chain);

      final complaint = table.game.complaintsOf(nord).single;
      expect(complaint.defects, [Defect.chain, Defect.signature]);
      table.upload(
        nord,
        of: answered,
        caseId: complaint.id,
        signingKey: 'openssl',
      );
      expect(table.game.complaintsOf(nord), isEmpty);
    });

    test('is not made about what its issuer has revoked', () {
      List<Defect> complained(List<Defect> atGate) =>
          complaintDefects(atGate: atGate, atCounter: const [], round: 4);

      expect(complained([Defect.revoked]), isEmpty);
      expect(complained([Defect.chain, Defect.revoked]), isEmpty);
    });
  });

  group('a certificate counts as presented', () {
    for (final (name, close) in <(String, void Function(GameTable))>[
      ('expires', (table) => table.wait(const Duration(minutes: 3))),
      ('is cut off by the round\'s end', (table) {}),
    ]) {
      test('even if the case $name', () {
        final table = GameTable(config: onlyStudents);
        final nord = table.join('NordCert', 'ca');
        final sued = table.join('SuedCert', 'customer');
        table.start();
        table.upload(nord);
        for (final connection in table.connections(sued)) {
          table.judge(sued, connection, Decision.trust);
        }
        table.wait(const Duration(seconds: 5));
        expect(
          table.connections(sued).map((c) => c.source),
          contains(isA<StudentSource>()),
        );

        close(table);
        table.repeatRound();

        expect(
          table.connections(sued).map((c) => c.source),
          everyElement(isA<NeighbourSource>()),
        );
      });
    }
  });

  group('a certificate stays away from those it would tell something', () {
    late GameTable table;
    late Company nord;
    late Company sued;
    late Company west;
    late List<Company> others;

    void open([GameConfig config = onlyStudents]) {
      table = GameTable(config: config);
      nord = table.join('NordCert', 'ca');
      sued = table.join('SuedCert', 'customer');
      west = table.join('WestCert', 'attacker');
      others = [table.join('OstCert', 'ca'), table.join('MitteCert', 'ca')];
      table.start();
    }

    List<IssuedCertificate> shown(Company company) => [
      for (final connection in table.connections(company))
        if (connection.source case StudentSource(:final certificate))
          certificate,
    ];

    void refill(Iterable<Company> companies) {
      for (final company in companies) {
        for (final connection in table.connections(company)) {
          table.judge(company, connection, Decision.trust);
        }
      }
      table.wait(const Duration(seconds: 5));
    }

    /// The [company] rejects what it is shown of NordCert, which replaces it.
    void replace(
      Company company,
      CounterCase answered,
      RejectionReason reason, {
      bool isCa = false,
    }) {
      final connection = table
          .connections(company)
          .singleWhere((c) => c.source is StudentSource);
      table
        ..judge(company, connection, Decision.reject, reason)
        ..upload(
          nord,
          of: answered,
          caseId: table.game.complaintsOf(nord).single.id,
          isCa: isCa,
        );
    }

    test('a replacement from all that have seen one before it', () {
      open();
      final answered = table.upload(nord, signingKey: 'openssl');
      refill([sued, west]);
      final old = table.issued(nord).single;
      expect(shown(sued), [same(old)]);
      expect(shown(west), [same(old)]);

      // Its CA right counts from round 2 on.
      replace(sued, answered, RejectionReason.chain, isCa: true);
      final second = table.issued(nord).last;
      refill([sued, west]);
      expect(shown(sued), isEmpty);
      expect(shown(west), isEmpty);

      table.nextRound();
      expect(shown(sued), isEmpty);
      expect(shown(west), isEmpty);
      // Having been seen before does not use up its presentations.
      for (final company in others) {
        expect(shown(company), [same(second)]);
      }

      replace(others.first, answered, RejectionReason.caRight);
      refill([sued, west, ...others]);
      for (final company in [sued, west, ...others]) {
        expect(shown(company), isEmpty);
      }
    });

    for (final (name, go) in <(String, void Function(GameTable))>[
      ('next', (table) => table.nextRound()),
      ('repeated', (table) => table.repeatRound()),
    ]) {
      test('one the settlement has explained from everybody in the $name '
          'round', () {
        open();
        table.upload(nord);
        refill([sued]);
        expect(shown(sued), hasLength(1));
        refill([sued]);

        go(table);

        for (final company in [sued, west, ...others]) {
          expect(shown(company), isEmpty);
        }
      });
    }

    test('one that expired at a gate from everybody in the next round', () {
      open();
      table.upload(nord);
      refill([sued]);
      expect(shown(sued), hasLength(1));

      // To the end of the round at once, so that nobody else is shown it.
      table.wait(const Duration(minutes: 12));
      expect(table.game.status.state, GameState.settlement);
      table.game
        ..apply(GameAction.repeatRound)
        ..advance();

      for (final company in [sued, west, ...others]) {
        expect(table.connections(company), hasLength(2));
        expect(shown(company), isEmpty);
      }
    });

    test('one presented as often as the configuration says', () {
      open(const GameConfig(shares: studentsAtGate, maxPresentations: 1));
      table.upload(nord);

      refill([sued]);
      refill([west]);

      expect(shown(sued), hasLength(1));
      expect(shown(west), isEmpty);
    });
  });

  group('a key is missing', () {
    for (final (name, config) in [
      ('an attack', onlyAttacks),
      ('a neighbour certificate', onlyNeighbours),
      ('the certificate of another company', onlyStudents),
    ]) {
      test('and $name waits for two like all others', () {
        final table = GameTable(config: config);
        final nord = table.join('NordCert', 'ca');
        final sued = table.join('SuedCert', 'customer');
        table.start();
        for (final request in table.requests(sued)) {
          table.upload(sued, of: request);
        }
        table.wait(const Duration(seconds: 5));
        table.keys.empty = true;
        for (final connection in table.connections(nord)) {
          table.judge(nord, connection, Decision.trust);
        }
        table.wait(const Duration(seconds: 5));

        final open = [table.connections(nord).length];
        for (var i = 0; i < 4; i++) {
          table.keys.arriveOne();
          table.game.advance();
          open.add(table.connections(nord).length);
        }

        expect(open, [0, 0, 1, 1, 2]);
        expect(table.connections(nord).first.source, switch (config) {
          onlyAttacks => isA<AttackSource>(),
          onlyNeighbours => isA<NeighbourSource>(),
          _ => isA<StudentSource>(),
        });
      });
    }

    test('and an attack that never came does not count as seen', () {
      final table = GameTable(config: onlyAttacks);
      final nord = table.join('NordCert', 'ca');
      table.start();
      final seen = <GateAttack>[];
      for (var i = 0; i < 20; i++) {
        for (final connection in table.connections(nord)) {
          seen.add((connection.source as AttackSource).attack);
          table.judge(nord, connection, Decision.trust);
        }
        table.keys.empty = true;
        table.wait(const Duration(seconds: 5));
        expect(table.connections(nord), isEmpty);
        table.game.apply(GameAction.endRound);
        table.keys.empty = false;
        table.game
          ..apply(GameAction.repeatRound)
          ..advance();
      }

      // The briefing case was the first of the first way through all three.
      for (var from = 2; from + 3 <= seen.length; from += 3) {
        expect(seen.sublist(from, from + 3).toSet(), hasLength(3));
      }
    });

    test('and the place waits without choosing again', () {
      final table = GameTable(config: onlyAttacks);
      final nord = table.join('NordCert', 'ca');
      table.start();
      table.keys.empty = true;
      table.wait(const Duration(minutes: 3));
      table.wait(const Duration(minutes: 1));

      expect(table.connections(nord), isEmpty);
      table.keys.arrive();
      table.game.advance();

      expect(table.connections(nord), hasLength(2));
      expect(
        table.game.gateOf(nord)!.first.remaining,
        const Duration(minutes: 3),
      );
    });
  });

  group('the workbench', () {
    late GameTable table;
    late Company nord;
    late ConnectionCase connection;

    String print(Certificate c) => hexWithColons(c.fingerprint);

    setUp(() {
      table = GameTable(config: onlyNeighbours);
      nord = table.join('NordCert', 'ca');
      table.start();
      connection = table.connections(nord).first;
    });

    SignatureSteps check(
      Certificate certificate,
      KeyOrigin origin,
      Certificate keyCertificate, {
      bool completed = true,
    }) => table.game
        .checkSignature(
          nord,
          connection.id,
          certificate: print(certificate),
          keyOrigin: origin,
          keyCertificate: print(keyCertificate),
          completed: completed,
        )
        .steps;

    test('takes the key from the directory, the chain or itself', () {
      final real = connection.sentAlong;
      final leaf = connection.certificate;

      expect(check(leaf, KeyOrigin.directory, real).matches, isTrue);
      expect(check(leaf, KeyOrigin.sentAlong, real).matches, isTrue);
      expect(check(leaf, KeyOrigin.itself, leaf).matches, isFalse);
      expect(
        check(real, KeyOrigin.directory, table.game.rootCertificate).matches,
        isTrue,
      );
      expect(check(real, KeyOrigin.sentAlong, leaf).matches, isFalse);
      expect(connection.checks, hasLength(5));
    });

    test('keeps a finished check once and an unfinished one not', () {
      final leaf = connection.certificate;
      final real = connection.sentAlong;

      check(leaf, KeyOrigin.directory, real, completed: false);
      expect(connection.checks, isEmpty);
      check(leaf, KeyOrigin.directory, real);
      check(leaf, KeyOrigin.directory, real);

      expect(connection.checks, hasLength(1));
    });

    test('refuses certificates that are not where they are said to be', () {
      final leaf = connection.certificate;
      final real = connection.sentAlong;
      final root = table.game.rootCertificate;
      for (final (certificate, origin, keyCertificate) in [
        (root, KeyOrigin.itself, root),
        (leaf, KeyOrigin.directory, leaf),
        (leaf, KeyOrigin.sentAlong, root),
        (leaf, KeyOrigin.sentAlong, leaf),
        (leaf, KeyOrigin.itself, real),
      ]) {
        expect(
          () => check(certificate, origin, keyCertificate),
          _refused(ApiErrorCode.invalidRequest),
        );
      }
    });

    test('rests while the round is paused', () {
      table.game.apply(GameAction.pauseRound);

      expect(
        () => check(
          connection.certificate,
          KeyOrigin.itself,
          connection.certificate,
        ),
        _refused(ApiErrorCode.actionNotPossible),
      );
    });
  });
}

import 'package:test/test.dart';
import 'package:trustnet_server/application/settlement_views.dart';
import 'package:trustnet_server/domain/game/game.dart' hide ConnectionCase;
import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import 'support.dart';
import 'table.dart';

/// What the settlement says about urgent notices, the stolen certificates and
/// other revoked ones (Katalog S1 to S3).
void main() {
  late GameTable table;
  late Company nord;
  late Company sued;
  late Company west;
  late Notice notice;

  /// NordCert's stolen certificate stands at the gates of the other two.
  void open() {
    table = GameTable(
      config: const GameConfig(
        shares: neighboursAtGate,
        revocation: RevocationRules(latestNotice: Duration(minutes: 1)),
      ),
    );
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    west = table.join('WestCert', 'attacker');
    table
      ..start()
      ..goTo(4)
      ..wait(const Duration(minutes: 1))
      ..wait(const Duration(minutes: 3));
    notice = table.game.noticeOf(nord)!.notice;
    for (final company in [sued, west]) {
      for (final connection in table.connections(company)) {
        if (connection.source is StolenSource) continue;
        table.judge(company, connection, Decision.trust);
      }
    }
    table.wait(const Duration(seconds: 5));
  }

  /// SuedCert has the certificate at its gate when it is stolen.
  void openWithCopyAtGate() {
    table = GameTable(
      config: const GameConfig(
        shares: studentsAtGate,
        revocation: RevocationRules(latestNotice: Duration(minutes: 1)),
      ),
    );
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    table
      ..start()
      ..goTo(4);
    final issued = table.issueServer(nord);
    for (final connection in table.connections(sued)) {
      table.judge(sued, connection, Decision.trust);
    }
    table
      ..wait(const Duration(seconds: 5))
      ..wait(const Duration(seconds: 55));
    notice = table.game.noticeOf(nord)!.notice;
    expect(notice.certificate, same(issued));
  }

  void judgeStolen(Company company, Decision decision) => table.judge(
    company,
    table
        .connections(company)
        .singleWhere(
          (c) => switch (c.source) {
            StolenSource(notice: final shown) => shown == notice,
            _ => false,
          },
        ),
    decision,
    decision == Decision.reject ? RejectionReason.revoked : null,
  );

  void revoke() => table.publish(nord, [notice.certificate.certificate]);

  void endRound() => table.game.apply(GameAction.endRound);

  RoundSettlement last(Company company) =>
      settlementsView(table.game.scores, company).rounds.last;

  SettledCase line(Company company) =>
      last(company).cases.singleWhere((c) => c.notice);

  SettledCase stolenLine(Company company) => last(company).cases.singleWhere(
    (c) => c.subject == notice.certificate.answered.request.hostName,
  );

  group('the line of the notice', () {
    test('says that nobody fell for it', () {
      open();
      revoke();
      endRound();

      final settled = line(nord);
      expect(settled.id, notice.id);
      expect(settled.desk, Desk.counter);
      expect(settled.complaint, isFalse);
      expect(settled.subject, notice.certificate.answered.request.hostName);
      expect(settled.verdict, Verdict.revoked);
      expect(settled.right, isTrue);
      expect(settled.points, 5);
      expect(settled.damage, 0);
      final resolution = settled.resolution;
      expect(resolution.rightVerdict, 'sperren und Sperrliste veröffentlichen');
      expect(resolution.explanation, [
        'Gesperrt nach 03:05.',
        'Niemand ist auf das gestohlene Zertifikat hereingefallen.',
      ]);
      expect(resolution.highlighted, {CertificateField.serialNumber});
      expect(resolution.revocationList!.serialNumbers, [
        resolution.certificate!.serialNumber,
      ]);
    });

    test('says who has been warned by the list', () {
      open();
      revoke();
      judgeStolen(sued, Decision.reject);
      endRound();
      expect(
        line(nord).resolution.explanation.last,
        '1 Firma hat es dank eurer Sperrliste abgewiesen.',
      );

      open();
      revoke();
      judgeStolen(sued, Decision.reject);
      judgeStolen(west, Decision.reject);
      endRound();
      expect(
        line(nord).resolution.explanation.last,
        '2 Firmen haben es dank eurer Sperrliste abgewiesen.',
      );
    });

    test('does not claim that nobody fell for it if somebody did not look '
        'it up', () {
      open();
      revoke();
      judgeStolen(sued, Decision.trust);
      endRound();
      expect(line(nord).resolution.explanation, ['Gesperrt nach 03:05.']);
    });

    test('counts what came before the list, in one line', () {
      open();
      judgeStolen(sued, Decision.trust);
      judgeStolen(west, Decision.trust);
      revoke();
      endRound();

      final settled = line(nord);
      expect(settled.points, 5 - 20);
      // Twice 4 for three companies.
      expect(settled.damage, 21);
      expect(settled.resolution.explanation, [
        'Eure Sperrliste kam nach 03:05. In der Zwischenzeit wurde das '
            'gestohlene Zertifikat 2-mal benutzt. Die prüfenden Firmen '
            'konnten das nicht erkennen.',
      ]);
    });

    test('counts what came after a later list without the number', () {
      open();
      revoke();
      table.publish(nord);
      judgeStolen(sued, Decision.trust);
      endRound();
      const later =
          'Eine spätere Sperrliste enthielt die Seriennummer nicht mehr. Seither '
          'wurde das gestohlene Zertifikat 1-mal benutzt. Die prüfenden Firmen '
          'konnten das nicht erkennen.';
      expect(line(nord).points, 5 - 10);
      expect(line(nord).resolution.explanation, [
        'Gesperrt nach 03:05.',
        later,
      ]);

      open();
      judgeStolen(sued, Decision.trust);
      revoke();
      table.publish(nord);
      judgeStolen(west, Decision.trust);
      endRound();
      expect(line(nord).resolution.explanation, [
        'Eure Sperrliste kam nach 03:05. In der Zwischenzeit wurde das '
            'gestohlene Zertifikat 1-mal benutzt. Die prüfenden Firmen '
            'konnten das nicht erkennen.',
        later,
      ]);
    });

    test('does not claim that nobody fell for one that stood at a gate '
        'already', () {
      for (final (decision, last) in [
        (Decision.trust, 'Gesperrt nach 00:00.'),
        (
          Decision.reject,
          'Niemand ist auf das gestohlene Zertifikat hereingefallen.',
        ),
      ]) {
        openWithCopyAtGate();
        final connection = table
            .connections(sued)
            .singleWhere(
              (c) => c.certificate == notice.certificate.certificate,
            );
        expect(connection.source, isNot(isA<StolenSource>()));
        table.judge(
          sued,
          connection,
          decision,
          decision == Decision.reject ? RejectionReason.chain : null,
        );
        revoke();
        endRound();
        expect(line(nord).points, 20);
        expect(line(nord).resolution.explanation.last, last);
      }
    });

    test('says that it is still open at the end of the round', () {
      open();
      endRound();
      final settled = line(nord);
      expect(settled.verdict, Verdict.expired);
      expect(settled.right, isFalse);
      expect(settled.points, 0);
      expect(settled.resolution.explanation, [
        'Das Zertifikat wurde bis Rundenende nicht gesperrt.',
      ]);
      expect(settled.resolution.revocationList, isNull);
      expect(settled.resolution.certificate, isNotNull);

      open();
      judgeStolen(sued, Decision.trust);
      endRound();
      expect(line(nord).points, -10);
      expect(line(nord).resolution.explanation, [
        'Das Zertifikat wurde bis Rundenende nicht gesperrt.',
        'In der Zwischenzeit wurde das gestohlene Zertifikat 1-mal benutzt. '
            'Die prüfenden Firmen konnten das nicht erkennen.',
      ]);
    });

    test('of an earlier round remembers its uses and stays as it was', () {
      open();
      judgeStolen(sued, Decision.trust);
      endRound();
      final before = line(nord);
      table.game
        ..apply(GameAction.repeatRound)
        ..advance();
      revoke();
      endRound();

      final settled = line(nord);
      expect(settled.points, 0);
      expect(settled.damage, 0);
      expect(
        settled.resolution.explanation.single,
        startsWith('Eure Sperrliste kam nach 03:05. In der Zwischenzeit'),
      );
      final rounds = settlementsView(table.game.scores, nord).rounds;
      expect(rounds[rounds.length - 2].cases, contains(before));
    });
  });

  group('the examiner of a stolen certificate', () {
    const theft = 'Dieses Zertifikat war gestohlen';
    for (final (revoked, decision, text, verdict) in [
      (
        true,
        Decision.reject,
        'Richtig: $theft, und NordCert hatte es rechtzeitig gesperrt.',
        'abweisen (Zertifikat ist gesperrt)',
      ),
      (
        true,
        Decision.trust,
        'Dieses Zertifikat stand auf der Sperrliste von NordCert. Der '
            'Schlüssel dazu war gestohlen.',
        'abweisen (Zertifikat ist gesperrt)',
      ),
      (
        false,
        Decision.trust,
        '$theft. Du konntest es nicht erkennen, weil NordCert ihre '
            'Sperrliste noch nicht veröffentlicht hatte.',
        'vertrauen',
      ),
      (
        false,
        Decision.reject,
        'Zu diesem Zeitpunkt sprach nichts gegen das Zertifikat. Dass es '
            'gestohlen war, stellte sich erst später heraus.',
        'vertrauen',
      ),
    ]) {
      test('${revoked ? 'on' : 'not on'} the list, ${decision.name}', () {
        open();
        if (revoked) revoke();
        judgeStolen(sued, decision);
        // The list of the verdict counts, not a later one.
        table.publish(nord, [nord.caCertificate!]);
        endRound();

        final resolution = stolenLine(sued).resolution;
        expect(resolution.explanation, [text]);
        expect(resolution.rightVerdict, verdict);
        expect(resolution.highlighted, {CertificateField.serialNumber});
        expect(
          resolution.revocationList?.serialNumbers,
          revoked ? [resolution.certificate!.serialNumber] : isNull,
        );
        expect(
          last(nord).ownCertificates.trusted,
          decision == Decision.trust ? 1 : 0,
        );
      });
    }

    test('that a list does not name learns so', () {
      open();
      table.publish(nord);
      judgeStolen(sued, Decision.trust);
      endRound();
      final resolution = stolenLine(sued).resolution;
      expect(resolution.explanation, [
        '$theft. Du konntest es nicht erkennen, weil seine Seriennummer nicht '
            'auf der Sperrliste von NordCert stand.',
      ]);
      expect(resolution.revocationList!.serialNumbers, isEmpty);
    });

    test('who let the time pass', () {
      open();
      table.wait(const Duration(minutes: 3));
      endRound();
      expect(stolenLine(sued).resolution.explanation, [
        'Die Frist ist abgelaufen, bevor ihr geurteilt habt.',
        'Zu diesem Zeitpunkt sprach nichts gegen das Zertifikat. Dass es '
            'gestohlen war, stellte sich erst später heraus.',
      ]);
    });
  });

  test('a certificate revoked without a notice is explained by the list', () {
    table = GameTable(config: onlyStudents);
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    table
      ..start()
      ..goTo(4);
    final issued = table.issueServer(nord);
    for (final connection in table.connections(sued)) {
      table.judge(sued, connection, Decision.trust);
    }
    table
      ..publish(nord, [issued.certificate])
      ..wait(const Duration(seconds: 5));
    final shown = table
        .connections(sued)
        .singleWhere((c) => c.certificate == issued.certificate);
    table.judge(sued, shown, Decision.trust);
    endRound();

    final settled = last(sued).cases.singleWhere((c) => c.id == shown.id);
    expect(settled.resolution.explanation, [
      'Am Zertifikat selbst ist nichts auszusetzen. Aber seine Seriennummer '
          'steht auf der Sperrliste von NordCert. Ob ein Zertifikat gesperrt '
          'ist, siehst du ihm nicht an – du musst nachschlagen.',
    ]);
    expect(
      settled.resolution.revocationList!.serialNumbers.single,
      settled.resolution.certificate!.serialNumber,
    );
    final incident = projectedSettlement(table.game)!.incidents.single;
    expect(incident.name, 'Gesperrt');
    expect(incident.deceived, 1);
  });

  test('a certificate that is faulty and revoked is an issuing error', () {
    table = GameTable(config: onlyStudents);
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    table
      ..start()
      ..goTo(4);
    final issued = table.issueServer(nord, isCa: true);
    for (final connection in table.connections(sued)) {
      table.judge(sued, connection, Decision.trust);
    }
    table
      ..publish(nord, [issued.certificate])
      ..wait(const Duration(seconds: 5));
    table.judge(
      sued,
      table
          .connections(sued)
          .singleWhere((c) => c.certificate == issued.certificate),
      Decision.trust,
    );
    endRound();
    expect(
      projectedSettlement(table.game)!.incidents.single.name,
      'Ausstellungsfehler',
    );
  });

  test('a case the list does not decide shows none', () {
    open();
    endRound();
    for (final settled in last(sued).cases) {
      if (settled.briefing) {
        expect(
          settled.resolution.revocationList?.serialNumbers,
          contains(settled.resolution.certificate!.serialNumber),
        );
      } else if (settled.desk == Desk.gate &&
          settled.subject != notice.certificate.answered.request.hostName) {
        expect(settled.resolution.revocationList, isNull);
      }
    }
  });

  group('the projection', () {
    test('counts every company that trusted the stolen certificate, and its '
        'damage', () {
      open();
      judgeStolen(sued, Decision.trust);
      revoke();
      judgeStolen(west, Decision.trust);
      endRound();

      final view = projectedSettlement(table.game)!;
      final incident = view.incidents.single;
      expect(incident.name, 'Gestohlenes Zertifikat');
      expect(incident.deceived, 2);
      expect(incident.companyCount, 2);
      expect(incident.desk, Desk.gate);
      expect(incident.trustAfter, view.trustAfter);

      final choice = consoleSettlement(table.game)!.attacks.single;
      expect(choice.id, 'S3');
      // The one before the list was right to trust.
      expect(choice.wrong, 1);
      expect(choice.verdicts, 2);
    });

    test('leaves out who has rejected what nothing spoke against', () {
      open();
      judgeStolen(sued, Decision.reject);
      endRound();
      expect(projectedSettlement(table.game)!.incidents, isEmpty);
      expect(consoleSettlement(table.game)!.attacks, isEmpty);

      open();
      judgeStolen(sued, Decision.reject);
      revoke();
      judgeStolen(west, Decision.reject);
      endRound();
      final incident = projectedSettlement(table.game)!.incidents.single;
      expect(incident.deceived, 0);
      expect(incident.companyCount, 1);
      final choice = consoleSettlement(table.game)!.attacks.single;
      expect(choice.wrong, 0);
      expect(choice.verdicts, 1);
    });

    test('explains it with a neighbour, whose list stays as it is', () {
      open();
      revoke();
      judgeStolen(sued, Decision.trust);
      endRound();
      final lists = [
        for (final listing in table.game.directory) listing.revocationList,
      ];
      table.showNextStep();

      final attack = projectedSettlement(table.game)!.attackOfRound!;
      expect(attack.name, 'Gestohlenes Zertifikat');
      final resolution = attack.resolution;
      expect(
        resolution.explanation.single,
        matches(
          RegExp(
            r'^Dieses Zertifikat stand auf der Sperrliste von '
            r'(AlpenTrust|HanseSign|RheinCert)\. Der Schlüssel dazu war '
            r'gestohlen\.$',
          ),
        ),
      );
      expect(resolution.highlighted, {CertificateField.serialNumber});
      expect(
        resolution.revocationList!.serialNumbers,
        contains(resolution.certificate!.serialNumber),
      );
      expect(resolution.revocationList!.serialNumbers.length, greaterThan(3));
      expect([
        for (final listing in table.game.directory) listing.revocationList,
      ], lists);
      expect(projectedSettlement(table.game)!.attackOfRound, attack);
    });
  });
}

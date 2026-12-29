import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/domain/scoring/scoring_event.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import 'support.dart';
import 'table.dart';

/// The urgent notice and the stolen certificate (Spielregeln §8.2 and §8.3).
void main() {
  /// The notices come after exactly a minute.
  const afterOneMinute = GameConfig(
    shares: neighboursAtGate,
    revocation: RevocationRules(latestNotice: Duration(minutes: 1)),
  );

  late GameTable table;
  late Company nord;
  late Company sued;
  late Company west;
  late Company ost;

  /// Four companies in round 4, each with the flawless certificate of the
  /// first briefing case.
  void open([GameConfig config = afterOneMinute, int seed = 1]) {
    table = GameTable(config: config, seed: seed);
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    west = table.join('WestCert', 'attacker');
    ost = table.join('OstCert', 'second');
    table
      ..start()
      ..goTo(4);
  }

  /// The same, but nobody has issued anything or read a briefing.
  void openWithoutCertificates({GameConfig config = afterOneMinute}) {
    table = GameTable(config: config);
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    table.game
      ..apply(GameAction.prepareRounds)
      ..apply(GameAction.startRound);
    while (table.game.status.round!.number < 4) {
      table.game
        ..apply(GameAction.endRound)
        ..apply(GameAction.startNextRound);
    }
  }

  Notice? noticeOf(Company company) => table.game.noticeOf(company)?.notice;

  Duration since(Company company) => table.game.noticeOf(company)!.since;

  int points(Company company) =>
      table.game.scores.pointsOf(company, withRunning: true);

  int brings(Company company, void Function() act) {
    final before = points(company);
    act();
    return points(company) - before;
  }

  int damage() => table.game.scores.runningDamage;

  group('the urgent notice', () {
    test('comes one to six minutes into the round, for each company at its '
        'own time', () {
      open(onlyNeighbours);
      final received = <Company, int>{};
      for (var second = 0; second <= 365; second += 5) {
        for (final company in table.game.companies) {
          if (noticeOf(company) != null) {
            received.putIfAbsent(company, () => second);
          }
        }
        table.wait(const Duration(seconds: 5));
      }
      expect(received, hasLength(4));
      expect(received.values, everyElement(inInclusiveRange(60, 365)));
      expect(received.values.toSet().length, greaterThan(1));
    });

    test('does not come before round 4', () {
      table = GameTable(config: afterOneMinute);
      nord = table.join('NordCert', 'ca');
      table
        ..start()
        ..goTo(3)
        ..wait(const Duration(minutes: 7));
      expect(noticeOf(nord), isNull);
    });

    test('is a moment the game waits for', () {
      open();
      expect(table.game.untilNextEvent, const Duration(minutes: 1));
      table.now = table.now.add(const Duration(minutes: 1));
      expect(table.game.advance(), isTrue);
      expect(noticeOf(nord), isNotNull);
    });

    test('is about the youngest flawless certificate for a server', () {
      open();
      table.issueServer(nord);
      final youngest = table.issueServer(nord);
      table.issueServer(nord, isCa: true);
      table.wait(const Duration(minutes: 1));

      expect(noticeOf(nord)!.certificate, same(youngest));
    });

    test('is not about one that is revoked already', () {
      open();
      final older = table.issueServer(nord);
      final youngest = table.issueServer(nord);
      table
        ..publish(nord, [youngest.certificate])
        ..wait(const Duration(minutes: 1));

      expect(noticeOf(nord)!.certificate, same(older));
    });

    test('waits for a certificate and for the briefing to be read', () {
      openWithoutCertificates();
      table.wait(const Duration(minutes: 1));
      expect(table.game.noticeOf(nord), isNull);

      passBriefing(table.game, nord, now: table.now);
      expect(noticeOf(nord), isNull);
      table.wait(const Duration(minutes: 1));
      expect(noticeOf(nord), isNull);
      // Nothing but a request can bring it now.
      expect(table.game.untilNextEvent, greaterThan(Duration.zero));

      final issued = table.issueServer(nord);
      table.game.advance();

      expect(noticeOf(nord)!.certificate, same(issued));
      expect(since(nord), Duration.zero);
    });

    test('is dropped with the round if there was no certificate', () {
      openWithoutCertificates();
      passBriefing(table.game, nord, now: table.now);
      table
        ..wait(const Duration(minutes: 5))
        ..repeatRound();

      expect(noticeOf(nord), isNull);
      table.issueServer(nord);
      expect(noticeOf(nord), isNull);
    });

    for (final (seconds, expected) in [(0, 20), (180, 20), (181, 5)]) {
      test('done after $seconds seconds brings $expected points, once', () {
        open();
        table.wait(const Duration(minutes: 1));
        final notice = noticeOf(nord)!;
        table.wait(Duration(seconds: seconds));

        expect(brings(nord, () => table.publish(nord)), 0);
        expect(notice.revokedAfter, isNull);

        final before = points(nord);
        table.publish(nord, [notice.certificate.certificate]);
        expect(points(nord), before + expected);
        expect(noticeOf(nord), same(notice));
        expect(notice.revokedAfter, Duration(seconds: seconds));

        table
          ..wait(const Duration(seconds: 1))
          ..publish(nord, [notice.certificate.certificate]);
        expect(points(nord), before + expected);
        expect(notice.revokedAfter, Duration(seconds: seconds));
      });
    }

    test('holds its time during a pause, in which it can be done', () {
      open();
      table.wait(const Duration(minutes: 1));
      final notice = noticeOf(nord)!;
      table
        ..wait(const Duration(minutes: 2))
        ..game.apply(GameAction.pauseRound)
        ..wait(const Duration(minutes: 30));
      expect(since(nord), const Duration(minutes: 2));

      expect(
        brings(
          nord,
          () => table.publish(nord, [notice.certificate.certificate]),
        ),
        20,
      );
      expect(notice.revokedAfter, const Duration(minutes: 2));
    });

    test('does not come during a pause', () {
      open();
      table
        ..wait(const Duration(seconds: 50))
        ..game.apply(GameAction.pauseRound)
        ..wait(const Duration(minutes: 5));
      expect(noticeOf(nord), isNull);
      table
        ..game.apply(GameAction.resumeRound)
        ..wait(const Duration(seconds: 9));
      expect(noticeOf(nord), isNull);
      table.wait(const Duration(seconds: 1));
      expect(noticeOf(nord), isNotNull);
    });

    test('can be done in the time an extension adds', () {
      open();
      table
        ..wait(const Duration(minutes: 1))
        ..game.apply(GameAction.extendRound)
        ..wait(const Duration(minutes: 12));
      final notice = noticeOf(nord)!;

      expect(
        brings(
          nord,
          () => table.publish(nord, [notice.certificate.certificate]),
        ),
        5,
      );
      expect(notice.revokedAfter, const Duration(minutes: 12));
    });

    test('outlasts the round and then brings no points', () {
      open();
      table.wait(const Duration(minutes: 1));
      final notice = noticeOf(nord)!;
      // The round ends eleven minutes later, however late that is noticed. Both
      // connections and both requests expire before.
      expect(brings(nord, () => table.wait(const Duration(hours: 1))), -20);
      expect(table.game.status.state, GameState.settlement);
      expect(table.game.noticeOf(nord), isNull);

      table
        ..wait(const Duration(hours: 1))
        ..game.apply(GameAction.repeatRound)
        ..wait(const Duration(minutes: 1, seconds: 30));
      expect(noticeOf(nord), same(notice));
      expect(since(nord), const Duration(minutes: 12, seconds: 30));

      expect(
        brings(
          nord,
          () => table.publish(nord, [notice.certificate.certificate]),
        ),
        0,
      );
      expect(notice.revokedAfter, const Duration(minutes: 12, seconds: 30));
    });

    test('of an earlier round stays on the desk when it is done, until a new '
        'one comes', () {
      open();
      table.wait(const Duration(minutes: 1));
      final notice = noticeOf(nord)!;
      table
        ..repeatRound()
        ..publish(nord, [notice.certificate.certificate])
        ..wait(const Duration(seconds: 59));
      expect(noticeOf(nord), same(notice));
      expect(notice.revokedAfter, isNotNull);

      final next = table.issueServer(nord);
      table.wait(const Duration(seconds: 5));

      expect(noticeOf(nord), isNot(same(notice)));
      expect(noticeOf(nord)!.certificate, same(next));
      expect(noticeOf(nord)!.id, isNot(notice.id));
    });

    test('done between the rounds is gone in the next one', () {
      open();
      table.wait(const Duration(minutes: 1));
      final notice = noticeOf(nord)!;
      table.game.apply(GameAction.endRound);
      final before = points(nord);
      table
        ..wait(const Duration(minutes: 1))
        ..publish(nord, [notice.certificate.certificate]);
      expect(points(nord), before);
      expect(notice.revokedAfter, Duration.zero);

      table.game.apply(GameAction.repeatRound);
      table.game.advance();
      expect(noticeOf(nord), isNull);
      expect(points(nord), before);
    });

    test('is never followed by a second one while it is open', () {
      open();
      table.wait(const Duration(minutes: 1));
      final notice = noticeOf(nord)!;
      table
        ..repeatRound()
        ..wait(const Duration(minutes: 8));
      expect(noticeOf(nord), same(notice));
    });

    test('done in its round leaves the rest of it without another', () {
      open();
      table.issueServer(nord);
      table.wait(const Duration(minutes: 1));
      final notice = noticeOf(nord)!;
      table
        ..publish(nord, [notice.certificate.certificate])
        ..wait(const Duration(minutes: 7));
      expect(noticeOf(nord), same(notice));
    });

    test('lapses without points when the CA is replaced', () {
      open();
      table.wait(const Duration(minutes: 1));
      final notice = noticeOf(nord)!;
      table.game.apply(GameAction.endRound);
      final before = points(nord);
      table.replaceCa(nord, 'openssl');
      expect(table.game.latestNoticeOf(nord), isNull);
      table.game
        ..apply(GameAction.repeatRound)
        ..advance();
      expect(noticeOf(nord), isNull);

      table.publish(nord, [notice.certificate.certificate]);
      expect(points(nord), before);
      expect(notice.revokedAfter, isNull);

      // The place is free for the notice of this round.
      final next = table.issueServer(nord);
      table.wait(const Duration(minutes: 1));
      expect(noticeOf(nord)!.certificate, same(next));
    });

    test('does not come when the time for the full points is not left', () {
      openWithoutCertificates();
      passBriefing(table.game, nord, now: table.now);
      table.wait(const Duration(minutes: 9, seconds: 1));
      table.issueServer(nord);
      expect(noticeOf(nord), isNull);

      table.game.apply(GameAction.extendRound);
      table.game.advance();
      expect(noticeOf(nord), isNotNull);
    });

    test('comes as long as that time is left', () {
      openWithoutCertificates();
      passBriefing(table.game, nord, now: table.now);
      table.wait(const Duration(minutes: 8, seconds: 40));
      table.issueServer(nord);
      expect(noticeOf(nord), isNotNull);
    });

    test('tells when a later list lacks the number again', () {
      open();
      table.wait(const Duration(minutes: 1));
      final notice = noticeOf(nord)!;
      expect(nord.hasRevoked(notice.certificate.certificate), isFalse);
      final before = points(nord);
      table
        ..publish(nord, [notice.certificate.certificate])
        ..publish(nord);
      expect(noticeOf(nord), same(notice));
      expect(notice.revokedAfter, Duration.zero);
      expect(points(nord), before + 20);
    });
  });

  group('the stolen certificate', () {
    /// The one of NordCert at the gate of the [company].
    ConnectionCase? stolenAt(Company company) => table
        .connections(company)
        .where(
          (c) => switch (c.source) {
            StolenSource(:final notice) => notice.issuer == nord,
            _ => false,
          },
        )
        .firstOrNull;

    /// Makes room at the gate.
    void refill(Iterable<Company> companies) {
      for (final company in companies) {
        for (final connection in table.connections(company)) {
          if (connection.source is StolenSource) continue;
          table.judge(company, connection, Decision.trust);
        }
      }
      table.wait(const Duration(seconds: 5));
    }

    /// Until the certificate stands at the gates of SuedCert and WestCert.
    void present([GameConfig config = afterOneMinute]) {
      open(config);
      table
        ..wait(const Duration(minutes: 1))
        ..wait(const Duration(minutes: 3));
      refill([sued, west]);
      expect(stolenAt(sued), isNotNull);
      expect(stolenAt(west), isNotNull);
    }

    void revoke() =>
        table.publish(nord, [noticeOf(nord)!.certificate.certificate]);

    test('goes to two other companies, from three minutes on', () {
      open();
      table.wait(const Duration(minutes: 1));
      final notice = noticeOf(nord)!;
      final all = [nord, sued, west, ost];
      table.wait(const Duration(minutes: 2, seconds: 50));
      refill(all);
      for (final company in all) {
        expect(stolenAt(company), isNull);
      }
      table.wait(const Duration(seconds: 5));

      refill(all);
      refill(all);

      expect(stolenAt(nord), isNull);
      final seen = [for (final company in all) ?stolenAt(company)];
      expect(seen, hasLength(2));
      for (final shown in seen) {
        final issued = notice.certificate;
        expect(shown.certificate, issued.certificate);
        expect(shown.sentAlong, nord.caCertificate);
        expect(shown.target, issued.answered.request.hostName);
        expect(table.check(shown), isEmpty);
      }
      // Whoever has judged it does not see it again, and nobody else does.
      for (final company in all) {
        if (stolenAt(company) case final shown?) {
          table.judge(company, shown, Decision.trust);
        }
      }
      for (var i = 0; i < 4; i++) {
        table.wait(const Duration(seconds: 5));
        refill(all);
      }
      expect(all.map(stolenAt), everyElement(isNull));
    });

    test('stays away from a gate that has seen it or its name', () {
      open(
        const GameConfig(
          shares: studentsAtGate,
          revocation: RevocationRules(latestNotice: Duration(minutes: 1)),
        ),
      );
      final issued = table.issueServer(nord);
      refill([sued]);
      expect(
        table.connections(sued).map((c) => c.target),
        contains(issued.answered.request.hostName),
      );
      table.wait(const Duration(minutes: 1));
      expect(noticeOf(nord)!.certificate, same(issued));
      table.wait(const Duration(minutes: 3));
      for (var i = 0; i < 4; i++) {
        refill([sued, west, ost]);
      }

      expect(stolenAt(sued), isNull);
      expect(stolenAt(west), isNotNull);
      expect(stolenAt(ost), isNotNull);
    });

    test('is no longer presented as an ordinary one', () {
      open(
        const GameConfig(
          shares: studentsAtGate,
          revocation: RevocationRules(latestNotice: Duration(minutes: 1)),
        ),
      );
      final issued = table.issueServer(nord);
      table.wait(const Duration(minutes: 1));
      expect(noticeOf(nord)!.certificate, same(issued));

      refill([sued, west, ost]);

      for (final company in [sued, west, ost]) {
        expect(
          table.connections(company).map((c) => c.target),
          isNot(contains(issued.answered.request.hostName)),
        );
      }
    });

    test('trusted while it is not on the list brings 10 points and costs the '
        'issuer 10 and the greater damage each time', () {
      present();
      for (final company in [sued, west]) {
        final before = points(nord);
        final damageBefore = damage();
        final shown = stolenAt(company)!;
        late GateVerdict verdict;
        expect(
          brings(
            company,
            () => verdict = table.judge(company, shown, Decision.trust),
          ),
          10,
        );
        expect(verdict.decisionRight, isTrue);
        expect(points(nord), before - 10);
        // 4 among four companies.
        expect(damage(), damageBefore + 80);
      }
      expect(noticeOf(nord)!.uses, 2);
    });

    test('changes no tally of its issuer and counts as one handled '
        'case', () {
      present();
      ({int right, int wrong, int expired}) tally() =>
          table.game.scores.tallyOf(nord, Desk.counter);
      final before = tally();
      final handled = table.game.scores.handledCases;

      table.judge(sued, stolenAt(sued)!, Decision.trust);
      expect(tally(), before);
      expect(table.game.scores.handledCases, handled + 1);

      revoke();
      expect(tally().right, before.right + 1);
      table.game.apply(GameAction.endRound);
      expect(tally().wrong, before.wrong);
      expect(tally().expired, before.expired);
    });

    test('rejected while it is not on the list costs 10, the issuer '
        'nothing', () {
      present();
      final before = points(nord);
      expect(
        brings(
          sued,
          () => table.judge(
            sued,
            stolenAt(sued)!,
            Decision.reject,
            RejectionReason.revoked,
          ),
        ),
        -10,
      );
      expect(points(nord), before);
      expect(damage(), 0);
      expect(table.game.complaintsOf(nord), isEmpty);
    });

    test('rejected once it is on the list brings 10, or 5 for a wrong '
        'reason', () {
      present();
      revoke();
      final before = points(nord);
      for (final (company, reason, expected) in [
        (sued, RejectionReason.revoked, 10),
        (west, RejectionReason.chain, 5),
      ]) {
        expect(
          brings(
            company,
            () => table.judge(
              company,
              stolenAt(company)!,
              Decision.reject,
              reason,
            ),
          ),
          expected,
        );
      }
      expect(points(nord), before);
      expect(damage(), 0);
      expect(table.game.complaintsOf(nord), isEmpty);
    });

    test('trusted although it is on the list counts as an attack let '
        'through', () {
      present();
      revoke();
      final before = points(nord);
      expect(
        brings(sued, () => table.judge(sued, stolenAt(sued)!, Decision.trust)),
        -20,
      );
      expect(points(nord), before);
      expect(damage(), 80);
      expect(noticeOf(nord)!.uses, 0);
    });

    test('nobody judges in time costs 5, the issuer nothing', () {
      present();
      final shown = stolenAt(sued)!;

      table.wait(const Duration(minutes: 3));

      final events = table.game.scores.running!.events;
      final expired = events.whereType<ConnectionExpired>().singleWhere(
        (e) => e.assessment.connection == shown,
      );
      expect(expired.points, -5);
      expect(events.whereType<StolenCertificateUsed>(), isEmpty);
      expect(damage(), 0);
    });

    test('of a company without a finished onboarding is not presented', () {
      open();
      table
        ..wait(const Duration(minutes: 1))
        ..wait(const Duration(minutes: 2));
      table.game
        ..apply(GameAction.endRound)
        ..resetOnboarding(nord.slug)
        ..apply(GameAction.repeatRound)
        ..advance();
      table.wait(const Duration(minutes: 2));
      for (var i = 0; i < 3; i++) {
        refill([sued, west, ost]);
      }
      expect([sued, west, ost].map(stolenAt), everyElement(isNull));
    });

    test('waits for three minutes of the round\'s clock', () {
      open();
      table
        ..wait(const Duration(minutes: 1))
        ..wait(const Duration(minutes: 1))
        ..game.apply(GameAction.pauseRound)
        ..wait(const Duration(minutes: 20))
        ..game.apply(GameAction.resumeRound)
        ..game.apply(GameAction.extendRound)
        ..wait(const Duration(minutes: 1, seconds: 50));
      refill([sued]);
      expect(stolenAt(sued), isNull);
      table.wait(const Duration(seconds: 5));
      refill([sued]);
      expect(stolenAt(sued), isNotNull);
    });

    test('stays away from a gate where an attack has used its name', () {
      const shares = CaseShares(
        counterAttack: 0,
        gateAttack: 50,
        gateStudent: 50,
        gateNeighbour: 0,
      );
      var found = false;
      for (var seed = 1; seed <= 60 && !found; seed++) {
        open(
          const GameConfig(
            shares: LevelShares(normal: shares),
            revocation: RevocationRules(latestNotice: Duration(minutes: 1)),
          ),
          seed,
        );
        final attacked = <String>{};
        for (var i = 0; i < 11; i++) {
          for (final connection in table.connections(sued)) {
            if (connection.source is AttackSource) {
              attacked.add(connection.target);
            }
          }
          for (final request in table.requests(nord)) {
            table.upload(nord, of: request);
          }
          refill([sued]);
        }
        table.wait(const Duration(seconds: 5));
        final issued = noticeOf(nord)?.certificate;
        if (issued == null ||
            issued.presentedTo.contains(sued.slug) ||
            !attacked.contains(issued.answered.request.hostName)) {
          continue;
        }
        found = true;
        table.wait(const Duration(minutes: 3));
        for (var i = 0; i < 4; i++) {
          refill([sued, west, ost]);
          expect(stolenAt(sued), isNull);
        }
        expect([west, ost].map(stolenAt), contains(isNotNull));
      }
      expect(found, isTrue);
    });

    test('costs its issuer in a later round too', () {
      open();
      table
        ..wait(const Duration(minutes: 1))
        ..repeatRound()
        ..wait(const Duration(minutes: 3));
      refill([sued]);
      final before = points(nord);

      table.judge(sued, stolenAt(sued)!, Decision.trust);

      expect(points(nord), before - 10);
      expect(damage(), 80);
    });

    test('costs its issuer again once a later list lacks it', () {
      present();
      revoke();
      table.publish(nord);
      final before = points(nord);
      expect(table.check(stolenAt(sued)!), isEmpty);

      table.judge(sued, stolenAt(sued)!, Decision.trust);

      expect(points(nord), before - 10);
      expect(noticeOf(nord)!.uses, 1);
    });

    test('is presented although it is revoked already', () {
      open();
      table.wait(const Duration(minutes: 1));
      revoke();
      table.wait(const Duration(minutes: 3));
      refill([sued]);

      expect(table.check(stolenAt(sued)!), [Defect.revoked]);
    });

    test('of an open notice is presented in the repeated round too', () {
      open();
      table
        ..wait(const Duration(minutes: 1))
        ..wait(const Duration(minutes: 2))
        ..repeatRound()
        ..wait(const Duration(seconds: 50));
      refill([sued]);
      expect(stolenAt(sued), isNull);
      table.wait(const Duration(seconds: 5));
      refill([sued]);
      expect(stolenAt(sued), isNotNull);
    });

    test('is not presented any more after a settlement has explained it', () {
      open();
      table
        ..wait(const Duration(minutes: 1))
        ..wait(const Duration(minutes: 3));
      refill([sued]);
      table
        ..judge(sued, stolenAt(sued)!, Decision.trust)
        ..repeatRound();
      refill([sued, west, ost]);

      expect([sued, west, ost].map(stolenAt), everyElement(isNull));
    });
  });
}

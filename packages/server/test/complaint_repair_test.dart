import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import 'support.dart';
import 'table.dart';

/// A complaint demands from round 4 on that the old certificate is revoked too
/// (Spielregeln §6.3).
void main() {
  late GameTable table;
  late Company nord;
  late Company sued;
  late Company west;
  late IssuedCertificate old;

  int points() => table.game.scores.pointsOf(nord, withRunning: true);

  List<Complaint> complaints() => table.game.complaintsOf(nord);

  /// SuedCert has rejected a certificate of NordCert with a CA right.
  void open({int round = 4, String? signingKey}) {
    table = GameTable(config: onlyStudents);
    nord = table.join('NordCert', 'ca');
    sued = table.join('SuedCert', 'customer');
    west = table.join('WestCert', 'attacker');
    table
      ..start()
      ..goTo(round);
    old = table.issueServer(nord, isCa: true, signingKey: signingKey);
    ConnectionCase? shown;
    while (shown == null) {
      for (final connection in table.connections(sued)) {
        if (connection.source case StudentSource(:final certificate)
            when certificate == old) {
          shown = connection;
        } else {
          table.judge(sued, connection, Decision.trust);
        }
      }
      if (shown == null) table.wait(const Duration(seconds: 5));
    }
    table.judge(sued, shown, Decision.reject, RejectionReason.caRight);
    expect(complaints(), hasLength(1));
  }

  void replace({bool isCa = false}) => table.upload(
    nord,
    of: old.answered,
    caseId: complaints().single.id,
    isCa: isCa,
  );

  bool? revoked() => table.game.complaintRevoked(nord, complaints().single);

  bool replaced() => complaints().single.replacement != null;

  test('is done with the replacement before the list', () {
    open();
    final before = points();

    replace();
    expect(replaced(), isTrue);
    expect(complaints().single.retry!.defects, isEmpty);
    expect(points(), before);
    expect(old.complaint, ComplaintState.open);
    expect(revoked(), isFalse);

    table.publish(nord, [old.certificate]);
    expect(complaints(), isEmpty);
    expect(old.complaint, ComplaintState.resolved);
    expect(points(), before + 10);
  });

  test('is done with the list before the replacement', () {
    open();
    final before = points();

    table.publish(nord, [old.certificate]);
    expect(replaced(), isFalse);
    expect(points(), before);

    replace();
    expect(complaints(), isEmpty);
    expect(points(), before + 10);
  });

  test('is not done with another number on the list', () {
    open();
    replace();
    table.publish(nord, [nord.caCertificate!]);
    expect(replaced(), isTrue);
  });

  test('is not done with a faulty replacement', () {
    open();
    table.publish(nord, [old.certificate]);
    replace(isCa: true);
    expect(replaced(), isFalse);
    expect(complaints().single.retry!.defects, [Defect.caRight]);
  });

  test('is not done if the list holds the replacement too', () {
    open();
    replace();
    final replacement = complaints().single.replacement!;
    table.publish(nord, [old.certificate, replacement.certificate]);
    expect(replaced(), isFalse);
    expect(complaints().single.retry!.defects, [Defect.revoked]);

    final before = points();
    table.publish(nord, [old.certificate]);
    expect(complaints(), isEmpty);
    expect(points(), before + 10);
  });

  test('puts the replacement into circulation only when it is done', () {
    open();
    replace();
    final certificate = complaints().single.replacement!.certificate;
    bool presented() {
      for (var i = 0; i < 6; i++) {
        for (final connection in table.connections(west)) {
          if (connection.certificate == certificate) return true;
          table.judge(west, connection, Decision.trust);
        }
        table.wait(const Duration(seconds: 5));
      }
      return false;
    }

    expect(presented(), isFalse);
    table.publish(nord, [old.certificate]);
    expect(presented(), isTrue);
  });

  test('is done during a pause by the list', () {
    open();
    replace();
    final before = points();
    table.game.apply(GameAction.pauseRound);
    table.publish(nord, [old.certificate]);
    expect(complaints(), isEmpty);
    expect(points(), before + 10);
  });

  test('is done in the next round by a list between the rounds', () {
    open();
    replace();
    table.game.apply(GameAction.endRound);
    final before = points();
    table.publish(nord, [old.certificate]);
    expect(complaints(), hasLength(1));
    expect(points(), before);

    table.game.apply(GameAction.repeatRound);
    expect(complaints(), isEmpty);
    expect(points(), before + 10);
  });

  test('needs only a new replacement if the CA is replaced meanwhile', () {
    open();
    replace();
    expect(revoked(), isFalse);
    table.game.apply(GameAction.endRound);
    table.replaceCa(nord, 'openssl');
    table.game
      ..apply(GameAction.repeatRound)
      ..advance();
    expect(replaced(), isFalse);
    expect(revoked(), isNull);

    replace();
    expect(complaints(), isEmpty);
  });

  test('about a certificate of another CA needs no list', () {
    open(signingKey: 'openssl');
    expect(revoked(), isNull);
    final before = points();
    replace();
    expect(complaints(), isEmpty);
    expect(points(), before + 10);
  });

  test('keeps the flawless replacement when a faulty one follows', () {
    open();
    replace();
    replace(isCa: true);
    expect(replaced(), isTrue);
    expect(complaints().single.retry!.defects, [Defect.caRight]);

    table.publish(nord, [old.certificate]);
    expect(complaints(), isEmpty);
    expect(
      table.issued(nord).last.certificate.extensions.basicConstraints!.isCa,
      isFalse,
    );
  });

  test('from round 3 needs the list once it is round 4', () {
    open(round: 3);
    table.nextRound();
    replace();
    expect(replaced(), isTrue);
    table.publish(nord, [old.certificate]);
    expect(complaints(), isEmpty);
  });

  test('waiting only for the list it rests in an earlier round', () {
    open();
    replace();
    final before = points();
    table.game
      ..apply(GameAction.endRound)
      ..apply(GameAction.startNextRound, round: 3)
      ..advance();
    passBriefing(table.game, nord, now: table.now);

    expect(old.complaint, ComplaintState.open);
    expect(points(), before);
    expect(complaints(), isEmpty);
    expect(
      () => table.upload(
        nord,
        of: old.answered,
        caseId: nord.counter.complaints.single.id,
      ),
      throwsA(isA<Refusal>()),
    );
    expect(points(), before);

    table.game
      ..apply(GameAction.endRound)
      ..apply(GameAction.startNextRound, round: 4)
      ..advance();
    expect(replaced(), isTrue);
    expect(revoked(), isFalse);
    expect(complaints().single.defects, [Defect.caRight]);
    table.publish(nord, [old.certificate]);
    expect(old.complaint, ComplaintState.resolved);
    expect(points(), before + 10);
  });

  test('without effective defects it is not closed in an earlier round', () {
    open(round: 3);
    replace(isCa: true);
    expect(replaced(), isFalse);
    table.game
      ..apply(GameAction.endRound)
      ..apply(GameAction.startNextRound, round: 1)
      ..advance();

    expect(old.complaint, ComplaintState.open);
    expect(complaints(), isEmpty);
  });

  test('counts as no verdict of its own', () {
    open(round: 3);
    final before = table.game.scores.tallyOf(nord, Desk.counter);
    replace();
    expect(old.complaint, ComplaintState.resolved);
    expect(table.game.scores.tallyOf(nord, Desk.counter), before);
  });

  test('needs no list in round 3', () {
    open(round: 3);
    final before = points();
    replace();
    expect(complaints(), isEmpty);
    expect(points(), before + 10);
  });
}

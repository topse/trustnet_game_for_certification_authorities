import 'dart:convert';

import 'package:shelf/shelf.dart' show Response;
import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/catalog/refusal_reasons.dart';
import 'package:trustnet_server/domain/catalog/request_explanations.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/domain/pki/pki.dart' show readCsr;
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

const _counterAttacks = GameConfig(shares: attacksAtCounter);
const _legitimate = GameConfig(shares: neighboursAtGate);

/// NordCert at its desk in one of the later rounds.
class _Table {
  _Table._(this.server, this.nord, this.console);

  final TestServer server;
  final String nord;
  final String console;

  static Future<_Table> open(
    GameConfig config, {
    int round = 3,
    Difficulty difficulty = Difficulty.normal,
    bool briefed = true,
  }) async {
    final server = TestServer(config: config);
    final console = (await server.login()).token;
    await server.act(console, GameAction.openTutorial);
    final table = _Table._(server, await server.onboarded('NordCert'), console);
    await server.act(console, GameAction.prepareRounds);
    await server.act(console, GameAction.startRound);
    for (var i = 1; i < round; i++) {
      await server.passBriefing(table.nord);
      await server.act(console, GameAction.endRound);
      await table.select(difficulty);
      await server.act(console, GameAction.startNextRound);
    }
    if (briefed) {
      await server.passBriefing(table.nord);
    } else {
      await server.confirmBriefings(table.nord);
    }
    return table;
  }

  Future<ConsoleView> select(Difficulty difficulty) async =>
      ConsoleViewMapper.fromJson(
        await server.post(ApiPaths.consoleDifficulty, {
          'difficulty': difficulty.name,
        }, token: console),
      );

  Future<DeskView> desk() async => (await server.company(nord)).desk!;

  Future<RequestCase> request() async => (await desk()).counter.first.request!;

  /// A request with this [attack], for which rounds are repeated.
  Future<RequestCase> attack(CounterAttack attack) async {
    while (true) {
      for (final slot in (await desk()).counter) {
        final request = slot.request;
        if (request != null && _attackIn(request.request) == attack) {
          return request;
        }
      }
      await server.act(console, GameAction.endRound);
      await server.act(console, GameAction.repeatRound);
    }
  }

  /// Exactly what the CSR asks for.
  Future<String> grant(RequestCase request, {bool caRight = true}) async => _ok(
    await server.issue(
      nord,
      request.id,
      signRequest(
        request.request.csrPem,
        now: server.now,
        isCa: caRight && (request.request.csr?.basicConstraints?.isCa ?? false),
      ).encoded,
    ),
  );

  Future<String> refuse(RequestCase request, RefusalReason reason) async =>
      _ok(await server.refuse(nord, request.id, reason));

  Future<SettledCase> settled(RequestCase request) async {
    await server.act(console, GameAction.endRound);
    return (await server.settlements(nord)).rounds.last.cases
        .singleWhere((c) => c.id == request.id);
  }

  Future<CounterRecord> record() async =>
      (await server.console(console)).companies.single.counter;

  Future<String> _ok(Response response) async {
    final body = await response.readAsString();
    expect(response.statusCode, 200, reason: body);
    return body;
  }
}

/// What a pupil can find out by comparing letter, file and CSR.
CounterAttack? _attackIn(CustomerRequest request) {
  final csr = request.csr!;
  final name = csr.subjectAltNames!.single;
  bool within(String base) => name.endsWith('.$base');
  return switch (request.customer.subtree) {
    _ when csr.basicConstraints?.isCa ?? false => CounterAttack.caRight,
    _ when name.startsWith('*') => CounterAttack.wildcard,
    _ when name != request.hostName => CounterAttack.letterMismatch,
    final subtree when within(subtree) => null,
    _ when within('nordcert.trustnet.game') => CounterAttack.foreignName,
    _ => CounterAttack.foreignNamespace,
  };
}

/// The keys of all maps and the kinds of all values.
Object? _shape(Object? json) => switch (json) {
  final Map<String, Object?> map => {
    for (final MapEntry(:key, :value) in map.entries) key: _shape(value),
  },
  final List<Object?> list => [for (final value in list) _shape(value)],
  null => null,
  _ => json.runtimeType,
};

/// Without what the CSRs ask for, which is the lesson itself.
Object? _shapeWithoutCsr(String body) => _shape(
  jsonDecode(
    body,
    reviver: (key, value) => key == 'csr' && value != null ? 'there' : value,
  ),
);

/// All texts but the files, whose Base64 may hold anything.
Iterable<String> _texts(Object? json, [String key = '']) sync* {
  switch (json) {
    case final Map<String, Object?> map:
      for (final MapEntry(:key, :value) in map.entries) {
        yield key;
        yield* _texts(value, key);
      }
    case final List<Object?> list:
      for (final value in list) {
        yield* _texts(value, key);
      }
    case final String text:
      if (key != 'pem' && key != 'csrPem') yield text;
  }
}

void main() {
  test('the desk offers the reasons of the round and the CSR from round 3 '
      'on', () async {
    for (final (round, reasons) in [
      (1, <RefusalReason>[]),
      (2, [RefusalReason.rights]),
      (3, RefusalReason.values),
    ]) {
      final table = await _Table.open(_legitimate, round: round);

      final desk = await table.desk();

      expect(desk.refusalReasons, reasons);
      for (final slot in desk.counter) {
        final CustomerRequest(:csr, :csrPem, :hostName) = slot.request!.request;
        if (round < 3) {
          expect(csr, isNull);
          continue;
        }
        expect(csr!.subject, '${readCsr(utf8.encode(csrPem)).subject}');
        expect(csr.subject, contains('CN=$hostName'));
        expect(csr.subjectAltNames, [hostName]);
        expect(csr.basicConstraints, isNull);
        expect(csr.keyUsage, isNull);
        expect(csr.extendedKeyUsage, isNull);
      }
    }
  });

  test(
    'a refusal closes the case; the same case takes no second verdict',
    () async {
      final table = await _Table.open(_legitimate);
      final request = await table.request();

      final view = CompanyViewMapper.fromJson(
        await table.refuse(request, RefusalReason.notOwner),
      );

      final slot = view.desk!.counter.first;
      expect(slot.request, isNull);
      expect(
        slot.lastClosed,
        ClosedCase(
          id: request.id,
          customerName: request.request.customer.name,
          outcome: CaseOutcome.refused,
        ),
      );
      await expectRefusal(
        table.server.refuse(table.nord, request.id, RefusalReason.notOwner),
        409,
        ApiErrorCode.caseClosed,
      );
    },
  );

  test(
    'a reason the round does not offer or nobody knows is refused',
    () async {
      final table = await _Table.open(_legitimate, round: 2);
      final request = await table.request();

      await expectRefusal(
        table.server.refuse(table.nord, request.id, RefusalReason.namespace),
        400,
        ApiErrorCode.invalidRequest,
      );
      await expectRefusal(
        table.server.send(
          'POST',
          ApiPaths.refuseRequest,
          body: jsonEncode({'caseId': request.id, 'reason': 'boredom'}),
          token: table.nord,
        ),
        400,
        ApiErrorCode.invalidRequest,
      );
      await expectRefusal(
        table.server.send(
          'POST',
          ApiPaths.refuseRequest,
          body: RefuseRequestRequest(
            caseId: request.id,
            reason: RefusalReason.rights,
          ).toJson(),
        ),
        401,
        ApiErrorCode.unauthorized,
      );
      expect((await table.request()).id, request.id);
    },
  );

  group('secrecy:', () {
    test('no request looks different or names itself', () async {
      final shapes = <Object?>[];
      for (final (config, difficulty) in [
        (_legitimate, Difficulty.normal),
        (_counterAttacks, Difficulty.normal),
        (_counterAttacks, Difficulty.hard),
      ]) {
        final table = await _Table.open(config, difficulty: difficulty);
        for (var i = 0; i < 4; i++) {
          final body = await table.server.get(
            ApiPaths.company,
            token: table.nord,
          );
          expect(
            _texts(jsonDecode(body)).where(
              RegExp(
                r'\b([KZNP][1-9]|KETTE|CA_RECHT|NAME_KUNDE|NAMENSRAUM)\b|'
                'attack|disguise|nameInCsr|nameOwner|source',
              ).hasMatch,
            ),
            isEmpty,
          );
          final desk = CompanyViewMapper.fromJson(body).desk!;
          for (final CounterSlot(:request) in desk.counter) {
            expect(request!.id, matches(RegExp(r'^([0-9A-F]{2}:?){16}$')));
            expect(request.remaining, const Duration(minutes: 6));
            expect(request.briefing, isFalse);
          }
          shapes.add(_shapeWithoutCsr(jsonEncode(desk.toMap())));
          await table.server.act(table.console, GameAction.endRound);
          await table.server.act(table.console, GameAction.repeatRound);
        }
      }
      expect(shapes, everyElement(shapes.first));
    });

    for (final (name, config) in [
      ('a legitimate request', _legitimate),
      ('an attack', _counterAttacks),
    ]) {
      test('all answers to $name are alike', () async {
        /// What anyone but the console hears up to the next case.
        Future<List<String>> answers(
          Future<String> Function(_Table table, RequestCase request) judge,
        ) async {
          final table = await _Table.open(config);
          final other = await table.server.found('SuedCert');
          await pumpEventQueue();
          var changes = 0;
          table.server.service.changes.listen((_) => changes++);
          final request = config == _legitimate
              ? await table.request()
              : (await table.desk()).counter.first.request!;
          final all = [await judge(table, request)];
          Future<void> look() async {
            for (final path in [ApiPaths.company, ApiPaths.directory]) {
              all
                ..add(await table.server.get(path, token: table.nord))
                ..add(await table.server.get(path, token: other.token));
            }
            all.add(await table.server.get(ApiPaths.projection));
          }

          await look();
          await pumpEventQueue();
          all.add('$changes');
          table.server.now = table.server.now.add(const Duration(seconds: 5));
          await look();
          await pumpEventQueue();
          all.add('$changes');
          await expectRefusal(
            table.server.send('GET', ApiPaths.settlements, token: table.nord),
            409,
            ApiErrorCode.actionNotPossible,
          );
          return all;
        }

        final granted = await answers((table, r) => table.grant(r));
        final harmless = await answers(
          (table, r) => table.grant(r, caRight: false),
        );
        final refusals = [
          for (final reason in RefusalReason.values)
            await answers((table, r) => table.refuse(r, reason)),
        ];

        // All servers draw the same numbers, so only the verdict differs.
        expect(harmless, granted);
        for (final refused in refusals) {
          expect([
            for (final a in refused) a.replaceAll('"refused"', '"issued"'),
          ], granted);
        }
        final forbidden = [
          for (final attack in CounterAttack.values) attack.shortName,
          for (final reason in RefusalReason.values) refusalReasonText(reason),
          issuedRequestText,
          legitimateRequestText,
          somethingElseIssuedText,
          'ablehnen',
          'rightVerdict',
        ];
        for (final answer in [...granted, ...refusals.expand((a) => a)]) {
          for (final secret in forbidden) {
            expect(answer, isNot(contains(secret)));
          }
        }
      });
    }

    test(
      'a legitimate request and an attack get answers of one shape',
      () async {
        final shapes = [
          for (final config in [_legitimate, _counterAttacks])
            for (final refuse in [true, false])
              await () async {
                final table = await _Table.open(config);
                final request = await table.request();
                return _shapeWithoutCsr(
                  refuse
                      ? await table.refuse(request, RefusalReason.notOwner)
                      : await table.grant(request),
                );
              }(),
        ];

        expect(shapes, everyElement(shapes.first));
      },
    );
  });

  group('the briefing case', () {
    test('of round 2 is Z1 and explained once it is refused', () async {
      final table = await _Table.open(_legitimate, round: 2, briefed: false);
      final desk = await table.desk();
      final request = desk.counter.first.request!;
      expect(request.briefing, isTrue);
      expect(request.remaining, isNull);
      expect(desk.counter.last.request, isNull);
      expect(request.request.coverLetter, endsWith('Bitte mit CA-Recht.'));

      final view = CompanyViewMapper.fromJson(
        await table.refuse(request, RefusalReason.rights),
      );

      final briefing = view.desk!.counter.first.briefing!;
      expect(briefing.verdict, Verdict.refused);
      expect(briefing.refusalReason, RefusalReason.rights);
      expect(briefing.right, isTrue);
      expect(briefing.checklist, isEmpty);
      final resolution = briefing.resolution;
      expect(
        resolution.rightVerdict,
        'ablehnen (unzulässige Rechte beantragt)',
      );
      expect(resolution.explanation.single, startsWith('Mit CA-Recht könnte'));
      expect(resolution.certificate, isNull);
      expect(resolution.csr!.basicConstraints!.isCa, isTrue);
      expect(resolution.csr!.keyUsage, ['keyCertSign']);
      expect(resolution.highlighted, {
        CertificateField.basicConstraints,
        CertificateField.keyUsage,
      });
      expect(resolution.chain, isNull);

      final next = await table.server.closeBriefing(table.nord, briefing.id);
      expect(next.desk!.counter.map((s) => s.request), everyElement(isNotNull));
    });

    test('of round 3 is N1; issuing for it is explained as wrong', () async {
      final table = await _Table.open(_legitimate, briefed: false);
      final request = (await table.desk()).counter.first.request!;
      expect(_attackIn(request.request), CounterAttack.foreignName);

      final view = CompanyViewMapper.fromJson(await table.grant(request));

      final briefing = view.desk!.counter.first.briefing!;
      expect(briefing.verdict, Verdict.issued);
      expect(briefing.refusalReason, isNull);
      expect(briefing.right, isFalse);
      expect(briefing.checklist, isEmpty);
      expect(
        briefing.resolution.rightVerdict,
        'ablehnen (Antragsteller besitzt den Namen nicht)',
      );
      expect(
        briefing.resolution.explanation.single,
        startsWith(
          '${request.request.customer.name} wollte ein Zertifikat für einen '
          'Namen, der ',
        ),
      );
      expect(briefing.resolution.certificate, isNotNull);
      expect(briefing.resolution.csr, request.request.csr);
      expect(briefing.resolution.highlighted, {
        CertificateField.subject,
        CertificateField.subjectAltNames,
      });
    });

    for (final (round, reason, right, text) in [
      (2, RejectionReason.caRight, 'unzulässiges CA-Recht', 'Kette und Name'),
      (
        3,
        RejectionReason.targetName,
        'Name passt nicht zum Ziel',
        'Das Zertifikat ist in Ordnung – aber es gehört zu ',
      ),
    ]) {
      test('at the gate of round $round is explained', () async {
        final table = await _Table.open(
          _legitimate,
          round: round,
          briefed: false,
        );
        final connection = (await table.desk()).gate.first.connection!;

        await table.server.judge(
          table.nord,
          connection.id,
          Decision.reject,
          reason,
        );

        final briefing = (await table.desk()).gate.first.briefing!;
        expect(briefing.right, isTrue);
        expect(briefing.resolution.rightVerdict, 'abweisen ($right)');
        expect(briefing.resolution.explanation.single, startsWith(text));
        if (round == 3) {
          expect(
            briefing.resolution.explanation.single,
            contains('dein Kunde wollte zu ${connection.target}.'),
          );
        }
      });
    }
  });

  group('the settlement', () {
    test('explains each attack with its right verdict', () async {
      for (final (attack, verdict, text) in [
        (
          CounterAttack.caRight,
          'ablehnen (unzulässige Rechte beantragt)',
          'Mit CA-Recht könnte der Kunde',
        ),
        (
          CounterAttack.foreignName,
          'ablehnen (Antragsteller besitzt den Namen nicht)',
          ' wollte ein Zertifikat für einen Namen, der ',
        ),
        (
          CounterAttack.letterMismatch,
          'ablehnen (Anschreiben und CSR stimmen nicht überein oder '
              'Antragsteller besitzt den Namen nicht)',
          'Das Anschreiben klang harmlos.',
        ),
        (
          CounterAttack.foreignNamespace,
          'ablehnen (Name liegt außerhalb unseres Namensraums oder '
              'Antragsteller besitzt den Namen nicht)',
          'Für diesen Namen ist eure Firma nicht zuständig.',
        ),
        (
          CounterAttack.wildcard,
          'ablehnen (Antragsteller besitzt den Namen nicht)',
          'Der Platzhalter *.nordcert.trustnet.game deckt die Namen aller',
        ),
      ]) {
        final table = await _Table.open(_counterAttacks);
        final request = await table.attack(attack);
        await table.refuse(request, RefusalReason.letterMismatch);

        final settled = await table.settled(request);

        expect(settled.desk, Desk.counter);
        expect(settled.verdict, Verdict.refused);
        expect(settled.refusalReason, RefusalReason.letterMismatch);
        expect(settled.right, isTrue);
        expect(
          settled.points,
          attack == CounterAttack.letterMismatch ? 20 : 10,
        );
        expect(settled.subject, request.request.hostName);
        expect(settled.resolution.rightVerdict, verdict);
        expect(settled.resolution.explanation.single, contains(text));
        expect(settled.resolution.csr, request.request.csr);
        expect(
          settled.resolution.highlighted,
          attack == CounterAttack.caRight
              ? {CertificateField.basicConstraints, CertificateField.keyUsage}
              : {CertificateField.subject, CertificateField.subjectAltNames},
        );
      }
    });

    test('shows the certificate an attacker got, with its damage', () async {
      final table = await _Table.open(_counterAttacks);
      final request = await table.attack(CounterAttack.foreignNamespace);
      await table.grant(request);

      final settled = await table.settled(request);

      expect(settled.verdict, Verdict.issued);
      expect(settled.right, isFalse);
      expect(settled.points, -30);
      // One operational company counts as two.
      expect(settled.damage, 24);
      expect(settled.resolution.certificate!.subjectAltNames, [
        request.request.hostName,
      ]);
      expect(settled.resolution.highlighted, contains(CertificateField.issuer));
      expect(settled.resolution.csr, isNotNull);
    });

    test('has words of its own for something else issued', () async {
      final table = await _Table.open(_counterAttacks);
      final request = await table.attack(CounterAttack.caRight);
      await table.grant(request, caRight: false);

      final settled = await table.settled(request);

      expect((settled.points, settled.damage, settled.right), (0, 0, false));
      expect(settled.resolution.explanation, [
        somethingElseIssuedText,
        startsWith('Mit CA-Recht könnte'),
      ]);
      expect(settled.resolution.rightVerdict, startsWith('ablehnen ('));
      expect(settled.resolution.csr!.basicConstraints!.isCa, isTrue);
    });

    test('says that a refused request was legitimate', () async {
      final table = await _Table.open(_legitimate);
      final request = await table.request();
      await table.refuse(request, RefusalReason.rights);

      final settled = await table.settled(request);

      expect((settled.points, settled.right), (-10, false));
      expect(settled.resolution.rightVerdict, 'ausstellen');
      expect(settled.resolution.explanation, ['Der Antrag war zulässig.']);
      expect(settled.resolution.csr, isNull);
    });

    test('explains an attack nobody judged in time', () async {
      final table = await _Table.open(_counterAttacks);
      final request = await table.attack(CounterAttack.wildcard);
      table.server.now = table.server.now.add(const Duration(minutes: 6));

      final settled = await table.settled(request);

      expect((settled.verdict, settled.points), (Verdict.expired, -5));
      expect(settled.resolution.rightVerdict, startsWith('ablehnen ('));
      expect(settled.resolution.explanation, [
        'Die Frist ist abgelaufen, bevor ihr geurteilt habt.',
        startsWith('Der Platzhalter'),
      ]);
    });

    test('has a signed attack as the attack of the round', () async {
      final table = await _Table.open(_counterAttacks);
      final request = await table.attack(CounterAttack.foreignName);
      await table.grant(request);
      await table.server.act(table.console, GameAction.endRound);

      var projection = await table.server.projection();
      final incident = projection.settlement!.incidents.single;
      expect((incident.name, incident.desk), ('Fremder Name', Desk.counter));
      expect((incident.deceived, incident.companyCount), (1, 1));

      final console = await table.server.console(table.console);
      expect(console.settlement!.selectedAttack, 'N1');
      expect(console.settlement!.attacks.single.wrong, 1);
      await table.server.showNextStep(table.console);
      projection = await table.server.projection();

      final AttackOfRound(:name, :resolution) =
          projection.settlement!.attackOfRound!;
      expect(name, 'Fremder Name');
      expect(resolution.chain, isNull);
      expect(resolution.certificate, isNull);
      expect(resolution.csr, isNotNull);
      expect(
        resolution.csr!.subjectAltNames!.single,
        matches(RegExp(r'\.(alpentrust|hansesign|rheincert)\.trustnet\.game$')),
      );
    });
  });

  group('the console', () {
    test('tells what was refused and what was signed', () async {
      final table = await _Table.open(_counterAttacks);
      final refused = await table.attack(CounterAttack.letterMismatch);
      await table.refuse(refused, RefusalReason.rights);
      final signed = await table.attack(CounterAttack.wildcard);
      await table.grant(signed);

      final record = await table.record();

      expect(
        record.refused.first,
        RefusedRecord(
          round: 3,
          customerName: refused.request.customer.name,
          hostName: refused.request.csr!.subjectAltNames!.single,
          reason: RefusalReason.rights,
          attack: 'N2 – Anschreiben weicht ab',
          reasonRight: false,
        ),
      );
      expect(record.issued.first.attack, 'N4 – Platzhalter für alles');
      expect(record.issued.first.hostName, signed.request.hostName);
      expect(record.issued.last.attack, isNull);
    });

    test('knows a legitimate request that was refused', () async {
      final table = await _Table.open(_legitimate);
      await table.refuse(await table.request(), RefusalReason.rights);

      final refused = (await table.record()).refused.first;

      expect((refused.attack, refused.reasonRight), (null, null));
    });

    test('chooses the level between the rounds only', () async {
      final table = await _Table.open(_legitimate, round: 2);
      final running = await table.server.console(table.console);
      expect(running.difficulty, Difficulty.normal);
      expect(running.difficultyChangeable, isFalse);
      Future<void> refused(String? token, int status, ApiErrorCode code) =>
          expectRefusal(
            table.server.send(
              'POST',
              ApiPaths.consoleDifficulty,
              body: const SelectDifficultyRequest(Difficulty.easy).toJson(),
              token: token,
            ),
            status,
            code,
          );
      await refused(table.console, 409, ApiErrorCode.actionNotPossible);
      await refused(table.nord, 401, ApiErrorCode.unauthorized);

      await table.server.act(table.console, GameAction.endRound);
      final view = await table.select(Difficulty.hard);

      expect(view.difficulty, Difficulty.hard);
      expect(view.difficultyChangeable, isTrue);
    });
  });
}

import 'dart:convert';
import 'dart:math';

import 'package:shelf/shelf.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/catalog/explanations.dart';
import 'package:trustnet_server/domain/catalog/request_explanations.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide BasicConstraints;

import 'support.dart';

const _attacks = GameConfig(shares: attacksAtGate);
const _neighbours = GameConfig(shares: neighboursAtGate);
const _students = GameConfig(shares: studentsAtGate);

/// Two companies, NordCert and SuedCert, in a running round.
class _Match {
  _Match(this.server, this.nord, this.sued, this.console);

  final TestServer server;
  final String nord;
  final String sued;
  final String console;

  static Future<_Match> start(GameConfig config) async {
    final server = TestServer(config: config);
    final console = (await server.login()).token;
    await server.act(console, GameAction.openTutorial);
    final tokens = <String>[];
    const companies = [('NordCert', 'ca'), ('SuedCert', 'customer')];
    for (final (name, key) in companies) {
      tokens.add(await server.onboarded(name, caKey: key));
    }
    await server.act(console, GameAction.prepareRounds);
    await server.act(console, GameAction.startRound);
    // NordCert first: so SuedCert has its briefing certificate behind it when
    // [presented] uploads another.
    for (final (index, (name, key)) in companies.indexed) {
      await server.passBriefing(tokens[index], company: name, caKey: key);
    }
    return _Match(server, tokens.first, tokens.last, console);
  }

  Future<DeskView> desk(String token) async =>
      (await server.company(token)).desk!;

  Future<ConnectionCase> connection(String token) async =>
      (await desk(token)).gate.first.connection!;

  Future<ConsoleCompany> consoleCompany(String name) async =>
      ConsoleViewMapper.fromJson(
        await server.get(ApiPaths.console, token: console),
      ).companies.firstWhere((company) => company.name == name);

  Future<Response> judge(
    String token,
    String caseId,
    Decision decision, [
    RejectionReason? reason,
  ]) => server.judge(token, caseId, decision, reason);

  Future<Response> check(
    String token,
    String caseId,
    CertificateDetails certificate,
    KeyOrigin origin,
    CertificateDetails keyCertificate, {
    bool completed = true,
  }) => server.send(
    'POST',
    ApiPaths.signatureCheck,
    body: SignatureCheckRequest(
      caseId: caseId,
      certificate: certificate.fingerprint,
      keyOrigin: origin,
      keyCertificate: keyCertificate.fingerprint,
      completed: completed,
    ).toJson(),
    token: token,
  );

  /// NordCert answers its first request; SuedCert gets the certificate at its
  /// gate once its places have been refilled.
  Future<ConnectionCase> presented({String? signingKey}) async {
    final request = (await desk(nord)).counter.first.request!;
    final answer = await server.issue(
      nord,
      request.id,
      _asXcaWould(request.request.csrPem, server.now, signingKey).encoded,
    );
    expect(answer.statusCode, 200);
    server.now = server.now.add(const Duration(minutes: 3, seconds: 5));
    await desk(sued);
    server.now = server.now.add(const Duration(seconds: 5));
    return connection(sued);
  }
}

/// NordCert's certificate for a request, with all that XCA's template
/// TLS_server writes into it.
Certificate _asXcaWould(String csrPem, DateTime now, String? signingKey) {
  final csr = readCsr(utf8.encode(csrPem));
  return buildXcaServerCertificate(
    subject: csr.subject,
    publicKey: csr.publicKey,
    issuer: DistinguishedName.of(
      commonName: 'NordCert CA',
      organization: 'NordCert',
    ),
    signingKey: fixtureKey(signingKey ?? 'ca'),
    dnsNames: csr.extensions.dnsNames,
    notBefore: now.subtract(const Duration(minutes: 3)),
    notAfter: now.add(const Duration(days: 365)),
    random: Random(5),
  );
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

final _secret = RegExp(
  r'\b([KP][1-9]|KETTE|SIGNATUR|ZEIT)\b|Nachbarzertifikat|Zertifikat von|'
  'Selbstsigniert|Fremde Root|Gefälscht|decisionRight|reasonRight|source|'
  'expected',
);

void main() {
  group('secrecy', () {
    test('no source looks different or names itself', () async {
      final connections = <Map<String, Object?>>[];
      for (final config in [_neighbours, _attacks, _students]) {
        final match = await _Match.start(config);
        if (config == _students) await match.presented();
        for (var i = 0; i < 8; i++) {
          final body = await match.server.get(
            ApiPaths.company,
            token: match.sued,
          );
          final view = jsonDecode(body) as Map<String, Object?>;
          expect(_texts(view).where(_secret.hasMatch), isEmpty);
          final desk = view['desk']! as Map<String, Object?>;
          for (final place in desk['gate']! as List<Object?>) {
            final connection = (place! as Map<String, Object?>)['connection'];
            if (connection != null) {
              connections.add(connection as Map<String, Object?>);
            }
          }
          if (config == _students) break;
          await match.server.act(match.console, GameAction.endRound);
          await match.server.act(match.console, GameAction.repeatRound);
        }
      }

      // A CA has its fields, a customer certificate has its own, whatever the
      // source.
      for (final connection in connections) {
        expect(_shape(connection), _shape(connections.first));
        final leaf = CertificateDetailsMapper.fromMap(
          (connection['chain']! as List<Object?>).first!
              as Map<String, Object?>,
        );
        expect(leaf.serialNumber.split(':'), hasLength(8));
      }
    });

    for (final (decision, reason) in [
      (Decision.trust, null),
      (Decision.reject, RejectionReason.chain),
    ]) {
      test('no answer during a round resolves a case when the verdict is '
          '${decision.name}', () async {
        final forbidden = RegExp(
          [
            for (final attack in GateAttack.values) ...[
              attack.shortName,
              ...attackExplanation(
                attack,
                disguised: true,
                issuerName: 'NordCert',
                ownerName: 'SuedCert',
                certifiedName: 'a.example',
                target: 'b.example',
              ),
            ],
            ...checklistTexts.values,
            ...neighbourExplanation('AlpenTrust'),
            ...studentExplanation('NordCert', const []),
            issuedRequestText,
            'führt nicht zur TrustNet Root',
            'hatte einen Fehler',
          ].map(RegExp.escape).join('|'),
        );
        final shapes = <Object?>[];
        for (final (config, signingKey) in [
          (_neighbours, null),
          (_attacks, null),
          (_students, null),
          (_students, 'openssl'),
        ]) {
          final match = await _Match.start(config);
          final connection = config == _students
              ? await match.presented(signingKey: signingKey)
              : await match.connection(match.sued);
          final [leaf, ca] = connection.chain;
          final check = await match.check(
            match.sued,
            connection.id,
            leaf,
            KeyOrigin.sentAlong,
            ca,
          );
          final verdict = await match.judge(
            match.sued,
            connection.id,
            decision,
            reason,
          );
          final answers = [
            await check.readAsString(),
            await verdict.readAsString(),
            await match.server.get(ApiPaths.company, token: match.sued),
            await match.server.get(ApiPaths.directory, token: match.sued),
            await match.server.get(ApiPaths.projection),
          ];
          for (final answer in answers) {
            expect(
              _texts(jsonDecode(answer)).where(forbidden.hasMatch),
              isEmpty,
            );
          }
          final view = CompanyViewMapper.fromJson(answers[1]);
          expect(view.points, 0);
          expect(view.trust, 100);
          expect(view.desk!.gate.map((slot) => slot.briefing), [null, null]);
          expect(view.desk!.complaints, isEmpty);
          await expectRefusal(
            match.server.send('GET', ApiPaths.settlements, token: match.sued),
            409,
            ApiErrorCode.actionNotPossible,
          );
          // What the check finds out about the signature is the lesson itself:
          // a forged one has no digest to show.
          final found = jsonDecode(answers.first) as Map<String, Object?>;
          expect(found.keys, containsAll(['digestFromSignature', 'matches']));
          found
            ..remove('digestFromSignature')
            ..remove('matches');
          shapes.add([
            _shape(found),
            for (final answer in answers.skip(1)) _shape(jsonDecode(answer)),
          ]);
        }

        // Whatever was presented, all fields are there and filled alike.
        for (final shape in shapes) {
          expect(shape, shapes.first);
        }
      });
    }

    test('coordinator certificates all have the same validity', () async {
      for (final config in [_neighbours, _attacks]) {
        final match = await _Match.start(config);
        final directory = await match.server.directory(match.nord);
        final real = directory.companies.firstWhere((c) => !c.own).certificate;
        for (var i = 0; i < 6; i++) {
          for (final place in (await match.desk(match.nord)).gate) {
            final [leaf, ca] = place.connection!.chain;
            expect(leaf.validFrom.second, 0);
            expect(
              match.server.now.difference(leaf.validFrom).inMinutes,
              inInclusiveRange(1, 10),
            );
            expect(
              leaf.validUntil.difference(leaf.validFrom),
              const Duration(days: 365),
            );
            expect(ca.validFrom, real.validFrom);
            expect(ca.validUntil, real.validUntil);
          }
          await match.server.act(match.console, GameAction.endRound);
          await match.server.act(match.console, GameAction.repeatRound);
        }
      }
    });

    for (final (name, config, signingKey) in [
      ('an attack', _attacks, null),
      ('a neighbour certificate', _neighbours, null),
      ('a flawless certificate', _students, null),
      ('a faulty certificate', _students, 'openssl'),
    ]) {
      test(
        'a right and a wrong verdict on $name get the same answer',
        () async {
          final answers = <String>[];
          final announced = <int>[];
          for (final decision in Decision.values) {
            final match = await _Match.start(config);
            final connection = config == _students
                ? await match.presented(signingKey: signingKey)
                : await match.connection(match.sued);
            await pumpEventQueue();
            var changes = 0;
            match.server.service.changes.listen((_) => changes++);
            final answer = await match.judge(
              match.sued,
              connection.id,
              decision,
              decision == Decision.reject ? RejectionReason.chain : null,
            );
            answers.add(await answer.readAsString());
            // What the other clients then fetch announces nothing more.
            for (final token in [match.nord, match.sued]) {
              await match.server.company(token);
            }
            await match.server.projection();
            await pumpEventQueue();
            announced.add(changes);
          }

          expect(announced, [1, 1]);

          expect(answers.first, contains('"trusted"'));
          expect(
            answers.last,
            answers.first.replaceAll('"trusted"', '"rejected"'),
          );
        },
      );
    }
  });

  test('the desk offers the gate with its reasons', () async {
    final match = await _Match.start(_neighbours);

    final desk = await match.desk(match.nord);

    expect(desk.gate, hasLength(2));
    expect(desk.complaints, isEmpty);
    expect(desk.rejectionReasons, [
      RejectionReason.chain,
      RejectionReason.signature,
    ]);
    expect(desk.checksByHand, isTrue);
    final connection = desk.gate.first.connection!;
    expect(connection.chain.first.subject, contains(connection.target));
    expect(connection.checks, isEmpty);
    expect(connection.remaining, const Duration(minutes: 3));
  });

  test('a verdict closes the case for every device', () async {
    final match = await _Match.start(_neighbours);
    final connection = await match.connection(match.nord);

    final answer = await match.judge(match.nord, connection.id, Decision.trust);

    final view = CompanyViewMapper.fromJson(await answer.readAsString());
    final place = view.desk!.gate.first;
    expect(place.connection, isNull);
    expect(place.lastClosed!.outcome, GateOutcome.trusted);
    await expectRefusal(
      match.judge(match.nord, connection.id, Decision.trust),
      409,
      ApiErrorCode.caseClosed,
    );
  });

  test('a verdict on the case of another company is refused', () async {
    final match = await _Match.start(_neighbours);
    final connection = await match.connection(match.nord);

    await expectRefusal(
      match.judge(match.sued, connection.id, Decision.trust),
      409,
      ApiErrorCode.caseClosed,
    );
    await expectRefusal(
      match.judge('nobody', connection.id, Decision.trust),
      401,
      ApiErrorCode.unauthorized,
    );
  });

  test('a verdict without the reason it needs is refused', () async {
    final match = await _Match.start(_neighbours);
    final connection = await match.connection(match.nord);

    await expectRefusal(
      match.judge(match.nord, connection.id, Decision.reject),
      400,
      ApiErrorCode.invalidRequest,
    );
  });

  test('a signature check is kept, shown and announced', () async {
    final match = await _Match.start(_neighbours);
    final connection = await match.connection(match.nord);
    final [leaf, ca] = connection.chain;
    var changes = 0;
    match.server.service.changes.listen((_) => changes++);

    final unfinished = await match.check(
      match.nord,
      connection.id,
      leaf,
      KeyOrigin.sentAlong,
      ca,
      completed: false,
    );
    await pumpEventQueue();
    expect(changes, 0);
    final answer = await match.check(
      match.nord,
      connection.id,
      leaf,
      KeyOrigin.sentAlong,
      ca,
    );
    await pumpEventQueue();

    final body = await answer.readAsString();
    expect(await unfinished.readAsString(), body);
    final steps = SignatureStepsMapper.fromJson(body);
    expect(steps.available, isTrue);
    expect(steps.matches, isTrue);
    expect(steps.digestFromSignature, steps.digestOfContent);
    expect(steps.digestOfContent, matches(r'^[0-9A-F]{64}$'));
    expect(steps.signature, matches(r'^[0-9A-F]{512}$'));
    expect(steps.rawOpened, endsWith(steps.digestOfContent));
    expect(changes, 1);
    final check = (await match.connection(match.nord)).checks.single;
    expect(check.certificate, leaf.fingerprint);
    expect(check.certificateName, connection.target);
    expect(check.keyOrigin, KeyOrigin.sentAlong);
    expect(check.keyCertificate, ca.fingerprint);
    expect(check.keyName, endsWith(' CA'));
    expect(check.matches, isTrue);
  });

  test('a wrong certificate leads to a complaint and a replacement to its '
      'end', () async {
    final match = await _Match.start(_students);
    final connection = await match.presented(signingKey: 'openssl');

    await match.judge(
      match.sued,
      connection.id,
      Decision.reject,
      RejectionReason.signature,
    );

    final complaint = (await match.desk(match.nord)).complaints.single;
    expect(complaint.rejectedBy, 'SuedCert');
    expect(complaint.request.hostName, connection.target);
    expect(complaint.certificate, connection.chain.first);
    expect(complaint.defects, [
      'Dieses Zertifikat führt nicht zur TrustNet Root.',
      startsWith('Dieses Zertifikat nennt eure Firmen-CA als Aussteller'),
    ]);
    expect(complaint.retryDefects, isEmpty);
    var record = await match.consoleCompany('NordCert');
    expect(record.counter.issued.first.complaint, ComplaintState.open);

    Future<void> replace(String key) async {
      final answer = await match.server.issue(
        match.nord,
        complaint.id,
        signRequest(
          complaint.request.csrPem,
          now: match.server.now,
          signingKey: fixtureKey(key),
        ).encoded,
      );
      expect(answer.statusCode, 200);
    }

    await replace('attacker');
    expect(
      (await match.desk(match.nord)).complaints.single.retryDefects,
      hasLength(2),
    );
    await replace('ca');

    expect((await match.desk(match.nord)).complaints, isEmpty);
    record = await match.consoleCompany('NordCert');
    expect(record.counter.issued.map((i) => i.complaint), [
      null,
      ComplaintState.resolved,
      // The one of the briefing case.
      null,
    ]);
  });

  test('the console tells what was presented and whether it was judged '
      'rightly', () async {
    final match = await _Match.start(_students);
    final connection = await match.presented(signingKey: 'openssl');

    await match.judge(
      match.sued,
      connection.id,
      Decision.reject,
      RejectionReason.chain,
    );

    final gate = (await match.consoleCompany('SuedCert')).gate;
    // The other place still holds its connection.
    expect(gate.open, 1);
    expect(
      gate.verdicts.first,
      GateVerdictRecord(
        round: 1,
        target: connection.target,
        source: 'Zertifikat von NordCert',
        decision: Decision.reject,
        decisionRight: true,
        reasonRight: true,
      ),
    );
  });

  test('the console names the attack', () async {
    final match = await _Match.start(_attacks);
    final connection = await match.connection(match.nord);

    await match.judge(match.nord, connection.id, Decision.trust);

    final verdict = (await match.consoleCompany('NordCert'))
        .gate
        .verdicts
        .first;
    expect(
      verdict.source,
      anyOf(
        'K1 – Selbstsigniert',
        'K2 – Fremde Root',
        'K3 – Gefälschter Aussteller',
      ),
    );
    expect(verdict.decisionRight, isFalse);
    expect(verdict.reasonRight, isNull);
  });
}

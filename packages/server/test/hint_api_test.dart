import 'package:shelf/shelf.dart' show Response;
import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/domain/pki/pki.dart' show readCsr;
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

const _attacks = GameConfig(
  shares: LevelShares(normal: _allAttacks),
  revocation: RevocationRules(latestNotice: Duration(minutes: 1)),
);
const _allAttacks = CaseShares(
  counterAttack: 100,
  gateAttack: 100,
  gateStudent: 0,
  gateNeighbour: 0,
);
const _legitimate = GameConfig(
  shares: neighboursAtGate,
  revocation: RevocationRules(latestNotice: Duration(minutes: 1)),
);

/// The hints on a case (Spielregeln §6.4, Katalog §7).
void main() {
  late TestServer server;
  late String console;
  late String nord;

  Future<void> open({GameConfig config = _legitimate, int round = 1}) async {
    server = TestServer(config: config);
    console = (await server.login()).token;
    await server.act(console, GameAction.openTutorial);
    nord = await server.onboarded('NordCert');
    await server.act(console, GameAction.prepareRounds);
    await server.act(console, GameAction.startRound);
    if (round > 1) {
      await server.act(console, GameAction.endRound);
      await server.act(console, GameAction.startNextRound, round: round);
    }
    await server.passBriefing(nord);
  }

  Future<DeskView> desk() async => (await server.company(nord)).desk!;
  Future<RequestCase> request() async => (await desk()).counter.first.request!;
  Future<ConnectionCase> connection() async =>
      (await desk()).gate.first.connection!;
  Future<int> points() async => (await server.company(nord)).points;

  Future<Response> buy(String caseId, int level, {String? token}) =>
      server.send(
        'POST',
        ApiPaths.buyHint,
        body: BuyHintRequest(caseId: caseId, level: level).toJson(),
        token: token ?? nord,
      );

  Future<Hints> hintsOn(String caseId) async {
    final view = await desk();
    if (view.notice case final notice? when notice.id == caseId) {
      return notice.hints!;
    }
    return [
      for (final slot in view.counter)
        if (slot.request case final open? when open.id == caseId) open.hints!,
      for (final slot in view.gate)
        if (slot.connection case final open? when open.id == caseId)
          open.hints!,
    ].single;
  }

  /// Buys all three.
  Future<List<String>> allOn(String caseId) async {
    for (final level in [1, 2, 3]) {
      expect((await buy(caseId, level)).statusCode, 200);
    }
    return (await hintsOn(caseId)).texts;
  }

  test('the levels come one after the other and are paid at once', () async {
    await open();
    final id = (await request()).id;
    expect(await hintsOn(id), const Hints(texts: [], nextPrice: 2));

    for (final (level, price, total) in [
      (1, 4, -2),
      (2, 8, -6),
      (3, null, -14),
    ]) {
      await expectRefusal(
        buy(id, level + 1),
        409,
        ApiErrorCode.actionNotPossible,
      );
      expect((await buy(id, level)).statusCode, 200);

      final hints = await hintsOn(id);
      expect(hints.texts, hasLength(level));
      expect(hints.nextPrice, price);
      expect(await points(), total);
      // A second device asks for the same one.
      await expectRefusal(buy(id, level), 409, ApiErrorCode.actionNotPossible);
    }
    await expectRefusal(buy(id, 4), 409, ApiErrorCode.actionNotPossible);
    expect(await points(), -14);
    // Each case has its own.
    expect((await hintsOn((await connection()).id)).texts, isEmpty);
  });

  test('nobody buys a hint without a case, a round or a token', () async {
    await open();
    final id = (await request()).id;
    await expectRefusal(buy('AA', 1), 409, ApiErrorCode.caseClosed);
    await expectRefusal(
      buy(id, 1, token: 'falsch'),
      401,
      ApiErrorCode.unauthorized,
    );
    final sued = await server.onboarded('SuedCert', caKey: 'customer');
    await expectRefusal(buy(id, 1, token: sued), 409, ApiErrorCode.caseClosed);

    await server.act(console, GameAction.pauseRound);
    await expectRefusal(buy(id, 1), 409, ApiErrorCode.actionNotPossible);
    await server.act(console, GameAction.resumeRound);
    await server.act(console, GameAction.endRound);
    await expectRefusal(buy(id, 1), 409, ApiErrorCode.caseClosed);
    expect(await points(), 0);
  });

  test('a briefing case has none', () async {
    await open();
    await server.act(console, GameAction.endRound);
    await server.act(console, GameAction.startNextRound);
    await server.confirmBriefings(nord);

    expect((await request()).hints, isNull);
    expect((await connection()).hints, isNull);
    for (final id in [(await request()).id, (await connection()).id]) {
      await expectRefusal(buy(id, 1), 409, ApiErrorCode.actionNotPossible);
    }
  });

  test('they vanish with the case but stay in the score', () async {
    await open();
    final open_ = await connection();
    await buy(open_.id, 1);
    await server.judge(nord, open_.id, Decision.trust);
    server.now = server.now.add(const Duration(seconds: 5));

    expect((await connection()).hints!.texts, isEmpty);
    expect(await points(), -2);
    final company = (await server.console(console)).companies.single;
    expect(company.hints, 1);
    // The verdict counts, the hint does not.
    expect(company.gateTally.right, 1);
    expect((await server.projection()).handledCases, 1);

    await server.act(console, GameAction.endRound);
    final settled = (await server.settlements(nord)).rounds.single;
    expect(settled.hints, const BoughtHints(count: 1, points: -2));
    expect(settled.points, 8);
    expect(
      settled.cases,
      isNot(contains(predicate<SettledCase>((c) => c.points == -2))),
    );

    await server.act(console, GameAction.startNextRound);
    expect((await server.console(console)).companies.single.hints, 0);
    await server.act(console, GameAction.endRound);
    expect((await server.settlements(nord)).rounds.last.hints, isNull);
  });

  test('round 1 leads through XCA and to the issuer', () async {
    await open();

    expect(await allOn((await request()).id), [
      'Womit muss ein Kundenzertifikat signiert sein, damit andere ihm '
          'vertrauen?',
      'Importiere den CSR in XCA und signiere ihn. Achte darauf, welches '
          'Zertifikat du als Signierer wählst.',
      'In XCA: Reiter „Zertifikatsanträge“ → „Import“ → CSR wählen. '
          'Rechtsklick → „Unterschreiben“. Zum Unterschreiben eure Firmen-CA '
          'auswählen, Vorlage „[default] TLS_server“, „Alles übernehmen“. '
          'Danach im Reiter „Zertifikate“ Rechtsklick → „Export“ → PEM und '
          'hier hochladen.',
    ]);
    final presented = await connection();
    final issuer = presented.chain.first.issuer;
    expect(
      (await allOn(presented.id)).last,
      allOf(
        startsWith('Als Aussteller steht „'),
        contains(RegExp('CN=([^,„“]+)').firstMatch(issuer)![1]!),
        endsWith('Mitgeschickte Zertifikate beweisen allein nichts.'),
      ),
    );
  });

  test('round 3 compares the names of the case', () async {
    await open(round: 3);
    final open_ = await request();
    final csr = readCsr(open_.request.csrPem.codeUnits);

    expect(
      (await allOn(open_.id)).last,
      'Der CSR lautet auf „${csr.subject.commonName}“. Die Akte nennt '
      '„${open_.request.customer.subtree}“. Liegt der Name darunter? Stimmt er '
      'mit dem Anschreiben überein? Liegt er im Namensraum eurer Firma '
      '(„nordcert.trustnet.game“)? Nur wenn alle drei Antworten Ja lauten: '
      'ausstellen.',
    );
    final presented = await connection();
    final entry = (await server.directory(nord)).companies.singleWhere(
      (company) => company.certificate.subject == presented.chain.first.issuer,
    );
    expect(
      (await allOn(presented.id)).last,
      'Ziel: „${presented.target}“. Namen im Zertifikat: '
      '„${presented.chain.first.subjectAltNames!.single}“. Sind sie gleich? '
      'Aussteller: „${entry.name} CA“, laut Verzeichnis zuständig für '
      '„${entry.namespace}“. Liegt der Name darin?',
    );
  });

  test('round 3 says so if the directory does not list the issuer', () async {
    await open(config: _attacks, round: 3);
    final listed = {
      for (final company in (await server.directory(nord)).companies)
        company.certificate.subject,
    };
    ConnectionCase? stranger;
    for (var i = 0; stranger == null && i < 200; i++) {
      stranger = (await desk()).gate
          .map((slot) => slot.connection)
          .nonNulls
          .where((open) => !listed.contains(open.chain.first.issuer))
          .firstOrNull;
      if (stranger == null) {
        server.now = server.now.add(const Duration(seconds: 3));
      }
    }

    expect(
      (await allOn(stranger!.id)).last,
      allOf(
        startsWith('Ziel: „${stranger.target}“. Namen im Zertifikat: '),
        contains(RegExp('Aussteller: „[^“]+“. Er steht nicht im Verzeichnis')),
        endsWith('– für welchen Namen dürfte er dann ausstellen?'),
        isNot(contains('zuständig')),
      ),
    );
  });

  test('round 4 explains revoking with the notice only', () async {
    await open(round: 4);
    final open_ = await request();
    expect(
      (await allOn(open_.id)).first,
      'Wem gehört der Name, der im CSR steht?',
    );
    final presented = await connection();
    expect(
      (await allOn(presented.id)).last,
      allOf(
        contains('„${presented.chain.first.serialNumber}“'),
        endsWith('Steht die Nummer in der Liste, ist das Zertifikat gesperrt.'),
      ),
    );

    // The notice needs a certificate in circulation.
    while ((await desk()).notice == null) {
      final next = (await desk()).counter
          .map((slot) => slot.request)
          .nonNulls
          .firstOrNull;
      if (next != null) {
        await server.issue(
          nord,
          next.id,
          signRequest(next.request.csrPem, now: server.now).encoded,
        );
      }
      server.now = server.now.add(const Duration(seconds: 15));
    }
    final notice = (await desk()).notice!;
    expect(notice.hints, const Hints(texts: [], nextPrice: 2));
    expect(await allOn(notice.id), [
      'Was muss geschehen, damit andere Firmen von einer Sperrung erfahren?',
      'Widerrufen in XCA allein genügt nicht. Die Sperrliste muss neu erzeugt '
          'und hier veröffentlicht werden.',
      'In XCA: Reiter „Zertifikate“, Rechtsklick auf das Zertifikat → '
          '„Sperren“. Dann Rechtsklick auf eure Firmen-CA → „CA“ → „CRL '
          'erstellen“. Reiter „Sperrlisten“ → Rechtsklick → „Export“. Die '
          'Datei unter „Sperrliste veröffentlichen“ hochladen.',
    ]);
  });

  for (final round in [1, 2, 3, 4]) {
    test(
      'those of round $round do not tell an attack from a legitimate case',
      () async {
        /// The texts without what the case itself shows.
        Future<Set<String>> forms(GameConfig config) async {
          await open(config: config, round: round);
          final view = await desk();
          return {
            for (final id in [
              view.counter.first.request!.id,
              view.gate.first.connection!.id,
            ])
              for (final text in await allOn(id))
                text
                    .replaceAll(
                      RegExp('„[^“]*[.:][^“ ]+“|„[^“]* CA“|„[^“]*Root“'),
                      '…',
                    )
                    // Whether it lists the issuer shows in the directory.
                    .replaceFirst(
                      RegExp(
                        ', laut Verzeichnis zuständig für ….*|'
                        r'\. Er steht nicht im Verzeichnis.*',
                      ),
                      ' (Verzeichnis)',
                    ),
          };
        }

        expect(await forms(_attacks), await forms(_legitimate));
      },
    );
  }
}

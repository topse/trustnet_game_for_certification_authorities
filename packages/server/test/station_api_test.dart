import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart' hide ConnectionCase;
import 'package:trustnet_shared/trustnet_shared.dart';

import 'practice_chain.dart';
import 'support.dart';

/// The answers of Tutorial.md, by their questions: first the right one, then
/// the wrong ones with their explanations.
const _signing = <String, List<(String, String?)>>{
  'Welcher Schlüssel steht im Inhalt dieses Zertifikats?': [
    ('der öffentliche Schlüssel der Sub-CA', null),
    (
      'der private Schlüssel der Sub-CA',
      'Der private Schlüssel verlässt seinen Besitzer nie. Er stand auch nicht im Antrag.',
    ),
    (
      'der öffentliche Schlüssel der Root',
      'Die Root steht im Zertifikat nur mit ihrem Namen, als Aussteller. Ein Zertifikat bestätigt den Schlüssel des Inhabers.',
    ),
  ],
  'Mit welchem Schlüssel?': [
    ('mit dem privaten Schlüssel der Root', null),
    (
      'mit dem öffentlichen Schlüssel der Root',
      'Den kennt jeder. Eine Signatur, die jeder erzeugen könnte, beweist nichts.',
    ),
    (
      'mit dem privaten Schlüssel der Sub-CA',
      'Dann hätte die Sub-CA sich selbst bestätigt. Bestätigen soll die Root – und die besitzt diesen Schlüssel gar nicht.',
    ),
    (
      'mit dem öffentlichen Schlüssel der Sub-CA',
      'Der steht im Inhalt und ist für jeden lesbar. Damit könnte jeder signieren.',
    ),
  ],
  'Wer kann diese Signatur prüfen?': [
    ('jeder, der das Zertifikat der Root hat', null),
    (
      'nur die Root',
      'Zum Prüfen genügt der öffentliche Schlüssel, und der steht im Zertifikat der Root.',
    ),
    (
      'nur die Sub-CA',
      'Die Sub-CA ist der Inhaber. Prüfen kann jeder mit dem öffentlichen Schlüssel des Ausstellers.',
    ),
  ],
};

const _verifying = <String, List<(String, String?)>>{
  'Mit wessen öffentlichem Schlüssel öffnest du die Signatur?': [
    ('Sub-CA', null),
    (
      'Root',
      'Die Root hat die Sub-CA signiert, nicht dieses Zertifikat. Wer signiert hat, steht im Feld Aussteller.',
    ),
    (
      'das Server-Zertifikat selbst',
      'Das ist der Schlüssel des Inhabers. Die Signatur stammt vom Aussteller.',
    ),
  ],
  'Was braucht der Angreifer, damit das veränderte Zertifikat wieder als echt durchgeht?':
      [
        ('den privaten Schlüssel der Sub-CA', null),
        (
          'den öffentlichen Schlüssel der Sub-CA',
          'Den hat er längst, er steht im Zertifikat der Sub-CA. Damit kann man Signaturen nur öffnen, nicht erzeugen.',
        ),
        (
          'den privaten Schlüssel des Servers',
          'Damit könnte er sich als dieser Server ausgeben. Ein Zertifikat ändern kann er damit nicht.',
        ),
      ],
  'Öffne ihre Signatur.': [
    ('Root', null),
    ('Sub-CA selbst', 'Die Sub-CA hat sich nicht selbst signiert.'),
    (
      'Server-Zertifikat',
      'Das Server-Zertifikat steht unter der Sub-CA, nicht über ihr.',
    ),
  ],
  'Die Root hat sich selbst signiert, und die Signatur passt. Warum vertraust du ihr?':
      [
        (
          'weil ich sie als Vertrauensanker festgelegt habe – nicht wegen der Signatur',
          null,
        ),
        (
          'weil die Signatur passt',
          'Sich selbst signieren kann jeder. In Runde 1 legt man dir solche Zertifikate vor.',
        ),
        (
          'weil sie am Anfang der Kette steht',
          'Am Anfang einer Kette kann jede beliebige selbstsignierte Root stehen.',
        ),
      ],
  'Zertifikate sind öffentlich. Ein Angreifer kopiert dein Server-Zertifikat und legt es vor. Kann er sich damit als dein Server ausgeben?':
      [
        (
          'nein – beim Verbindungsaufbau muss die Gegenseite beweisen, dass sie den privaten Schlüssel zum Zertifikat besitzt, und den hat er nicht',
          null,
        ),
        (
          'ja, das Zertifikat ist ja echt',
          'Echt ist es. Aber es bestätigt nur, welcher öffentliche Schlüssel zu dem Namen gehört. Ausweisen kann sich nur, wer den privaten Schlüssel dazu hat.',
        ),
        (
          'ja, solange es nicht gesperrt ist',
          'Sperren muss man erst, wenn der private Schlüssel gestohlen wurde. Das Zertifikat allein nützt einem Dieb nichts. Darum geht es in Runde 4.',
        ),
      ],
};

const _answers = {..._signing, ..._verifying};

/// How the texts change with the sample chain.
String _inSample(String text) => text
    .replaceAll('des Servers', 'von www.beispiel.test')
    .replaceAll(
      'kopiert dein Server-Zertifikat',
      'kopiert das Zertifikat von www.beispiel.test',
    )
    .replaceAll('als dein Server', 'als dieser Server')
    .replaceAll(RegExp('([Dd]as )?Server-Zertifikat'), 'www.beispiel.test')
    .replaceAll('Sub-CA', 'Beispiel-CA')
    .replaceAll(
      RegExp(r'(?<=der |Die |die |^)Root(?! stehen)'),
      'Beispiel-Root',
    );

const _missingIntroduction =
    'Dir fehlt noch ein eigenes Zertifikat aus den Schritten davor. Die '
    'Station benutzt deshalb eine Beispielkette.';

void main() {
  late TestServer server;
  late String token;
  late String console;
  late PracticeChain chain;

  Future<void> open([GameConfig config = const GameConfig()]) async {
    server = TestServer(config: config);
    chain = PracticeChain(server.now);
    token = (await server.found('NordCert')).token;
    console = (await server.login()).token;
    await server.act(console, GameAction.openTutorial);
  }

  setUp(open);

  Future<Response> send(
    Station station, {
    required int stage,
    StationAction? action,
    int? answer,
  }) => server.send(
    'POST',
    ApiPaths.station,
    body: StationRequest(
      station: station,
      stage: stage,
      action: action,
      answer: answer,
    ).toJson(),
    token: token,
  );

  Future<StationView> view(Station station) async =>
      (await server.company(token)).tutorial!.stations[station.index];

  Future<StationRun> runAfter(Future<Response> answer, Station station) async {
    final response = await answer;
    final body = await response.readAsString();
    expect(response.statusCode, 200, reason: body);
    return CompanyViewMapper.fromJson(body)
        .tutorial!
        .stations[station.index]
        .run!;
  }

  Future<StationRun> act(Station station, StationAction action) async =>
      runAfter(
        send(
          station,
          stage: (await view(station)).run?.stage ?? 0,
          action: action,
        ),
        station,
      );

  Future<StationRun> answer(Station station, String text) async {
    final run = (await view(station)).run!;
    final position = run.choice!.answers.indexOf(text);
    expect(position, isNonNegative, reason: '$text in ${run.choice!.answers}');
    return runAfter(send(station, stage: run.stage, answer: position), station);
  }

  String rightAnswer(StationRun run) {
    for (final MapEntry(:key, :value) in _answers.entries) {
      for (final sample in [false, true]) {
        String text(String s) => sample ? _inSample(s) : s;
        if (text(key) == run.choice!.question &&
            run.choice!.answers.contains(text(value.first.$1))) {
          return text(value.first.$1);
        }
      }
    }
    fail('unknown question: ${run.choice!.question}');
  }

  /// Goes on from where the [run] stands, everything right.
  Future<StationRun> finish(Station station, StationRun run) async {
    const handles = [
      StationAction.computeDigest,
      StationAction.openSignature,
      StationAction.next,
      StationAction.tamper,
    ];
    for (var clicks = 0; !run.finished; clicks++) {
      expect(clicks, lessThan(40));
      if (run.choice != null && run.choice!.right == null) {
        run = await answer(station, rightAnswer(run));
      } else {
        run = await act(
          station,
          handles.firstWhere(run.possibleActions.contains),
        );
      }
    }
    return run;
  }

  Future<StationRun> complete(Station station) async =>
      finish(station, await act(station, StationAction.start));

  Future<TutorialResult> submit(TutorialStep step, [List<int>? file]) async =>
      TutorialResultMapper.fromJson(
        await server.post(ApiPaths.tutorial, {
          'step': step.name,
          'content': file == null ? null : base64.encode(file),
        }, token: token),
      );

  /// The company makes this chain up to the server certificate.
  Future<void> practise({
    List<int>? root,
    List<int>? subCa,
    List<int>? serverCertificate,
  }) async {
    for (final (step, file) in [
      (TutorialStep.database, null),
      (TutorialStep.keyPair, chain.publicKey().info),
      (TutorialStep.practiceRoot, root ?? chain.root().encoded),
      (TutorialStep.subCaRequest, chain.request().encoded),
      (TutorialStep.subCa, subCa ?? chain.subCa().encoded),
      (
        TutorialStep.serverCertificate,
        serverCertificate ?? chain.server().encoded,
      ),
    ]) {
      expect((await submit(step, file)).faults, isEmpty, reason: step.name);
    }
  }

  Future<void> practiseWithOpenssl() => practise(
    root: fixture('root.pem'),
    subCa: fixture('ca.pem'),
    serverCertificate: fixture('leaf_sha256.pem'),
  );

  Future<int> points() async => (await server.company(token)).points;

  test('the tutorial is shown while it is open', () async {
    final tutorial = (await server.company(token)).tutorial!;
    expect(tutorial.passed, isEmpty);
    expect(tutorial.stations, const [
      StationView(station: Station.sign, completed: false),
      StationView(station: Station.verify, completed: false),
    ]);

    await server.act(console, GameAction.prepareRounds);
    expect((await server.company(token)).tutorial, isNotNull);
    await server.act(console, GameAction.startRound);
    expect((await server.company(token)).tutorial, isNull);
    await server.act(console, GameAction.endRound);
    expect((await server.company(token)).tutorial, isNotNull);
    await server.act(console, GameAction.endGame);
    expect((await server.company(token)).tutorial, isNull);
  });

  test('a step is answered with the result and the new view', () async {
    await submit(TutorialStep.database);

    final rejected = await submit(TutorialStep.keyPair, utf8.encode('Hallo'));
    expect(rejected.faults, [TutorialFault.notAPublicKey]);
    expect(rejected.view.tutorial!.passed, [TutorialStep.database]);

    final accepted = await submit(
      TutorialStep.keyPair,
      utf8.encode(chain.publicKey().toPem()),
    );
    expect(accepted.faults, isEmpty);
    expect(accepted.view.tutorial!.passed, [
      TutorialStep.database,
      TutorialStep.keyPair,
    ]);
    await expectRefusal(
      server.send(
        'POST',
        ApiPaths.tutorial,
        body: jsonEncode({
          'step': 'practiceRoot',
          'content': base64.encode(fixture('key_ca.pem')),
        }),
        token: token,
      ),
      400,
      ApiErrorCode.containsPrivateKey,
    );
    for (final body in [
      '{"step":"practiceRoot","content":"%"}',
      '{"step":"unbekannt"}',
      '[]',
    ]) {
      await expectRefusal(
        server.send('POST', ApiPaths.tutorial, body: body, token: token),
        400,
        ApiErrorCode.invalidRequest,
      );
    }
  });

  test('projection and console show the progress', () async {
    await submit(TutorialStep.database);
    await complete(Station.sign);

    expect((await server.projection()).companies.single.tutorialPassed, 2);
    final company = (await server.console(console)).companies.single;
    expect(company.tutorialPassed, 2);
    expect(company.tutorialStep, TutorialStep.keyPair);
  });

  test('both interfaces need a company', () async {
    for (final (path, body) in [
      (ApiPaths.tutorial, '{"step":"database"}'),
      (ApiPaths.station, '{"station":"sign","stage":0,"action":"start"}'),
    ]) {
      await expectRefusal(
        server.send('POST', path, body: body),
        401,
        ApiErrorCode.unauthorized,
      );
    }
  });

  test('station A shows how the own sub-CA certificate was made', () async {
    await practiseWithOpenssl();
    const sign = Station.sign;

    var run = await act(sign, StationAction.start);
    expect(run.stage, 0);
    expect((run.step, run.stepCount), (0, 5));
    expect(
      run.introduction,
      'In Schritt 0.5 hast du in XCA auf ‚OK‘ geklickt, und aus einem Antrag '
      'wurde ein Zertifikat. Hier siehst du an deinem eigenen Zertifikat, '
      'was XCA dabei getan hat.',
    );
    expect(run.certificate.subject, 'CN=NordCert CA, O=NordCert');
    expect(
      run.instruction,
      'Die Root stellt den Inhalt des Zertifikats zusammen.',
    );
    expect(run.contentOrigin, isTrue);
    expect(run.signatureShown, isFalse);
    expect(run.signature, isNull);
    expect(run.choice, isNull);
    expect(run.possibleActions, [StationAction.start, StationAction.next]);

    run = await act(sign, StationAction.next);
    expect((run.stage, run.step), (1, 1));
    expect(run.instruction, isNull);
    expect(run.contentOrigin, isFalse);
    expect(run.choice!.answers, hasLength(3));
    expect(run.possibleActions, [StationAction.start]);

    run = await answer(sign, 'der öffentliche Schlüssel der Sub-CA');
    expect(
      run.choice!.answers[run.choice!.right!],
      'der öffentliche Schlüssel der Sub-CA',
    );
    expect(run.possibleActions, [StationAction.start, StationAction.next]);

    run = await act(sign, StationAction.next);
    expect(run.instruction, 'Bilde die Prüfsumme des Inhalts.');
    expect(run.digestOfContent, isNull);
    expect(run.possibleActions, [
      StationAction.start,
      StationAction.computeDigest,
    ]);

    run = await act(sign, StationAction.computeDigest);
    // As OpenSSL has it for this file.
    const digest =
        'EE36B0511BB9F389B0B92667E7CA5CCC58B851D575032F6B70514B231076AF21';
    expect(run.digestOfContent, digest);
    expect(
      run.remark,
      'Ändert sich im Inhalt ein einziges Zeichen, kommt eine völlig andere '
      'Prüfsumme heraus.',
    );

    run = await act(sign, StationAction.next);
    expect(run.instruction, 'Aus der Prüfsumme wird jetzt die Signatur.');
    expect(run.digestOfContent, digest);
    expect(run.choice!.answers, hasLength(4));
    expect(run.signatureShown, isFalse);

    run = await answer(sign, 'mit dem privaten Schlüssel der Root');
    expect(run.signatureShown, isTrue);
    expect(run.signature, startsWith('1542CC17A55D548BAB3C9E7FC95529DA'));
    expect(run.lock, 'privater Schlüssel der Root – liegt nur in deinem XCA');

    await act(sign, StationAction.next);
    await answer(sign, 'jeder, der das Zertifikat der Root hat');
    run = await act(sign, StationAction.next);
    expect(run.finished, isTrue);
    expect(run.instruction, isNull);
    expect(run.choice, isNull);
    expect(run.possibleActions, [StationAction.start]);
    expect(
      run.lesson,
      'Ein Zertifikat ist Inhalt plus Signatur. Die Signatur ist die '
      'Prüfsumme des Inhalts, verschlossen mit dem privaten Schlüssel des '
      'Ausstellers.',
    );
    expect(run.pointsEarned, 5);
    expect((await view(sign)).completed, isTrue);
  });

  test('station B checks the own chain link by link', () async {
    await practiseWithOpenssl();
    const verify = Station.verify;

    var run = await act(verify, StationAction.start);
    expect((run.step, run.stepCount), (0, 6));
    expect(
      run.introduction,
      'Jemand legt dir dein Server-Zertifikat vor. Woher weißt du, dass es '
      'echt ist? Prüfe die Kette Glied für Glied.',
    );
    expect(
      run.certificate.subject,
      'CN=shop.mueller.nordcert.trustnet.game, O=Müller GmbH',
    );
    expect(run.signature, startsWith('7620854AED46786DA517BB47AF62CF6D'));
    expect(run.lock, isNull);
    expect(run.opened, isNull);

    // The wrong key brings out something, but no digest.
    run = await answer(verify, 'Root');
    expect(run.opened!.keyName, 'TrustNet Root');
    expect(run.opened!.raw, hasLength(512));
    expect(run.opened!.digest, isNull);
    expect(run.remark, isNull);
    expect(run.possibleActions, [StationAction.start]);

    const digest =
        '30A6A7176B5546A3B41735BBA86AF052D76AA5FBDBEE99691E8D64A3B1E45B59';
    run = await answer(verify, 'Sub-CA');
    expect(run.opened!.keyName, 'NordCert CA');
    expect(run.opened!.digest, digest);
    expect(run.opened!.raw, startsWith('0001FFFF'));
    expect(run.opened!.raw, endsWith(digest));
    expect(run.choice!.miss, isNull);

    run = await act(verify, StationAction.next);
    expect(run.instruction, 'Bilde die Prüfsumme des Inhalts und vergleiche.');
    expect(run.opened!.digest, digest);
    run = await act(verify, StationAction.computeDigest);
    expect(run.digestOfContent, digest);
    expect(
      run.remark,
      'Die Signatur von shop.mueller.nordcert.trustnet.game passt zum Schlüssel von '
      'NordCert CA (aus deiner Übungskette).',
    );

    run = await act(verify, StationAction.next);
    expect(
      run.instruction,
      'Ein Angreifer ändert im Zertifikat ‚CA: Nein‘ in ‚CA: Ja‘. Probier es '
      'aus.',
    );
    expect(run.possibleActions, [StationAction.start, StationAction.tamper]);
    run = await act(verify, StationAction.tamper);
    expect(run.tampered, isTrue);
    expect(run.digestOfContent, isNull);
    expect(run.choice, isNull);
    expect(run.possibleActions, [
      StationAction.start,
      StationAction.computeDigest,
      StationAction.restore,
    ]);
    // Without the digest there is nothing to ask yet.
    run = await act(verify, StationAction.restore);
    expect(run.tampered, isFalse);
    expect(run.choice, isNull);
    expect(run.digestOfContent, digest);

    await act(verify, StationAction.tamper);
    run = await act(verify, StationAction.computeDigest);
    // SHA-256 over the content with the bytes 30 03 01 01 FF as constraints.
    expect(
      run.digestOfContent,
      '2AAF515E7ADB93D84D6EA9DB88D8C4BB91606300A883C775482AE776DBA1ECD1',
    );
    expect(
      run.remark,
      'Die Signatur von shop.mueller.nordcert.trustnet.game passt nicht zum Schlüssel von '
      'NordCert CA (aus deiner Übungskette).',
    );
    expect(run.choice, isNotNull);
    expect(run.certificate.basicConstraints!.isCa, isFalse);

    run = await act(verify, StationAction.restore);
    expect(run.choice, isNotNull);
    await answer(verify, 'den privaten Schlüssel der Sub-CA');
    await act(verify, StationAction.tamper);
    await act(verify, StationAction.computeDigest);

    run = await act(verify, StationAction.next);
    expect(run.tampered, isFalse);
    expect(run.certificate.subject, 'CN=NordCert CA, O=NordCert');
    expect(run.instruction, 'Und wer bestätigt die Sub-CA?');
    expect(run.digestOfContent, isNull);
    expect(run.opened, isNull);
    expect(run.possibleActions, [StationAction.start]);
    run = await answer(verify, 'Sub-CA selbst');
    expect(run.opened!.digest, isNull);
    run = await answer(verify, 'Root');
    expect(run.possibleActions, [
      StationAction.start,
      StationAction.computeDigest,
    ]);
    run = await act(verify, StationAction.computeDigest);
    expect(
      run.remark,
      'Die Signatur von NordCert CA passt zum Schlüssel von TrustNet Root '
      '(aus deiner Übungskette).',
    );

    run = await act(verify, StationAction.next);
    expect(run.certificate.subject, 'CN=TrustNet Root, O=TrustNet');
    expect(run.choice, isNull);
    expect(run.possibleActions, [
      StationAction.start,
      StationAction.computeDigest,
      StationAction.openSignature,
    ]);
    await act(verify, StationAction.openSignature);
    run = await act(verify, StationAction.computeDigest);
    expect(
      run.digestOfContent,
      '25D96AB15915CF501BE02EA7E1108F04F702AB0962AC9E6D2D402D6096822ADF',
    );
    expect(
      run.remark,
      'Die Signatur von TrustNet Root passt zum Schlüssel von TrustNet Root '
      '(das Zertifikat selbst).',
    );
    await answer(verify, rightAnswer(run));

    run = await act(verify, StationAction.next);
    expect(
      run.certificate.subject,
      'CN=shop.mueller.nordcert.trustnet.game, O=Müller GmbH',
    );
    expect(run.digestOfContent, isNull);
    await answer(verify, rightAnswer(run));
    run = await act(verify, StationAction.next);
    expect(run.finished, isTrue);
    expect(
      run.lesson,
      'Eine Kette prüfen heißt: jede Signatur mit dem Schlüssel des '
      'Ausstellers öffnen – bis zu einem Zertifikat, dem du nicht wegen einer '
      'Signatur vertraust, sondern weil es dein Vertrauensanker ist. Im Spiel '
      'ist das die TrustNet Root aus dem Verzeichnis.',
    );
    expect(run.pointsEarned, 0);
    expect(await points(), 0);
  });

  for (final own in [true, false]) {
    for (final station in Station.values) {
      test('every wrong answer at ${station.name} is explained, '
          '${own ? 'own' : 'sample'} chain', () async {
        if (own) await practise();
        String text(String s) => own ? s : _inSample(s);
        final expected = station == Station.sign ? _signing : _verifying;
        final asked = <String>[];

        var run = await act(station, StationAction.start);
        while (!run.finished) {
          if (run.choice case StationChoice(:final question, right: null)) {
            final MapEntry(:key, :value) = expected.entries.firstWhere(
              (entry) => text(entry.key) == question,
            );
            asked.add(key);
            expect(
              run.choice!.answers,
              unorderedEquals([for (final (answer, _) in value) text(answer)]),
            );
            for (final (wrong, explanation) in value.skip(1)) {
              run = await answer(station, text(wrong));
              expect(
                run.choice!.answers[run.choice!.miss!.answer],
                text(wrong),
              );
              expect(run.choice!.miss!.explanation, text(explanation!));
              expect(run.choice!.right, isNull);
            }
            run = await answer(station, text(value.first.$1));
          } else {
            run = await act(
              station,
              [
                StationAction.computeDigest,
                StationAction.openSignature,
                StationAction.next,
                StationAction.tamper,
              ].firstWhere(run.possibleActions.contains),
            );
          }
        }
        expect(asked, expected.keys);
        expect(run.pointsEarned, 0);
      });
    }
  }

  test('nothing about the answers is sent before they are given', () async {
    await practise();
    for (final (station, texts) in [
      (Station.sign, _signing),
      (Station.verify, _verifying),
    ]) {
      final explanations = [
        for (final answers in texts.values)
          for (final (_, explanation) in answers) ?explanation,
      ];
      Future<void> expectSecret(StationRun run) async {
        final sent = await server.get(ApiPaths.company, token: token);
        for (final explanation in explanations) {
          expect(
            sent,
            run.choice?.miss?.explanation == explanation
                ? contains(explanation)
                : isNot(contains(explanation)),
          );
        }
        if (run.choice case final choice? when choice.right == null) {
          final json = (jsonDecode(sent) as Map)['tutorial'] as Map;
          final choiceJson =
              (((json['stations'] as List)[station.index] as Map)['run']
                      as Map)['choice']
                  as Map;
          expect(choiceJson.keys, ['question', 'answers', 'right', 'miss']);
          expect(choiceJson['right'], isNull);
        }
      }

      var run = await act(station, StationAction.start);
      while (!run.finished) {
        await expectSecret(run);
        if (run.choice != null && run.choice!.right == null) {
          final right = rightAnswer(run);
          run = await answer(
            station,
            run.choice!.answers.firstWhere((answer) => answer != right),
          );
          await expectSecret(run);
          run = await answer(station, right);
        } else {
          run = await act(
            station,
            [
              StationAction.computeDigest,
              StationAction.openSignature,
              StationAction.next,
              StationAction.tamper,
            ].firstWhere(run.possibleActions.contains),
          );
        }
      }
    }
  });

  test('the right answer has no fixed place', () async {
    final places = <int>{};
    for (var i = 0; i < 12; i++) {
      await act(Station.sign, StationAction.start);
      final run = await act(Station.sign, StationAction.next);
      places.add(run.choice!.answers.indexOf(rightAnswer(run)));
    }
    expect(places, {0, 1, 2});
  });

  group('the sample chain', () {
    test('stands in for missing certificates', () async {
      var run = await act(Station.sign, StationAction.start);
      expect(run.introduction, _missingIntroduction);
      expect(run.certificate.subject, 'CN=Beispiel-CA');
      expect(run.certificate.issuer, 'CN=Beispiel-Root');
      expect(
        run.instruction,
        'Die Beispiel-Root stellt den Inhalt des Zertifikats zusammen.',
      );
      await act(Station.sign, StationAction.next);
      await answer(Station.sign, 'der öffentliche Schlüssel der Beispiel-CA');
      await act(Station.sign, StationAction.next);
      await act(Station.sign, StationAction.computeDigest);
      await act(Station.sign, StationAction.next);
      run = await answer(
        Station.sign,
        'mit dem privaten Schlüssel der Beispiel-Root',
      );
      expect(
        run.lock,
        'privater Schlüssel der Beispiel-Root – liegt nur beim Aussteller',
      );

      run = await act(Station.verify, StationAction.start);
      expect(run.certificate.subject, 'CN=www.beispiel.test');
      await answer(Station.verify, 'Beispiel-CA');
      await act(Station.verify, StationAction.next);
      run = await act(Station.verify, StationAction.computeDigest);
      expect(
        run.remark,
        'Die Signatur von www.beispiel.test passt zum Schlüssel von '
        'Beispiel-CA (aus der Beispielkette).',
      );
    });

    test('stands in for a method without single steps', () async {
      await practise(
        root: fixture('root.pem'),
        subCa: fixture('ca.pem'),
        serverCertificate: fixture('leaf_sha512.pem'),
      );

      final run = await act(Station.verify, StationAction.start);

      expect(
        run.introduction,
        'Dein Zertifikat benutzt ein Signaturverfahren ohne Einzelschritte. '
        'Die Station benutzt deshalb eine Beispielkette.',
      );
      expect(run.certificate.subject, 'CN=www.beispiel.test');
    });

    test('is not needed for a Root signed otherwise at station A', () async {
      await practise(
        root: fixture('root_sha512.pem'),
        subCa: fixture('ca.pem'),
        serverCertificate: fixture('leaf_sha256.pem'),
      );

      expect(
        (await act(Station.sign, StationAction.start)).certificate.subject,
        'CN=NordCert CA, O=NordCert',
      );
      // Station B opens the signature of the Root too.
      expect(
        (await act(Station.verify, StationAction.start)).certificate.subject,
        'CN=www.beispiel.test',
      );
    });

    test('stands in for certificates with the same key', () async {
      await practise(serverCertificate: chain.server(key: 'root').encoded);

      final run = await act(Station.verify, StationAction.start);

      expect(run.certificate.subject, 'CN=www.beispiel.test');
      expect(
        (await act(Station.sign, StationAction.start)).certificate.subject,
        'CN=Übungs-CA NordCert',
      );
    });

    test('appears neither in the directory nor in a case', () async {
      await server.onboarded('SuedCert', caKey: 'attacker');
      final directory = await server.get(ApiPaths.directory, token: token);
      expect(directory, isNot(contains('eispiel')));
    });
  });

  test('a run keeps the certificates it began with', () async {
    await practise();
    await act(Station.sign, StationAction.start);
    await submit(TutorialStep.practiceRoot, chain.root(serialSeed: 8).encoded);

    final run = await act(Station.sign, StationAction.next);

    expect(run.certificate.subject, 'CN=Übungs-CA NordCert');
    expect(
      (await act(Station.sign, StationAction.start)).introduction,
      _missingIntroduction,
    );
  });

  test('a click or answer for another stage is refused', () async {
    const sign = Station.sign;
    const notPossible = ApiErrorCode.actionNotPossible;
    await expectRefusal(
      send(sign, stage: 0, action: StationAction.next),
      409,
      notPossible,
    );
    await act(sign, StationAction.start);
    await act(sign, StationAction.next);

    // A double click.
    await expectRefusal(
      send(sign, stage: 0, action: StationAction.next),
      409,
      notPossible,
    );
    await expectRefusal(send(sign, stage: 0, answer: 0), 409, notPossible);
    await expectRefusal(
      send(sign, stage: 1, action: StationAction.computeDigest),
      409,
      notPossible,
    );
    await expectRefusal(
      send(sign, stage: 1, answer: 3),
      400,
      ApiErrorCode.invalidRequest,
    );
    await expectRefusal(send(sign, stage: 1), 400, ApiErrorCode.invalidRequest);
    await expectRefusal(
      send(sign, stage: 1, answer: 0, action: StationAction.next),
      400,
      ApiErrorCode.invalidRequest,
    );
    final run = (await view(sign)).run!;
    expect((run.stage, run.step), (1, 1));
    expect(run.choice!.miss, isNull);

    await answer(sign, rightAnswer(run));
    await expectRefusal(send(sign, stage: 2, answer: 0), 409, notPossible);
  });

  test('a click meant for the run before does not hit the new one', () async {
    await act(Station.sign, StationAction.start);
    final before = await act(Station.sign, StationAction.next);

    var run = await act(Station.sign, StationAction.start);
    expect(run.stage, 2);
    run = await act(Station.sign, StationAction.next);

    expect((run.step, run.stage), (1, 3));
    await expectRefusal(
      send(Station.sign, stage: before.stage, answer: 0),
      409,
      ApiErrorCode.actionNotPossible,
    );
  });

  test('the devices of a company share the run', () async {
    await act(Station.sign, StationAction.start);
    await act(Station.sign, StationAction.next);
    final mate = await server.join((await server.company(token)).joinCode);

    expect(mate.view.tutorial, (await server.company(token)).tutorial);
  });

  group('the points of a station', () {
    test('come once, at once and everywhere', () async {
      final sign = await complete(Station.sign);
      expect(sign.pointsEarned, 5);
      expect(await points(), 5);
      final verify = await complete(Station.verify);
      expect(verify.pointsEarned, 5);
      expect(await points(), 10);

      final again = await complete(Station.sign);
      expect(again.pointsEarned, isNull);
      expect(await points(), 10);
      expect((await server.console(console)).companies.single.points, 10);
      expect((await server.projection()).trust, 100);
    });

    test('are lost with a wrong answer', () async {
      var run = await act(Station.sign, StationAction.start);
      run = await act(Station.sign, StationAction.next);
      final right = rightAnswer(run);
      run = await answer(
        Station.sign,
        run.choice!.answers.firstWhere((answer) => answer != right),
      );

      // Starting again doesn't help, and only the first run finished says so.
      run = await complete(Station.sign);

      expect(run.pointsEarned, 0);
      expect((await view(Station.sign)).completed, isTrue);
      expect((await complete(Station.sign)).pointsEarned, isNull);
      expect(await points(), 0);
      expect((await complete(Station.verify)).pointsEarned, 5);
    });

    test('survive a run broken off without a miss', () async {
      var run = await act(Station.sign, StationAction.start);
      run = await act(Station.sign, StationAction.next);
      await answer(Station.sign, rightAnswer(run));

      expect((await complete(Station.sign)).pointsEarned, 5);
      expect(await points(), 5);
    });

    test('follow the configuration', () async {
      await open(const GameConfig(points: PointValues(stationWithoutMiss: 7)));
      expect((await complete(Station.sign)).pointsEarned, 7);
      expect(await points(), 7);
    });

    test('count in the ranking but in no round', () async {
      final sued = await server.onboarded('SuedCert', caKey: 'second');
      token = await server.onboarded('WestCert');
      await server.act(console, GameAction.prepareRounds);
      await complete(Station.sign);
      await server.act(console, GameAction.startRound);
      await server.act(console, GameAction.endRound);
      await complete(Station.verify);

      final settled = (await server.settlements(token)).rounds.single;
      expect(settled.points, 0);
      expect(settled.total, 5);
      expect(settled.cases, isEmpty);
      expect((await server.projection()).trust, 100);
      expect(await points(), 10);
      while ((await server.projection()).settlement!.step !=
          SettlementStep.ranking) {
        await server.showNextStep(console);
      }
      // The one of the round, as in the settlement of the company.
      expect(
        [
          for (final company
              in (await server.projection()).settlement!.ranking!)
            (company.name, company.points),
        ],
        [('WestCert', 5), ('SuedCert', 0)],
      );
      await server.act(console, GameAction.endGame);
      expect(
        [
          for (final company in (await server.company(sued)).standings!.ranking)
            (company.name, company.points),
        ],
        [('WestCert', 10), ('SuedCert', 0)],
      );
    });
  });
}

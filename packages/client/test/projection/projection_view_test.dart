import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:trustnet_client/theme/theme.dart';
import 'package:trustnet_client/widgets/with_room_for.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/app.dart';
import '../support/fake_server.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> open(TestApp app, [Size size = const Size(1280, 720)]) async {
    setWindow(app.tester, size);
    await app.open('/projektion');
  }

  testApp('the lobby shows the address as text and as a QR code', (app) async {
    final semantics = app.tester.ensureSemantics();
    app.server.addCompany('NordCert');
    await open(app);

    expect(find.byType(TitleLettering), findsOneWidget);
    expect(find.text(addresses.first), findsOneWidget);
    expect(find.byType(PrettyQrView), findsOneWidget);
    expect(
      find.bySemanticsLabel('QR-Code für ${addresses.first}'),
      findsOneWidget,
    );
    expect(find.text('NordCert'), findsOneWidget);

    await app.serverChanges(() {
      app.server.selectedAddress = addresses.last;
      app.server.addCompany('HanseKey');
    });

    expect(find.text(addresses.last), findsOneWidget);
    expect(
      find.bySemanticsLabel('QR-Code für ${addresses.last}'),
      findsOneWidget,
    );
    expect(find.text('HanseKey'), findsOneWidget);
    semantics.dispose();
  });

  testApp('has nothing to operate', (app) async {
    for (final state in GameState.values) {
      app.server.game = status(state);
      await open(app);

      expect(find.byType(AppButton), findsNothing, reason: '$state');
      expect(find.byType(TextField), findsNothing, reason: '$state');
    }
  });

  testApp('before a round shows who is ready', (app) async {
    app.server
      ..game = status(GameState.ready)
      ..addCompany('NordCert', operational: true)
      ..addCompany('HanseKey');
    await open(app);

    expect(find.text('RUNDE 1: KETTE UND VERTRAUENSANKER'), findsOneWidget);
    expect(find.text('betriebsbereit'), findsOneWidget);
    expect(find.text('noch in der Betriebsaufnahme'), findsOneWidget);
  });

  testApp('a round shows number, topic and the counting time', (app) async {
    await open(app);
    await app.serverChanges(
      () => app.server.game = status(
        GameState.round,
        number: 2,
        remaining: const Duration(minutes: 3),
      ),
    );

    expect(find.text('RUNDE 2'), findsOneWidget);
    expect(find.text('Kette und Vertrauensanker'), findsOneWidget);
    expect(find.text('03:00'), findsOneWidget);
    expect(find.text('PAUSE'), findsNothing);

    await app.tester.pump(const Duration(seconds: 1));
    expect(find.text('02:59'), findsOneWidget);

    await app.serverChanges(
      () => app.server.game = status(
        GameState.round,
        number: 2,
        remaining: const Duration(minutes: 2),
        paused: true,
      ),
    );
    await app.tester.pump(const Duration(seconds: 10));

    expect(find.text('02:00'), findsOneWidget);
    expect(find.text('PAUSE'), findsOneWidget);
  });

  testApp('follows the other game states', (app) async {
    await open(app);
    final screens = {
      GameState.tutorial: 'TUTORIAL',
      GameState.settlement: 'ABRECHNUNG',
      GameState.ended: 'ENDSTAND',
    };

    for (final MapEntry(key: state, value: title) in screens.entries) {
      await app.serverChanges(() => app.server.game = status(state));

      expect(find.text(title), findsOneWidget, reason: '$state');
    }
  });

  testApp('a lost connection keeps the screen and says so', (app) async {
    await open(app);

    app.server
      ..online = false
      ..channelsWork = false
      ..dropChannels();
    await app.tester.pumpAndSettle();

    expect(find.textContaining('Keine Verbindung zum Server'), findsOneWidget);
    expect(find.text(addresses.first), findsOneWidget);
  });

  for (final size in const [Size(1280, 720), Size(1920, 1080)]) {
    for (final state in [GameState.lobby, GameState.ready]) {
      testApp('16 companies fit at $size in ${state.name}', (app) async {
        final names = [
          for (var i = 10; i < 26; i++) 'Zertifikate Müller AG $i',
        ];
        for (final name in names) {
          app.server.addCompany(name);
        }
        app.server.game = status(state);
        await open(app, size);

        final screen = Offset.zero & size;
        for (final name in names) {
          final rect = app.tester.getRect(find.text(name));
          expect(screen.contains(rect.topLeft), isTrue, reason: name);
          expect(screen.contains(rect.bottomRight), isTrue, reason: name);
          expect(rect.height, greaterThanOrEqualTo(28), reason: 'readable');
        }
        expect(find.byType(Scrollable), findsNothing);
      });
    }
  }

  ProjectedSettlement settlement(
    SettlementStep step, {
    List<RankedCompany>? ranking,
    AttackOfRound? attack,
    Briefing? outlook,
    int attacks = 2,
  }) => ProjectedSettlement(
    step: step,
    trustBefore: 100,
    trustAfter: 70,
    incidents: [
      const Incident(
        name: 'Fremde Root',
        deceived: 2,
        companyCount: 5,
        desk: Desk.gate,
        trustAfter: 80,
      ),
      const Incident(
        name: 'Falscher Zweck',
        deceived: 1,
        companyCount: 5,
        desk: Desk.counter,
        trustAfter: 70,
      ),
      for (var i = 2; i < attacks; i++)
        Incident(
          name: 'Angriff $i',
          deceived: 0,
          companyCount: 5,
          desk: Desk.gate,
          trustAfter: 70,
        ),
    ],
    ranking: ranking,
    attackOfRound: attack,
    outlook: outlook,
  );

  const fremdeRoot = 'Fremde Root: 2 von 5 Firmen haben vertraut';
  const zweck = 'Falscher Zweck: 1 von 5 Firmen hat signiert';

  testApp('a round shows the trust and the cases handled', (app) async {
    app.server
      ..trust = 76
      ..handledCases = 14
      ..game = status(GameState.round);
    await open(app);

    expect(find.text('76'), findsOneWidget);
    expect(find.text('Bearbeitete Vorgänge: 14'), findsOneWidget);
  });

  testApp('the damage happens incident by incident when the round ends', (
    app,
  ) async {
    app.server.game = status(GameState.round);
    await open(app);
    app.server
      ..game = status(GameState.settlement)
      ..projectedSettlement = settlement(SettlementStep.damage);
    app.server.change();
    await app.tester.pump();
    await app.tester.pump();

    expect(find.text('100'), findsOneWidget);
    expect(find.text(fremdeRoot), findsNothing);

    await app.tester.pump(const Duration(milliseconds: 1500));
    expect(find.text(fremdeRoot), findsOneWidget);
    expect(find.text(zweck), findsNothing);

    await app.tester.pump(const Duration(milliseconds: 300));
    expect(find.text('95'), findsOneWidget);

    for (var i = 0; i < 12; i++) {
      await app.tester.pump(const Duration(milliseconds: 1500));
    }
    expect(find.text(zweck), findsOneWidget);
    expect(find.text('70'), findsOneWidget);
  });

  testApp('a projection opened later shows the end of the damage', (app) async {
    app.server
      ..game = status(GameState.settlement)
      ..projectedSettlement = settlement(SettlementStep.damage);
    await open(app);

    expect(find.text(fremdeRoot), findsOneWidget);
    expect(find.text(zweck), findsOneWidget);
    expect(find.text('70'), findsOneWidget);
  });

  testApp('with reduced motion nothing falls', (app) async {
    app.tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      app.tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    app.server.game = status(GameState.round);
    await open(app);
    await app.serverChanges(() {
      app.server
        ..game = status(GameState.settlement)
        ..projectedSettlement = settlement(SettlementStep.damage);
    });

    expect(find.text('70'), findsOneWidget);
    expect(find.text(zweck), findsOneWidget);
  });

  testApp('shows the steps the facilitator switches to', (app) async {
    app.server.game = status(GameState.settlement);
    await open(app);
    Future<void> step(ProjectedSettlement next) =>
        app.serverChanges(() => app.server.projectedSettlement = next);

    await step(settlement(SettlementStep.outage));
    expect(find.text('NETZAUSFALL'), findsOneWidget);

    await step(
      settlement(
        SettlementStep.attackOfRound,
        attack: AttackOfRound(
          name: 'Fremde Root',
          resolution: resolution(chain: chainPicture('shop.a.trustnet.game')),
        ),
      ),
    );
    expect(find.text('ANGRIFF DER RUNDE: FREMDE ROOT'), findsOneWidget);
    expect(find.text('Darauf kommt es an'), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);

    await step(
      settlement(
        SettlementStep.ranking,
        ranking: const [
          RankedCompany(rank: 1, name: 'HanseKey', points: 60, previousRank: 3),
        ],
      ),
    );
    expect(find.text('1. HanseKey'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_upward), findsOneWidget);

    await step(settlement(SettlementStep.outlook, outlook: briefing(2)));
    expect(find.text('Dienstanweisung Nr. 2: Thema 2'), findsOneWidget);
  });

  testApp('the end shows the result and the ranking', (app) async {
    app.server
      ..game = status(GameState.ended)
      ..standings = const FinalStandings(
        result: ClassResult.stable,
        trust: 80,
        ranking: [
          RankedCompany(
            rank: 1,
            name: 'HanseKey',
            points: 60,
            previousRank: null,
          ),
        ],
      );
    await open(app);

    expect(find.text('DAS NETZ IST STABIL.'), findsOneWidget);
    expect(find.text('1. HanseKey'), findsOneWidget);
  });

  for (final size in const [Size(1280, 720), Size(1920, 1080)]) {
    testApp('the settlement fits at $size', (app) async {
      final names = [for (var i = 10; i < 26; i++) 'Zertifikate Müller AG $i'];
      app.server
        ..game = status(GameState.settlement)
        ..projectedSettlement = settlement(
          SettlementStep.ranking,
          ranking: [
            for (final (i, name) in names.indexed)
              RankedCompany(
                rank: i + 1,
                name: name,
                points: 100 - i,
                previousRank: i + 2,
              ),
          ],
        );
      await open(app, size);

      for (final (i, name) in names.indexed) {
        final rect = app.tester.getRect(find.text('${i + 1}. $name'));
        expect(
          (Offset.zero & size).contains(rect.bottomRight),
          isTrue,
          reason: name,
        );
        expect(rect.height, greaterThanOrEqualTo(28), reason: 'readable');
      }
      expect(app.tester.takeException(), isNull);
    });
  }

  /// Every painted text stands on the screen in at least 28 px.
  void expectReadable(TestApp app, Size size) {
    var texts = 0;
    void visit(RenderObject node) {
      if (node is RenderWithRoomFor && node.leftOut) {
        visit(node.firstChild!);
        return;
      }
      // Signs are drawn with a font of their own.
      if (node is RenderParagraph &&
          node.text.style?.fontFamily != 'MaterialIcons') {
        final text = node.text.toPlainText();
        if (text.isNotEmpty) {
          texts++;
          final transform = node.getTransformTo(null);
          expect(
            node.text.style!.fontSize! * transform.getMaxScaleOnAxis(),
            greaterThanOrEqualTo(27.99),
            reason: text,
          );
          expect(
            MatrixUtils.transformRect(
              transform,
              Offset.zero & node.size,
            ).bottom,
            lessThanOrEqualTo(size.height),
            reason: text,
          );
        }
      }
      node.visitChildren(visit);
    }

    visit(app.tester.binding.renderViews.first);
    expect(texts, greaterThan(2));
    expect(app.tester.takeException(), isNull);
  }

  const host = 'shop.baeckerei-schmidt.zertifikate-mueller.trustnet.game';
  const ownCa = 'Zertifikate Müller AG CA';

  ChainBox box(
    String name, {
    ChainOrigin origin = ChainOrigin.directory,
    bool? matches,
    String? defect,
  }) => ChainBox(
    certificate: certificate(name),
    name: name,
    origin: origin,
    signatureMatches: matches,
    defects: [?defect],
  );

  final attacks = {
    'K1': (
      'Selbstsigniert',
      ChainPicture(
        boxes: [box(host, origin: ChainOrigin.presented)],
        missingAnchor: 'selbst signiert',
      ),
      'Dieses Zertifikat hat sich selbst unterschrieben: Inhaber und '
          'Aussteller sind gleich. Niemand, dem du vertraust, hat die '
          'Identität bestätigt.',
    ),
    'K2': (
      'Fremde Root',
      ChainPicture(
        boxes: [
          box(host, origin: ChainOrigin.presented, matches: true),
          box('SecureSign CA', origin: ChainOrigin.sentAlong),
        ],
        missingAnchor:
            'Aussteller Global Trust Root steht nicht im Verzeichnis',
      ),
      'Die Kette ist in sich schlüssig, endet aber bei einer Root, die nicht '
          'die TrustNet Root ist. Eine Kette ist nur so viel wert wie ihr '
          'Anker. Deinen Anker findest du im Verzeichnis – nicht in dem, was '
          'die Gegenseite mitschickt.',
    ),
    'K3': (
      'Gefälschter Aussteller',
      ChainPicture(
        boxes: [
          box(
            host,
            origin: ChainOrigin.presented,
            matches: false,
            defect: 'Die Signatur passt nicht zum angegebenen Aussteller.',
          ),
          box(ownCa, matches: true),
          box('TrustNet Root'),
        ],
        missingAnchor: null,
      ),
      'Als Aussteller steht Zertifikate Müller AG im Zertifikat – aber '
          'Zertifikate Müller AG hat es nie signiert. Das mitgeschickte '
          'CA-Zertifikat trägt denselben Namen wie das echte, hat aber einen '
          'anderen Schlüssel. Namen kann jeder eintragen. Prüfe die Signatur '
          'immer gegen das Zertifikat aus dem Verzeichnis.',
    ),
  };

  // The orders of Katalog §4, as long as the server sends them.
  Briefing order(int round, List<(String, int)> sections) => Briefing(
    round: round,
    topic: 'Verwendungszweck und CA-Recht',
    principle:
        'Ein Zertifikat gilt nur für seinen Zweck – und Kunden stellen keine '
        'Zertifikate aus.',
    sections: [
      for (final (heading, length) in sections)
        BriefingSection(
          heading: heading,
          text: ('Prüfe die Signatur gegen das Verzeichnis. ' * 20).substring(
            0,
            length,
          ),
        ),
    ],
  );

  final orders = [
    order(1, [('Am Schalter', 170), ('An der Pforte', 520)]),
    order(2, [
      ('Neu an der Pforte', 80),
      ('Am Schalter', 230),
      ('An der Pforte', 420),
    ]),
    order(3, [('Am Schalter', 220), ('An der Pforte', 230)]),
    order(4, [('Am Schalter', 340), ('An der Pforte', 120)]),
  ];

  for (final size in const [Size(1280, 720), Size(1920, 1080)]) {
    Future<void> showing(TestApp app, ProjectedSettlement shown) async {
      app.server
        ..game = status(GameState.settlement)
        ..projectedSettlement = shown;
      await open(app, size);
    }

    for (final MapEntry(:key, value: (name, chain, why)) in attacks.entries) {
      testApp('the attack $key is readable at $size', (app) async {
        await showing(
          app,
          settlement(
            SettlementStep.attackOfRound,
            attack: AttackOfRound(
              name: name,
              resolution: CaseResolution(
                rightVerdict: 'abweisen (Kette führt nicht zur TrustNet Root)',
                explanation: [why],
                certificate: certificate(host, isCa: false),
                highlighted: const {CertificateField.issuer},
                chain: chain,
              ),
            ),
          ),
        );

        expectReadable(app, size);
      });
    }

    testApp('an attack at the counter is readable at $size', (app) async {
      // N3 has the longest explanation of the catalog, two right reasons and
      // two deciding fields.
      const name = 'www.baeckerei-schmidt.suedcert.trustnet.game';
      await showing(
        app,
        settlement(
          SettlementStep.attackOfRound,
          attack: const AttackOfRound(
            name: 'Fremder Namensraum (Antrag)',
            resolution: CaseResolution(
              rightVerdict:
                  'ablehnen (Name liegt außerhalb unseres Namensraums oder '
                  'Antragsteller besitzt den Namen nicht)',
              explanation: [
                'Für diesen Namen ist eure Firma nicht zuständig. Jede Firma '
                    'darf nur Namen in ihrem eigenen Namensraum bestätigen; '
                    'das steht als Namensbeschränkung in eurem CA-Zertifikat. '
                    'Im echten Internet fehlt diese Beschränkung meist – dort '
                    'kann fast jede Zertifizierungsstelle für jeden Namen '
                    'ausstellen, und genau das ist eine bekannte Schwäche.',
              ],
              csr: CsrContent(
                subject: 'CN=$name, O=Bäckerei Schmidt',
                subjectAltNames: [name],
                basicConstraints: null,
                keyUsage: null,
                extendedKeyUsage: null,
              ),
              highlighted: {
                CertificateField.subject,
                CertificateField.subjectAltNames,
              },
            ),
          ),
        ),
      );

      expectReadable(app, size);
      expect(find.text(name), findsOneWidget);
      expect(find.text('CN=$name, O=Bäckerei Schmidt'), findsOneWidget);
      expect(find.text('Darauf kommt es an'), findsNWidgets(2));
    });

    testApp('the damage is readable at $size', (app) async {
      await showing(app, settlement(SettlementStep.damage, attacks: 4));

      expectReadable(app, size);
    });

    testApp('16 ranked companies are readable at $size', (app) async {
      await showing(
        app,
        settlement(
          SettlementStep.ranking,
          ranking: [
            for (var i = 1; i <= 16; i++)
              RankedCompany(
                rank: i,
                name: 'Zertifikate Müller AG ${i + 10}',
                points: 130 - i,
                previousRank: i + 2,
              ),
          ],
        ),
      );

      expectReadable(app, size);
    });

    for (final briefing in orders) {
      testApp('the outlook on round ${briefing.round} is readable at $size', (
        app,
      ) async {
        await showing(
          app,
          settlement(SettlementStep.outlook, outlook: briefing),
        );

        expectReadable(app, size);
      });
    }
  }
}

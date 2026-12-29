import 'dart:math';

import 'package:clock/clock.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide ConnectionCase;

import 'support.dart';

const onlyAttacks = GameConfig(shares: attacksAtGate);
const onlyNeighbours = GameConfig(shares: neighboursAtGate);
const onlyStudents = GameConfig(shares: studentsAtGate);

/// A game with companies whose CA keys are fixtures.
class GameTable {
  GameTable({GameConfig config = const GameConfig(), int seed = 1}) {
    game = Game(
      clock: Clock(() => now),
      random: Random(seed),
      authorities: testAuthorities(now),
      keys: keys,
      config: config,
    )..apply(GameAction.openTutorial);
  }

  DateTime now = DateTime.utc(2027, 1, 11, 8);
  final TestKeys keys = TestKeys();
  late final Game game;
  final _caKeys = <Company, String>{};

  Company join(String name, String caKey) {
    final company = game.found(name);
    game.submitCaRequest(
      company,
      buildCsr(
        subject: DistinguishedName.of(commonName: '$name CA'),
        key: fixtureKey(caKey),
      ).encoded,
    );
    game.confirmCaImport(
      company,
      hexWithColons(company.pendingCa!.certificate.fingerprint),
    );
    _caKeys[company] = caKey;
    return company;
  }

  void start() {
    game
      ..apply(GameAction.prepareRounds)
      ..apply(GameAction.startRound)
      ..advance();
    _passBriefings();
  }

  void _passBriefings() => _caKeys.forEach(
    (company, caKey) => passBriefing(game, company, now: now, caKey: caKey),
  );

  /// Without the one of the briefing case.
  List<IssuedCertificate> issued(Company company) => [
    for (final certificate in game.counterRecordOf(company).issued)
      if (!certificate.answered.briefing) certificate,
  ];

  /// Plays on to the [round], on this level from the next one on.
  void goTo(int round, {Difficulty difficulty = Difficulty.normal}) {
    if (game.status.round!.number == round) return;
    game
      ..apply(GameAction.endRound)
      ..selectDifficulty(difficulty);
    while (game.status.round!.number < round) {
      game
        ..apply(GameAction.startNextRound)
        ..advance();
      _passBriefings();
      if (game.status.round!.number < round) game.apply(GameAction.endRound);
    }
  }

  void nextRound() {
    game
      ..apply(GameAction.endRound)
      ..apply(GameAction.startNextRound)
      ..advance();
    _passBriefings();
  }

  void repeatRound() {
    game
      ..apply(GameAction.endRound)
      ..apply(GameAction.repeatRound)
      ..advance();
  }

  void showNextStep() =>
      game.apply(GameAction.showNextStep, shownStep: game.settlement!.step);

  /// The onboarding of the [company] is reset, and it gets a new CA with the
  /// key [caKey].
  void replaceCa(Company company, String caKey) {
    game
      ..resetOnboarding(company.slug)
      ..submitCaRequest(
        company,
        buildCsr(
          subject: DistinguishedName.of(commonName: '${company.name} CA'),
          key: fixtureKey(caKey),
        ).encoded,
      )
      ..confirmCaImport(
        company,
        hexWithColons(company.pendingCa!.certificate.fingerprint),
      );
    _caKeys[company] = caKey;
  }

  void wait(Duration duration) {
    now = now.add(duration);
    game.advance();
  }

  List<ConnectionCase> connections(Company company) => [
    for (final place in game.gateOf(company)!) ?place.open,
  ];

  /// Answers the [company]'s first request at the counter.
  CounterCase upload(
    Company company, {
    String? signingKey,
    String? caseId,
    CounterCase? of,
    bool isCa = false,
  }) {
    final answered = of ?? game.deskOf(company)!.first.open!;
    game.issueCertificate(
      company,
      caseId ?? answered.id,
      signRequest(
        answered.request.csr.toPem(),
        now: now,
        company: company.name,
        signingKey: fixtureKey(signingKey ?? _caKeys[company]!),
        isCa: isCa,
        extendedKeyUsage: {
          answered.request.purpose == Purpose.tlsServer
              ? ExtendedKeyUsage.serverAuth
              : ExtendedKeyUsage.clientAuth,
        },
      ).encoded,
    );
    return answered;
  }

  List<CounterCase> requests(Company company) => [
    for (final place in game.deskOf(company)!) ?place.open,
  ];

  /// Issues exactly what the CSR of the [request] asks for, or a certificate
  /// for [hostName], without a CA right or with another [usage].
  IssuedCertificate grant(
    Company company,
    CounterCase request, {
    String? hostName,
    bool caRight = true,
    ExtendedKeyUsage? usage,
  }) {
    final csr = request.request.csr;
    game.issueCertificate(
      company,
      request.id,
      signRequest(
        csr.toPem(),
        now: now,
        company: company.name,
        signingKey: fixtureKey(_caKeys[company]!),
        hostName: hostName,
        isCa: caRight && (csr.extensions.basicConstraints?.isCa ?? false),
        extendedKeyUsage: {
          usage ??
              (request.request.purpose == Purpose.tlsServer
                  ? ExtendedKeyUsage.serverAuth
                  : ExtendedKeyUsage.clientAuth),
        },
      ).encoded,
    );
    return game.counterRecordOf(company).issued.last;
  }

  List<Defect> check(ConnectionCase connection) => checkCertificate(
    cert: connection.certificate,
    presentedChain: [connection.sentAlong],
    directory: DirectorySnapshot(
      root: game.rootCertificate,
      companies: [
        for (final listing in game.directory)
          DirectoryCompany(
            caCertificate: listing.certificate,
            namespace: listing.namespace,
          ),
      ],
    ),
    purpose: Purpose.tlsServer,
    now: now,
    targetHost: connection.target,
  );

  GateVerdict judge(
    Company company,
    ConnectionCase connection,
    Decision decision, [
    RejectionReason? reason,
  ]) {
    game.judgeConnection(company, connection.id, decision, reason);
    return game.gateRecordOf(company).verdicts.last;
  }

  /// One connection of each attack of round 1, as far as the seed leads to
  /// them.
  Map<GateAttack, ConnectionCase> attacks(Company company) {
    final seen = <GateAttack, ConnectionCase>{};
    for (var i = 0; i < 6 && seen.length < 3; i++) {
      for (final connection in connections(company)) {
        seen[(connection.source as AttackSource).attack] = connection;
      }
      repeatRound();
    }
    return seen;
  }
}

import 'dart:math';

import 'package:clock/clock.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide BasicConstraints;

import 'support.dart';

void main() {
  late DateTime now;
  late Game game;
  late Company company;

  setUp(() {
    now = DateTime.utc(2027, 1, 11, 8);
    game = Game(
      clock: Clock(() => now),
      random: Random(1),
      authorities: testAuthorities(now),
      keys: TestKeys(),
      sideTaskTypes: const [],
      sideTaskDraws: TestDraws(),
    );
    company = game.found('Nord Cert');
  });

  void applyAll(List<GameAction> actions) => actions.forEach(game.apply);

  const toTutorial = [GameAction.openTutorial];
  const toReady = [GameAction.skipTutorial];
  const toRound = [GameAction.skipTutorial, GameAction.startRound];
  const toSettlement = [...toRound, GameAction.endRound];

  List<int> request({String commonName = 'Nord Cert CA', String key = 'ca'}) =>
      buildCsr(
        subject: DistinguishedName.of(commonName: commonName),
        key: fixtureKey(key),
      ).encoded;

  Matcher refused(ApiErrorCode code) =>
      throwsA(isA<Refusal>().having((r) => r.code, 'code', code));

  String signedFingerprint() =>
      hexWithColons(company.pendingCa!.certificate.fingerprint);

  void confirm() => game.confirmCaImport(company, signedFingerprint());

  void onboard({String key = 'ca'}) {
    game.submitCaRequest(company, request(key: key));
    confirm();
  }

  DirectoryListing? listed() =>
      game.directory.where((entry) => entry.slug == 'nordcert').firstOrNull;

  group('the Root signs the request', () {
    setUp(() => applyAll(toTutorial));

    test('with the subject and properties it sets itself', () {
      game.submitCaRequest(
        company,
        buildCsr(
          subject: DistinguishedName.of(
            commonName: 'TrustNet Root',
            organization: 'TrustNet',
          ),
          key: fixtureKey('ca'),
          extensions: const CertificateExtensions(
            dnsNames: ['trustnet.game'],
            basicConstraints: BasicConstraints(isCa: true, pathLength: 5),
          ),
        ).encoded,
      );

      final certificate = company.pendingCa!.certificate;
      expect('${certificate.subject}', 'CN=Nord Cert CA, O=Nord Cert');
      expect(certificate.issuer, game.rootCertificate.subject);
      expect(certificate.publicKey, fixtureKey('ca').publicKey);
      expect(certificate.notBefore, DateTime.utc(2027, 1, 10, 8));
      expect(certificate.notAfter, DateTime.utc(2029, 1, 11, 8));
      expect(certificate.extensions.basicConstraints!.pathLength, 0);
      expect(certificate.extensions.nameConstraints!.permittedDnsNames, [
        'nordcert.trustnet.game',
      ]);
      expect(certificate.extensions.dnsNames, isEmpty);
      expect(
        verifySignature(certificate, game.rootCertificate.publicKey),
        isTrue,
      );
      expect(company.pendingCa!.nameChanged, isTrue);
    });

    test('and says whether the requested name was kept', () {
      game.submitCaRequest(company, request());

      expect(company.pendingCa!.nameChanged, isFalse);
    });

    test('but the company is operational only after the import', () {
      game.submitCaRequest(company, request());

      expect(company.onboarding, OnboardingState.signed);
      expect(company.operational, isFalse);
      expect(listed(), isNull);

      confirm();

      expect(company.onboarding, OnboardingState.completed);
      expect(company.operational, isTrue);
      expect(listed()!.certificate.publicKey, fixtureKey('ca').publicKey);
    });

    test('again as long as the import is not confirmed', () {
      game.submitCaRequest(company, request());
      final first = signedFingerprint();
      game.submitCaRequest(company, request(key: 'second'));

      expect(
        () => game.confirmCaImport(company, first),
        refused(ApiErrorCode.actionNotPossible),
      );
      confirm();
      expect(listed()!.certificate.publicKey, fixtureKey('second').publicKey);
    });

    test('but not once the company is operational', () {
      onboard();

      expect(game.onboardingPossible(company), isFalse);
      expect(
        () => game.submitCaRequest(company, request()),
        refused(ApiErrorCode.actionNotPossible),
      );
    });
  });

  group('refused requests', () {
    setUp(() => applyAll(toTutorial));

    void expectRefused(List<int> file, ApiErrorCode code) {
      expect(() => game.submitCaRequest(company, file), refused(code));
      expect(company.onboarding, OnboardingState.open);
    }

    test('a file with a private key, whatever else is in it', () {
      expectRefused(fixture('key_ca.pem'), ApiErrorCode.containsPrivateKey);
      expectRefused([
        ...fixture('ca_request.pem'),
        ...fixture('key_ca.pem'),
      ], ApiErrorCode.containsPrivateKey);
    });

    test('a private key even when nothing can be submitted', () {
      game = Game(
        clock: Clock(() => now),
        random: Random(1),
        authorities: testAuthorities(now),
        keys: TestKeys(),
        sideTaskTypes: const [],
        sideTaskDraws: TestDraws(),
      );

      expect(
        () => game.submitCaRequest(company, fixture('key_ca.pem')),
        refused(ApiErrorCode.containsPrivateKey),
      );
    });

    test('something that is not one request', () {
      expectRefused(fixture('ca.pem'), ApiErrorCode.notACsr);
      expectRefused([1, 2, 3], ApiErrorCode.notACsr);
      expectRefused([], ApiErrorCode.notACsr);
    });

    test('a key that is not RSA with at least 2048 bits', () {
      expectRefused(fixture('ec_request.pem'), ApiErrorCode.csrKeyUnsuitable);
      expectRefused(
        buildCsr(
          subject: DistinguishedName.of(commonName: 'Nord Cert CA'),
          key: generateKey(bits: 1024, random: Random(1)),
        ).encoded,
        ApiErrorCode.csrKeyUnsuitable,
      );
    });

    test('a signature that does not fit', () {
      final file = [...fixture('ca_request.der')];
      file[file.length - 1] ^= 1;

      expectRefused(file, ApiErrorCode.csrSignatureInvalid);
    });
  });

  group('when', () {
    test('not in the lobby or at the end', () {
      expect(game.onboardingPossible(company), isFalse);
      expect(
        () => game.submitCaRequest(company, request()),
        refused(ApiErrorCode.actionNotPossible),
      );

      applyAll([...toSettlement, GameAction.endGame]);

      expect(game.onboardingPossible(company), isFalse);
      expect(
        () => game.submitCaRequest(company, request()),
        refused(ApiErrorCode.actionNotPossible),
      );
    });

    for (final (name, actions) in [
      ('the tutorial', toTutorial),
      ('ready', toReady),
      ('a round', toRound),
      ('a settlement', toSettlement),
    ]) {
      test('the first time in $name', () {
        applyAll(actions);

        onboard();

        expect(company.operational, isTrue);
      });
    }

    test('nothing is submitted while the round is paused', () {
      applyAll([...toRound, GameAction.pauseRound]);

      expect(game.onboardingPossible(company), isFalse);
      expect(
        () => game.submitCaRequest(company, request()),
        refused(ApiErrorCode.actionNotPossible),
      );
    });

    test('nor is an import confirmed while the round is paused', () {
      applyAll(toRound);
      game.submitCaRequest(company, request());
      applyAll([GameAction.pauseRound]);

      expect(confirm, refused(ApiErrorCode.actionNotPossible));

      applyAll([GameAction.resumeRound]);
      confirm();
      expect(company.operational, isTrue);
    });

    test('a replacement is not submitted during a round', () {
      applyAll(toReady);
      onboard();
      game.resetOnboarding('nordcert');
      applyAll([GameAction.startRound, GameAction.pauseRound]);

      expect(game.onboardingPossible(company), isFalse);
      expect(
        () => game.submitCaRequest(company, request(key: 'second')),
        refused(ApiErrorCode.notDuringRound),
      );
    });

    test('a replacement is not confirmed during a round', () {
      applyAll(toReady);
      onboard();
      game.resetOnboarding('nordcert');
      game.submitCaRequest(company, request(key: 'second'));
      applyAll([GameAction.startRound]);

      expect(confirm, refused(ApiErrorCode.notDuringRound));
      expect(listed()!.certificate.publicKey, fixtureKey('ca').publicKey);
    });

    test('a replacement is possible once the time of the round is up', () {
      applyAll(toReady);
      onboard();
      game.resetOnboarding('nordcert');
      applyAll([GameAction.startRound]);
      now = now.add(const Duration(minutes: 12));

      onboard(key: 'second');

      expect(listed()!.certificate.publicKey, fixtureKey('second').publicKey);
    });
  });

  group('a reset', () {
    test('keeps the old certificate listed until the new one is in', () {
      applyAll(toTutorial);
      onboard();

      game.resetOnboarding('nordcert');

      expect(company.operational, isFalse);
      expect(company.onboarding, OnboardingState.open);
      expect(listed()!.certificate.publicKey, fixtureKey('ca').publicKey);

      game.submitCaRequest(company, request(key: 'second'));
      expect(listed()!.certificate.publicKey, fixtureKey('ca').publicKey);

      confirm();
      expect(listed()!.certificate.publicKey, fixtureKey('second').publicKey);
    });

    test('needs an operational company outside a round', () {
      applyAll(toTutorial);
      expect(game.onboardingResettable(company), isFalse);
      expect(
        () => game.resetOnboarding('nordcert'),
        refused(ApiErrorCode.actionNotPossible),
      );
      onboard();
      expect(game.onboardingResettable(company), isTrue);

      applyAll([GameAction.prepareRounds, GameAction.startRound]);

      expect(game.onboardingResettable(company), isFalse);
      expect(
        () => game.resetOnboarding('nordcert'),
        refused(ApiErrorCode.notDuringRound),
      );
    });

    test('of an unknown company is refused', () {
      expect(
        () => game.resetOnboarding('alpentrust'),
        refused(ApiErrorCode.unknownCompany),
      );
    });
  });

  group('the directory', () {
    test('lists the neighbours from the start', () {
      expect(game.directory.map((entry) => entry.name), [
        'AlpenTrust',
        'HanseSign',
        'RheinCert',
      ]);
    });

    test('is sorted by name, case and umlauts aside', () {
      applyAll(toTutorial);
      for (final name in ['zeta', 'Öko Cert', 'Ober', 'aachen']) {
        final founded = game.found(name);
        game.submitCaRequest(founded, request());
        game.confirmCaImport(
          founded,
          hexWithColons(founded.pendingCa!.certificate.fingerprint),
        );
      }

      expect(game.directory.map((entry) => entry.name), [
        'aachen',
        'AlpenTrust',
        'HanseSign',
        'Ober',
        'Öko Cert',
        'RheinCert',
        'zeta',
      ]);
    });

    test('loses the CA of a company that vanishes', () {
      applyAll(toTutorial);
      onboard();

      game.abandon(company);

      expect(listed(), isNull);
    });
  });

  test('the neighbours keep their names to themselves', () {
    for (final name in ['AlpenTrust', 'Hanse Sign', 'RHEIN-CERT']) {
      expect(() => game.found(name), refused(ApiErrorCode.companyNameTaken));
    }
  });

  group('neighbour certificates', () {
    test('are issued anew with the same key in their last year', () {
      final authorities = testAuthorities(now);
      Authorities at(DateTime time) =>
          renewExpiring(authorities, now: time, random: Random(1));

      expect(at(DateTime.utc(2028, 1, 11, 8)), same(authorities));

      final renewed = at(DateTime.utc(2028, 1, 12, 8));
      for (final slug in ['alpentrust', 'hansesign', 'rheincert']) {
        final before = authorities.neighbours[slug]!;
        final after = renewed.neighbours[slug]!;
        expect(after.certificate.notAfter, DateTime.utc(2030, 1, 12, 8));
        expect(after.certificate.publicKey, before.certificate.publicKey);
        expect(after.certificate.subject, before.certificate.subject);
      }
      expect(renewed.root, authorities.root);
    });

    test('but only in their last 30 days while a game depends on them', () {
      final authorities = testAuthorities(now);
      Authorities at(DateTime time) => renewExpiring(
        authorities,
        now: time,
        random: Random(1),
        gameStored: true,
      );

      expect(at(DateTime.utc(2028, 12, 12, 8)), same(authorities));
      expect(
        at(DateTime.utc(2028, 12, 13, 8))
            .neighbours['hansesign']!
            .certificate
            .notAfter,
        DateTime.utc(2030, 12, 13, 8),
      );
    });
  });
}

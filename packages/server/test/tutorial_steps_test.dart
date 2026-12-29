import 'dart:convert';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/domain/tutorial/checkpoints.dart';
import 'package:trustnet_shared/trustnet_shared.dart'
    hide BasicConstraints, ConnectionCase;

import 'practice_chain.dart';
import 'support.dart';
import 'table.dart';

/// The checkpoints P1 to P6 (Tutorial.md).
void main() {
  late GameTable table;
  late Game game;
  late Company nord;
  late PracticeChain chain;

  setUp(() {
    table = GameTable();
    game = table.game;
    nord = game.found('NordCert');
    chain = PracticeChain(table.now);
  });

  ({List<TutorialFault> faults, List<TutorialNote> notes}) submit(
    TutorialStep step, [
    List<int>? file,
  ]) => game.submitTutorialStep(nord, step, file);

  List<TutorialStep> passed() => game.tutorial.passedSteps(nord);

  Map<TutorialStep, List<int>?> files() => {
    TutorialStep.database: null,
    TutorialStep.keyPair: utf8.encode(chain.publicKey().toPem()),
    TutorialStep.practiceRoot: chain.root().encoded,
    TutorialStep.subCaRequest: chain.request().encoded,
    TutorialStep.subCa: chain.subCa().encoded,
    TutorialStep.serverCertificate: chain.server().encoded,
    TutorialStep.revocation: chain.list([chain.server()]).encoded,
  };

  /// Passes all steps before this one.
  void upTo(TutorialStep step) {
    for (final MapEntry(:key, :value) in files().entries) {
      if (key == step) return;
      expect(submit(key, value).faults, isEmpty, reason: key.name);
    }
  }

  Matcher refused(ApiErrorCode code) =>
      throwsA(isA<Refusal>().having((r) => r.code, 'code', code));

  test('all steps are passed one after the other', () {
    expect(game.tutorial.nextStep(nord), TutorialStep.database);

    upTo(TutorialStep.onboarding);

    expect(passed(), TutorialStep.values.take(7));
    expect(game.tutorial.nextStep(nord), TutorialStep.onboarding);
    expect(game.tutorial.passedCount(nord), 7);
  });

  test('the onboarding counts for a company behind in the tutorial', () {
    final sued = table.join('SuedCert', 'customer');

    expect(game.tutorial.passedSteps(sued), [TutorialStep.onboarding]);
    expect(game.tutorial.passedCount(sued), 1);
    expect(game.tutorial.nextStep(sued), TutorialStep.database);
  });

  test('a step is locked until the one before is passed', () {
    expect(
      () => submit(TutorialStep.keyPair, files()[TutorialStep.keyPair]),
      refused(ApiErrorCode.actionNotPossible),
    );
    upTo(TutorialStep.practiceRoot);
    expect(
      () => submit(TutorialStep.subCa, chain.subCa().encoded),
      refused(ApiErrorCode.actionNotPossible),
    );
  });

  test('the onboarding is not handed in here', () {
    upTo(TutorialStep.onboarding);
    expect(
      () => submit(TutorialStep.onboarding, chain.request().encoded),
      refused(ApiErrorCode.actionNotPossible),
    );
  });

  test('only the database has no file', () {
    expect(
      () => submit(TutorialStep.database, [1]),
      refused(ApiErrorCode.invalidRequest),
    );
    submit(TutorialStep.database);
    expect(
      () => submit(TutorialStep.keyPair),
      refused(ApiErrorCode.invalidRequest),
    );
  });

  test('a private key is refused whatever the step', () {
    for (final step in TutorialStep.values.skip(1)) {
      expect(
        () => submit(step, fixture('key_ca.pem')),
        refused(ApiErrorCode.containsPrivateKey),
      );
    }
  });

  for (final (step, fault) in [
    (TutorialStep.keyPair, TutorialFault.notAPublicKey),
    (TutorialStep.practiceRoot, TutorialFault.notACertificate),
    (TutorialStep.subCaRequest, TutorialFault.notACsr),
    (TutorialStep.subCa, TutorialFault.notACertificate),
    (TutorialStep.serverCertificate, TutorialFault.notACertificate),
    (TutorialStep.revocation, TutorialFault.notARevocationList),
  ]) {
    test('something else than wanted for ${step.name}', () {
      upTo(step);
      final otherFile = step == TutorialStep.keyPair
          ? chain.root().encoded
          : utf8.encode(chain.publicKey().toPem());
      for (final file in [otherFile, utf8.encode('Hallo'), <int>[]]) {
        expect(submit(step, file).faults, [fault]);
      }
      expect(passed(), isNot(contains(step)));
    });
  }

  test('a public key is read as PEM and DER', () {
    upTo(TutorialStep.keyPair);
    expect(
      submit(TutorialStep.keyPair, chain.publicKey().info).faults,
      isEmpty,
    );
  });

  group('faults of the practice root:', () {
    setUp(() => upTo(TutorialStep.practiceRoot));

    List<TutorialFault> faults(Certificate root) =>
        submit(TutorialStep.practiceRoot, root.encoded).faults;

    test('signed by another key', () {
      expect(faults(chain.root(signingKey: 'second')), [
        TutorialFault.notSelfSigned,
      ]);
    });

    test('issued by another name', () {
      expect(faults(chain.subCa()), [TutorialFault.notSelfSigned]);
    });

    test('without the CA template', () {
      expect(faults(chain.root(isCa: false, keyUsage: null)), [
        TutorialFault.notACa,
        TutorialFault.certificateSigningMissing,
      ]);
    });

    test('expired and signed by another key', () {
      expect(
        faults(
          chain.root(
            signingKey: 'second',
            notAfter: table.now.subtract(const Duration(hours: 1)),
          ),
        ),
        [TutorialFault.notSelfSigned, TutorialFault.outsideValidity],
      );
    });
  });

  test('a request with a changed signature', () {
    upTo(TutorialStep.subCaRequest);
    final file = [...chain.request().encoded];
    file.last ^= 1;

    expect(submit(TutorialStep.subCaRequest, file).faults, [
      TutorialFault.requestSignatureInvalid,
    ]);
  });

  group('faults of the sub-CA:', () {
    setUp(() => upTo(TutorialStep.subCa));

    List<TutorialFault> faults(Certificate ca) =>
        submit(TutorialStep.subCa, ca.encoded).faults;

    test('the practice root once more', () {
      expect(faults(chain.root()), [TutorialFault.sameAsRoot]);
      expect(faults(chain.root(serialSeed: 9)), [TutorialFault.sameAsRoot]);
    });

    test('the wrong signer', () {
      expect(faults(chain.subCa(signingKey: 'second')), [
        TutorialFault.wrongIssuer,
      ]);
    });

    test('another key than the request', () {
      expect(faults(chain.subCa(key: 'second')), [
        TutorialFault.notFromRequest,
      ]);
    });

    test('without the CA template, expired and by the wrong signer', () {
      expect(
        faults(
          chain.subCa(
            signingKey: 'second',
            isCa: false,
            keyUsage: null,
            notAfter: table.now.subtract(const Duration(hours: 1)),
          ),
        ),
        [
          TutorialFault.wrongIssuer,
          TutorialFault.notACa,
          TutorialFault.certificateSigningMissing,
          TutorialFault.outsideValidity,
        ],
      );
    });

    test('a practice root that allows no CA below it', () {
      final root = chain.root(pathLength: 0);
      expect(submit(TutorialStep.practiceRoot, root.encoded).faults, isEmpty);
      submit(TutorialStep.subCaRequest, chain.request().encoded);

      expect(faults(chain.subCa()), [TutorialFault.pathLengthExceeded]);
    });
  });

  group('the server certificate', () {
    setUp(() => upTo(TutorialStep.serverCertificate));

    ({List<TutorialFault> faults, List<TutorialNote> notes}) hand(
      Certificate certificate,
    ) => submit(TutorialStep.serverCertificate, certificate.encoded);

    test('may have any host name', () {
      final checked = hand(chain.server());
      expect(checked.faults, isEmpty);
      expect(checked.notes, isEmpty);
    });

    test('gets a note for a name besides the CN', () {
      final checked = hand(
        chain.server(dnsNames: ['www.kunde-mueller.de', 'kunde-mueller.de']),
      );
      expect(checked.faults, isEmpty);
      expect(checked.notes, [TutorialNote.hasFurtherName]);
    });

    test('gets none for the CN that XCA has entered by itself', () {
      expect(
        hand(chain.server(dnsNames: ['WWW.kunde-mueller.de'])).notes,
        isEmpty,
      );
    });

    test('gets none for a CN with an umlaut', () {
      final checked = hand(chain.serverWithUmlaut());
      expect(checked.faults, isEmpty);
      expect(checked.notes, isEmpty);
    });

    test('must have a key usage for TLS, if it has any', () {
      for (final usage in [
        null,
        {KeyUsage.digitalSignature},
        {KeyUsage.keyEncipherment},
      ]) {
        expect(hand(chain.server(keyUsage: usage)).faults, isEmpty);
      }
      expect(hand(chain.server(keyUsage: {KeyUsage.nonRepudiation})).faults, [
        TutorialFault.wrongPurpose,
      ]);
    });

    test('is accepted with a note if its CN is no host name', () {
      final checked = hand(chain.server(name: 'Kunde Müller'));
      expect(checked.faults, isEmpty);
      expect(checked.notes, [TutorialNote.commonNameIsNoHostName]);
    });

    test('must be signed by the sub-CA', () {
      expect(hand(chain.serverOfRoot()).faults, [TutorialFault.wrongIssuer]);
      expect(hand(chain.server(signingKey: 'second')).faults, [
        TutorialFault.wrongIssuer,
      ]);
    });

    test('must be one for a TLS server, and all faults are said', () {
      final checked = hand(
        chain.server(
          name: 'Kunde Müller',
          isCa: true,
          usage: ExtendedKeyUsage.clientAuth,
          notAfter: table.now.subtract(const Duration(hours: 1)),
        ),
      );
      expect(checked.faults, [
        TutorialFault.isCa,
        TutorialFault.wrongPurpose,
        TutorialFault.outsideValidity,
      ]);
      expect(checked.notes, isEmpty);
    });
  });

  group('faults of the revocation list:', () {
    setUp(() => upTo(TutorialStep.revocation));

    test('another CA, another certificate, out of date', () {
      final list = chain.list(
        [chain.server(serialSeed: 77)],
        signingKey: 'second',
        nextUpdate: table.now.subtract(const Duration(hours: 1)),
      );
      expect(submit(TutorialStep.revocation, list.encoded).faults, [
        TutorialFault.wrongIssuer,
        TutorialFault.serverCertificateNotListed,
        TutorialFault.outsideValidity,
      ]);
    });
  });

  group('handing in a passed step again', () {
    setUp(() => upTo(TutorialStep.onboarding));

    test('with the same file changes nothing', () {
      submit(TutorialStep.database);
      submit(TutorialStep.practiceRoot, utf8.encode(chain.root().toPem()));

      expect(passed(), TutorialStep.values.take(7));
    });

    test('with a rejected file changes nothing', () {
      submit(TutorialStep.practiceRoot, chain.root(isCa: false).encoded);

      expect(passed(), TutorialStep.values.take(7));
    });

    test('with a new file opens the later steps again', () {
      submit(TutorialStep.subCaRequest, chain.request(key: 'second').encoded);

      expect(passed(), TutorialStep.values.take(4));
      expect(game.tutorial.nextStep(nord), TutorialStep.subCa);
    });

    test('leaves the onboarding alone', () {
      final sued = table.join('SuedCert', 'customer');
      game
        ..submitTutorialStep(sued, TutorialStep.database, null)
        ..submitTutorialStep(sued, TutorialStep.keyPair, chain.publicKey().info)
        ..submitTutorialStep(
          sued,
          TutorialStep.keyPair,
          chain.publicKey('ca').info,
        );

      expect(game.tutorial.passedSteps(sued), [
        TutorialStep.database,
        TutorialStep.keyPair,
        TutorialStep.onboarding,
      ]);
    });
  });

  group('real files of XCA', () {
    final root = readCertificate(fixture('xca_root.crt'));
    final ca = readCertificate(fixture('xca_company_ca.crt'));

    test('pass as Root and server certificate', () {
      expect(checkPracticeRoot(fixture('xca_root.crt'), now: table.now), root);
      final server = checkServerCertificate(
        fixture('xca_tls_server.crt'),
        root: root,
        ca: ca,
        now: table.now,
      );
      // The template TLS_server copies the CN into the alternative name.
      expect(server.notes, isEmpty);
    });

    test('pass as sub-CA but for the request, which is not at hand', () {
      expect(
        () => checkSubCa(
          fixture('xca_company_ca.crt'),
          root: root,
          request: chain.request(),
          now: table.now,
        ),
        throwsA(
          isA<CheckpointFault>().having((f) => f.faults, 'faults', [
            TutorialFault.notFromRequest,
          ]),
        ),
      );
    });
  });

  group('keys that are not RSA', () {
    final elliptic = readCertificate(fixture('ec.pem')).publicKey;

    for (final (step, file) in <(TutorialStep, List<int> Function())>[
      (TutorialStep.keyPair, () => elliptic.info),
      (TutorialStep.practiceRoot, () => fixture('ec.pem')),
      (TutorialStep.subCaRequest, () => fixture('ec_request.pem')),
      (TutorialStep.subCa, () => chain.subCa(publicKey: elliptic).encoded),
      (
        TutorialStep.serverCertificate,
        () => chain.server(publicKey: elliptic).encoded,
      ),
    ]) {
      test('are the only fault for ${step.name}', () {
        upTo(step);
        expect(submit(step, file()).faults, [TutorialFault.keyNotRsa]);
      });
    }
  });

  test('the steps are open except in the lobby, a round and the end', () {
    void expectClosed() {
      expect(game.tutorialOpen, isFalse);
      expect(
        () => submit(TutorialStep.database),
        refused(ApiErrorCode.actionNotPossible),
      );
      expect(
        () => game.actAtStation(
          nord,
          Station.sign,
          StationAction.start,
          stage: 0,
        ),
        refused(ApiErrorCode.actionNotPossible),
      );
    }

    submit(TutorialStep.database);
    game.apply(GameAction.prepareRounds);
    submit(TutorialStep.database);
    game.apply(GameAction.startRound);
    expectClosed();
    game.apply(GameAction.pauseRound);
    expectClosed();
    game.apply(GameAction.endRound);
    submit(TutorialStep.database);
    game.apply(GameAction.endGame);
    expectClosed();
  });
}

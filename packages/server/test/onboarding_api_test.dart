import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:trustnet_server/application/certificate_details.dart';
import 'package:trustnet_server/domain/game/hex.dart';
import 'package:trustnet_server/domain/pki/pki.dart' show readCertificate;
import 'package:trustnet_shared/trustnet_shared.dart';

import 'pki/support.dart' show opensslSkip;
import 'support.dart';

const _neighbours = ['AlpenTrust', 'HanseSign', 'RheinCert'];

void main() {
  late TestServer server;
  late String token;
  late String console;

  setUp(() async {
    server = TestServer();
    token = (await server.found('NordCert')).token;
    console = (await server.login()).token;
  });

  Future<void> openTutorial() => server.act(console, GameAction.openTutorial);

  Future<CompanyView> onboard() async {
    final signed = await server.submitted(token, fixture('ca_request.pem'));
    return server.confirm(
      token,
      signed.onboarding.issued!.certificate.fingerprint,
    );
  }

  Future<ConsoleView> consoleView() async => ConsoleViewMapper.fromJson(
    await server.get(ApiPaths.console, token: console),
  );

  Future<void> reset() => server.post(ApiPaths.consoleResetOnboarding, {
    'slug': 'nordcert',
  }, token: console);

  test('in the lobby nothing can be submitted yet', () async {
    final view = await server.company(token);

    expect(
      view.onboarding,
      const OnboardingView(
        state: OnboardingState.open,
        submissionPossible: false,
        issued: null,
      ),
    );
    await expectRefusal(
      server.submit(token, fixture('ca_request.pem')),
      409,
      ApiErrorCode.actionNotPossible,
    );
  });

  test('a request is signed and shown with all fields', () async {
    await openTutorial();

    final view = await server.submitted(token, fixture('ca_request.der'));

    expect(view.onboarding.state, OnboardingState.signed);
    expect(view.onboarding.submissionPossible, isTrue);
    final issued = view.onboarding.issued!;
    expect(issued.nameChanged, isFalse);
    expect(issued.root.subject, 'CN=TrustNet Root, O=TrustNet');
    final certificate = issued.certificate;
    expect(certificate.subject, 'CN=NordCert CA, O=NordCert');
    expect(certificate.issuer, issued.root.subject);
    expect(certificate.validFrom, DateTime.utc(2027, 1, 10, 8));
    expect(certificate.validUntil, DateTime.utc(2029, 1, 11, 8));
    expect(certificate.subjectAltNames, isNull);
    expect(
      certificate.basicConstraints,
      const BasicConstraints(isCa: true, pathLength: 0),
    );
    expect(certificate.keyUsage, ['keyCertSign', 'cRLSign']);
    expect(certificate.extendedKeyUsage, isNull);
    expect(certificate.nameConstraints, ['nordcert.trustnet.game']);
    expect(certificate.authorityKeyId, issued.root.subjectKeyId);
    final twentyBytes = RegExp(r'^([0-9A-F]{2}:){19}[0-9A-F]{2}$');
    expect(certificate.subjectKeyId, matches(twentyBytes));
    expect(
      certificate.serialNumber,
      matches(RegExp(r'^([0-9A-F]{2}:){15}[0-9A-F]{2}$')),
    );
    expect(
      certificate.fingerprint,
      matches(RegExp(r'^([0-9A-F]{2}:){31}[0-9A-F]{2}$')),
    );
    expect(certificate.pem, startsWith('-----BEGIN CERTIFICATE-----\n'));
  });

  test('a negative serial number is shown byte for byte', () {
    final certificate = testAuthorities(server.now).root.certificate;
    final serial = certificate.serialNumberBytes;
    final der = Uint8List.fromList(certificate.encoded);
    final at = Iterable<int>.generate(der.length).firstWhere(
      (i) =>
          Iterable<int>.generate(serial.length)
              .every((j) => der[i + j] == serial[j]),
    );
    der[at] |= 0x80;

    final shown = certificateDetails(readCertificate(der)).serialNumber;

    expect(shown, hexWithColons(der.sublist(at, at + serial.length)));
  });

  test('confirming the import makes the company operational', () async {
    await openTutorial();

    final view = await onboard();

    expect(view.onboarding.state, OnboardingState.completed);
    expect(view.onboarding.submissionPossible, isFalse);
    expect(view.onboarding.issued, isNull);
    expect((await server.projection()).companies, const [
      CompanySummary(name: 'NordCert', operational: true, tutorialPassed: 1),
    ]);
  });

  test('a teammate confirming an outdated certificate is refused', () async {
    await openTutorial();
    final first = await server.submitted(token, fixture('ca_request.pem'));
    await server.submitted(token, fixture('ca_request.pem'));

    await expectRefusal(
      server.send(
        'POST',
        ApiPaths.confirmCaImport,
        body: jsonEncode({
          'fingerprint': first.onboarding.issued!.certificate.fingerprint,
        }),
        token: token,
      ),
      409,
      ApiErrorCode.actionNotPossible,
    );
  });

  test('refused files are answered with their reason', () async {
    await openTutorial();

    for (final (file, code) in [
      (fixture('key_ca.pem'), ApiErrorCode.containsPrivateKey),
      (fixture('private.p12'), ApiErrorCode.containsPrivateKey),
      (fixture('ca.pem'), ApiErrorCode.notACsr),
      (fixture('ec_request.pem'), ApiErrorCode.csrKeyUnsuitable),
    ]) {
      await expectRefusal(server.submit(token, file), 400, code);
    }
  });

  test('a body that is too long or no Base64 is not read', () async {
    await openTutorial();

    for (final body in [
      jsonEncode({'content': 'A' * 200000}),
      jsonEncode({'content': '%%%'}),
      jsonEncode({'content': 7}),
    ]) {
      await expectRefusal(
        server.send('POST', ApiPaths.submitCaRequest, body: body, token: token),
        400,
        ApiErrorCode.invalidRequest,
      );
    }
    await expectRefusal(
      server.handlePostBytes(
        ApiPaths.submitCaRequest,
        List.filled(200000, 0x20),
      ),
      400,
      ApiErrorCode.invalidRequest,
    );
  });

  test('every step of the onboarding needs the token', () async {
    for (final (method, path) in [
      ('POST', ApiPaths.submitCaRequest),
      ('POST', ApiPaths.confirmCaImport),
      ('GET', ApiPaths.directory),
    ]) {
      await expectRefusal(
        server.send(
          method,
          path,
          body: method == 'GET'
              ? null
              : jsonEncode({'content': '', 'fingerprint': ''}),
          token: console,
        ),
        401,
        ApiErrorCode.unauthorized,
      );
    }
  });

  test('changes are announced, refused requests are not', () async {
    await openTutorial();
    var changes = 0;
    final subscription = server.service.changes.listen((_) => changes++);
    addTearDown(subscription.cancel);

    await server.submit(token, fixture('ca.pem'));
    final signed = await server.submitted(token, fixture('ca_request.pem'));
    await server.confirm(
      token,
      signed.onboarding.issued!.certificate.fingerprint,
    );
    await reset();
    await pumpEventQueue();

    expect(changes, 3);
  });

  test('a submission after the time is up ends the round aloud', () async {
    await server.act(console, GameAction.skipTutorial);
    await server.act(console, GameAction.startRound);
    var changes = 0;
    final subscription = server.service.changes.listen((_) => changes++);
    addTearDown(subscription.cancel);
    server.now = server.now.add(const Duration(minutes: 12));

    await server.submit(token, fixture('ca.pem'));
    await pumpEventQueue();

    expect(changes, 1);
  });

  test('the directory marks the own company among all others', () async {
    await openTutorial();
    await onboard();

    final directory = await server.directory(token);

    expect(directory.root.subject, 'CN=TrustNet Root, O=TrustNet');
    expect(
      [for (final entry in directory.companies) (entry.name, entry.own)],
      [
        ('AlpenTrust', false),
        ('HanseSign', false),
        ('NordCert', true),
        ('RheinCert', false),
      ],
    );
    expect(directory.companies.first.namespace, 'alpentrust.trustnet.game');
  });

  test('the console sees devices and resets the onboarding', () async {
    await openTutorial();
    await server.join((await server.company(token)).joinCode);
    await onboard();

    var company = (await consoleView()).companies.single;
    expect(company.deviceCount, 2);
    expect(company.operational, isTrue);
    expect(company.onboardingResettable, isTrue);

    await reset();

    company = (await consoleView()).companies.single;
    expect(company.operational, isFalse);
    expect(company.onboardingResettable, isFalse);
    expect(
      (await server.company(token)).onboarding.state,
      OnboardingState.open,
    );
  });

  test('a reset is refused for unknown companies and in a round', () async {
    await openTutorial();
    await onboard();
    await expectRefusal(
      server.send(
        'POST',
        ApiPaths.consoleResetOnboarding,
        body: jsonEncode({'slug': 'alpentrust'}),
        token: console,
      ),
      400,
      ApiErrorCode.unknownCompany,
    );
    await server.act(console, GameAction.prepareRounds);
    await server.act(console, GameAction.startRound);

    await expectRefusal(
      server.send(
        'POST',
        ApiPaths.consoleResetOnboarding,
        body: jsonEncode({'slug': 'nordcert'}),
        token: console,
      ),
      409,
      ApiErrorCode.notDuringRound,
    );
    await expectRefusal(
      server.send(
        'POST',
        ApiPaths.consoleResetOnboarding,
        body: jsonEncode({'slug': 'nordcert'}),
        token: token,
      ),
      401,
      ApiErrorCode.unauthorized,
    );
  });

  group('secrecy', () {
    /// Every answer a company, the console and the projection can get.
    Future<List<String>> answers() async {
      final signed = await server.submit(token, fixture('ca_request.pem'));
      final signedBody = await signed.readAsString();
      final fingerprint = CompanyViewMapper.fromJson(signedBody)
          .onboarding
          .issued!
          .certificate
          .fingerprint;
      return [
        signedBody,
        await server.post(ApiPaths.confirmCaImport, {
          'fingerprint': fingerprint,
        }, token: token),
        await server.get(ApiPaths.company, token: token),
        await server.get(ApiPaths.directory, token: token),
        await server.get(ApiPaths.console, token: console),
        await server.get(ApiPaths.projection),
      ];
    }

    test('no answer holds a private key', () async {
      await openTutorial();
      // The key as it would show as PEM, Base64 or numbers.
      final secrets = [
        'PRIVATE KEY',
        for (final name in ['root', 'other_ca', 'second', 'other_root'])
          ...() {
            final bytes = fixtureKey(name).encoded;
            // Past the public numbers at the start, on a Base64 boundary.
            final private = bytes.sublist((bytes.length - 300) ~/ 3 * 3);
            return [
              base64.encode(private).substring(4, 44),
              private
                  .take(20)
                  .map((b) => b.toRadixString(16).padLeft(2, '0'))
                  .join(':')
                  .toUpperCase(),
            ];
          }(),
      ];

      for (final answer in await answers()) {
        for (final secret in secrets) {
          expect(answer, isNot(contains(secret)));
        }
      }
    });

    test('projection and console never name a neighbour', () async {
      await openTutorial();
      await answers();

      for (final answer in [
        await server.get(ApiPaths.projection),
        await server.get(ApiPaths.console, token: console),
        await server.get(ApiPaths.company, token: token),
      ]) {
        for (final neighbour in _neighbours) {
          expect(
            answer.toLowerCase(),
            isNot(contains(neighbour.toLowerCase())),
          );
        }
      }
    });

    test(
      'the directory gives no hint which companies are neighbours',
      () async {
        await openTutorial();
        await onboard();

        final json = jsonDecode(
          await server.get(ApiPaths.directory, token: token),
        ) as Map<String, Object?>;
        final entries = (json['companies']! as List)
            .cast<Map<String, Object?>>();

        Set<String> shape(Map<String, Object?> entry) => {
          ...entry.keys,
          for (final MapEntry(:key, :value)
              in (entry['certificate']! as Map<String, Object?>).entries)
            '$key:${value == null}',
        };
        for (final entry in entries) {
          expect(
            shape(entry),
            shape(entries.first),
            reason: '${entry['name']}',
          );
        }
      },
    );
  });

  test('OpenSSL accepts what the onboarding hands out', () async {
    await openTutorial();
    final signed = await server.submitted(token, fixture('ca_request.pem'));
    final issued = signed.onboarding.issued!;
    await server.confirm(token, issued.certificate.fingerprint);
    final folder = Directory.systemTemp.createTempSync('onboarding');
    addTearDown(() => folder.deleteSync(recursive: true));
    String file(String name, String pem) =>
        (File('${folder.path}/$name')..writeAsStringSync(pem)).path;
    final directory = await server.directory(token);

    final root = file('root.pem', issued.root.pem);
    final companies = [
      for (final (index, entry) in directory.companies.indexed)
        file('company$index.pem', entry.certificate.pem),
    ];
    // OpenSSL checks against the real clock unless told the game's time.
    final attime = '${server.now.millisecondsSinceEpoch ~/ 1000}';
    final result = Process.runSync('openssl', [
      'verify',
      '-x509_strict',
      '-attime',
      attime,
      '-CAfile',
      root,
      ...companies,
    ]);

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(
      directory.companies.singleWhere((entry) => entry.own).certificate,
      issued.certificate,
    );
  }, skip: opensslSkip);
}

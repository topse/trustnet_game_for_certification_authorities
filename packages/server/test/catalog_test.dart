import 'dart:io';
import 'dart:math';

import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/defect_texts.dart';
import 'package:trustnet_server/domain/catalog/requests.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/domain/scenario/customer.dart';
import 'package:trustnet_server/domain/scenario/request.dart';

import 'pki/support.dart' show opensslSkip;
import 'support.dart';

void main() {
  final now = DateTime.utc(2027, 1, 11, 8);
  final customer = drawCustomers(
    namespace: 'nordcert.trustnet.game',
    random: Random(1),
  ).first;
  final request = buildRequest(
    entry: a1,
    host: (customer: customer, hostName: 'shop.${customer.subtree}'),
    key: fixtureKey('customer'),
  );

  test('A1 can be answered with a certificate without any defect', () {
    final authorities = testAuthorities(now);
    final ca = issueCompanyCa(
      name: 'NordCert',
      slug: 'nordcert',
      publicKey: fixtureKey('ca').publicKey,
      root: authorities.root,
      now: now,
      random: Random(2),
    );

    expect(
      checkCertificate(
        cert: signRequest(request.csr.toPem(), now: now),
        presentedChain: const [],
        directory: DirectorySnapshot(
          root: authorities.root.certificate,
          companies: [
            DirectoryCompany(
              caCertificate: ca,
              namespace: 'nordcert.trustnet.game',
            ),
          ],
        ),
        purpose: request.purpose,
        now: now,
        request: RequestContext(
          subtree: customer.subtree,
          coverLetterNames: [request.hostName],
        ),
      ),
      isEmpty,
    );
  });

  test('OpenSSL accepts the CSR of A1', () {
    final folder = Directory.systemTemp.createTempSync('a1');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/request.pem')
      ..writeAsStringSync(request.csr.toPem());

    final result = Process.runSync('openssl', [
      'req',
      '-in',
      file.path,
      '-noout',
      '-verify',
      '-text',
    ]);

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect('${result.stdout}${result.stderr}', contains('verify OK'));
    expect(result.stdout, contains('DNS:${request.hostName}'));
  }, skip: opensslSkip);

  const host = 'shop.mueller.nordcert.trustnet.game';

  String text(Defect defect, List<String> names, {String? otherSigner}) =>
      defectText(
        defect,
        purpose: Purpose.tlsClient,
        names: names,
        hostName: host,
        subtree: 'mueller.nordcert.trustnet.game',
        namespace: 'nordcert.trustnet.game',
        otherSigner: otherSigner,
      );

  test('every defect has a text and the round its rule comes in', () {
    final texts = [
      for (final defect in Defect.values) text(defect, ['a.example']),
    ];

    expect(texts.toSet(), hasLength(Defect.values.length));
    expect(Defect.values.map(effectiveFromRound), [
      1, 1, 2, 2, 2, 3, 3, 3, 4, 1, //
    ]);
  });

  test('NAMENSRAUM names every name outside and whose namespace it is', () {
    const names = ['a.example', host, 'b.example', 'a.example'];

    expect(
      text(Defect.namespace, names),
      'Der Name a.example liegt nicht im Namensraum eurer Firma. '
      'Der Name b.example liegt nicht im Namensraum eurer Firma.',
    );
    expect(
      text(Defect.namespace, ['a.example'], otherSigner: 'SuedCert'),
      'Der Name a.example liegt nicht im Namensraum von SuedCert, deren CA '
      'unterschrieben hat.',
    );
  });

  test('NAME_KUNDE says all that is wrong with the names', () {
    expect(
      text(Defect.customerName, [
        'www.weber.nordcert.trustnet.game',
        'mail.mueller.nordcert.trustnet.game',
      ]),
      'Der Name www.weber.nordcert.trustnet.game gehört nicht dem '
      'Antragsteller. '
      'Der Name mail.mueller.nordcert.trustnet.game steht nicht im '
      'Anschreiben. '
      'Der beantragte Name $host fehlt im Zertifikat.',
    );
    expect(
      text(Defect.customerName, [host, 'www.example.org']),
      'Der Name www.example.org gehört nicht dem Antragsteller.',
    );
  });
}

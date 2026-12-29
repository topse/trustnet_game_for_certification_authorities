import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show ContentField, SideTaskKind, SignedContent;

import '../catalog/requests.dart';
import '../game/authorities.dart';
import '../game/hex.dart';
import '../game/namespace.dart';
import '../pki/pki.dart';
import '../scenario/connection.dart';
import '../scenario/customer.dart';
import 'side_task_type.dart';

/// Katalog §8, SA6.
class FindOriginal implements SideTaskType {
  const FindOriginal();

  @override
  SideTaskKind get kind => SideTaskKind.findOriginal;

  @override
  int get minRound => 1;

  @override
  String get title => 'Original finden';

  @override
  SideTaskInstance build(SideTaskContext context) {
    final SideTaskContext(:authorities, :now, :random) = context;
    final (name: _, :slug) =
        neighbourCompanies[random.nextInt(neighbourCompanies.length)];
    final ca = authorities.neighbours[slug]!;
    final customer = drawCustomers(
      namespace: namespaceOf(slug),
      random: random,
    ).first;
    final prefix = a1.hostPrefixes[random.nextInt(a1.hostPrefixes.length)];
    final hostName = '$prefix.${customer.subtree}';
    // The key at hand stands in: generating one takes too long.
    final certificate = certifiedBy(
      ca,
      hostName: hostName,
      customer: customer,
      key: authorities.sampleChain.server.key,
      now: now,
      random: random,
    ).certificate;
    final steps = signatureSteps(certificate, ca.certificate);
    final otherName = _changed(hostName, customer.slug, random);
    final genuine = (
      content: _contentOf(
        certificate,
        hostName,
        genuineName: hostName,
        caRight: 'Nein',
      ),
      checksum: steps.digestOfContent,
    );
    final contents = [
      genuine,
      (
        content: _contentOf(
          certificate,
          hostName,
          genuineName: hostName,
          caRight: 'Ja',
        ),
        checksum: digestWithCaRight(certificate),
      ),
      (
        content: _contentOf(
          certificate,
          otherName,
          genuineName: hostName,
          caRight: 'Nein',
        ),
        checksum: digestWithName(certificate, hostName, otherName),
      ),
    ]..shuffle(random);
    return SideTaskInstance(
      task:
          'Zu dieser Signatur gehört nur einer der drei Inhalte. Finde ihn an '
          'der Werkbank.',
      board: SignedContents(
        issuer: ca.certificate,
        signature: certificate.signature,
        signedChecksum: steps.digestFromSignature!,
        contents: contents,
      ),
      choices: [contents.length],
      start: const [null],
      solution: [contents.indexOf(genuine)],
      notes: const [null],
      explanation:
          'Nur beim echten Inhalt stimmt die Prüfsumme mit der aus der Signatur '
          'überein. Schon ein geändertes Zeichen ergibt eine völlig andere '
          'Prüfsumme.',
    );
  }

  /// The [hostName] with another letter somewhere in the customer's [slug].
  static String _changed(String hostName, String slug, Random random) {
    final at = hostName.indexOf('.') + 1 + random.nextInt(slug.length);
    final letters = [
      for (final letter in 'abcdefghijklmnopqrstuvwxyz'.split(''))
        if (letter != hostName[at]) letter,
    ];
    return hostName.replaceRange(
      at,
      at + 1,
      letters[random.nextInt(letters.length)],
    );
  }

  static SignedContent _contentOf(
    Certificate certificate,
    String hostName, {
    required String genuineName,
    required String caRight,
  }) => SignedContent(
    fields: [
      for (final (label, value) in [
        ('Inhaber', '${certificate.subject}'.replaceAll(genuineName, hostName)),
        ('Aussteller', '${certificate.issuer}'),
        ('Seriennummer', hexWithColons(certificate.serialNumberBytes)),
        ('Gültig ab', _date(certificate.notBefore)),
        ('Gültig bis', _date(certificate.notAfter)),
        ('DNS-Name', hostName),
        ('CA', caRight),
        ('Schlüssel', hexWithColons(certificate.publicKey.keyIdentifier)),
      ])
        ContentField(label: label, value: value),
    ],
  );

  static String _date(DateTime time) {
    final utc = time.toUtc();
    String two(int number) => '$number'.padLeft(2, '0');
    return '${two(utc.day)}.${two(utc.month)}.${utc.year}';
  }
}

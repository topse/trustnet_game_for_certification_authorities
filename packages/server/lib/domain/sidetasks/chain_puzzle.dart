import 'package:trustnet_shared/trustnet_shared.dart' show SideTaskKind;

import '../catalog/requests.dart';
import '../game/authorities.dart';
import '../game/namespace.dart';
import '../pki/pki.dart';
import '../scenario/connection.dart';
import '../scenario/customer.dart';
import 'side_task_type.dart';

/// Katalog §8, SA1.
class ChainPuzzle implements SideTaskType {
  const ChainPuzzle();

  @override
  SideTaskKind get kind => SideTaskKind.chainPuzzle;

  @override
  int get minRound => 1;

  @override
  String get title => 'Kette legen';

  @override
  SideTaskInstance build(SideTaskContext context) {
    final SideTaskContext(:authorities, :now, :random) = context;
    final [own, other, _] = [...neighbourCompanies]..shuffle(random);
    final ca = authorities.neighbours[own.slug]!;
    final root = authorities.root.certificate;
    final customer = drawCustomers(
      namespace: namespaceOf(own.slug),
      random: random,
    ).first;
    final prefix = a1.hostPrefixes[random.nextInt(a1.hostPrefixes.length)];
    // The keys at hand stand in: generating one takes too long.
    final certificate = certifiedBy(
      ca,
      hostName: '$prefix.${customer.subtree}',
      customer: customer,
      key: authorities.sampleChain.server.key,
      now: now,
      random: random,
    ).certificate;
    final forgedCa = buildCaCertificate(
      subject: ca.certificate.subject,
      publicKey: authorities.foreignCa.key.publicKey,
      // Named like the real issuer, so that reading alone does not help.
      issuer: root.subject,
      signingKey: authorities.foreignRoot.key,
      namespace: namespaceOf(own.slug),
      notBefore: ca.certificate.notBefore,
      notAfter: ca.certificate.notAfter,
      random: random,
    );
    final forgedRoot = buildRootCertificate(
      name: root.subject,
      key: authorities.foreignRoot.key,
      notBefore: root.notBefore,
      notAfter: root.notAfter,
      random: random,
    );
    final cards = [
      ca.certificate,
      root,
      forgedCa,
      authorities.neighbours[other.slug]!.certificate,
      forgedRoot,
    ]..shuffle(random);
    return SideTaskInstance(
      task:
          'Dieses Zertifikat soll bis zum Vertrauensanker zurückverfolgt '
          'werden. Lege die richtige Karte in das Feld „ausgestellt von“ und '
          'die richtige in das Feld „Vertrauensanker“.',
      board: ChainCards(certificate: certificate, cards: cards),
      choices: List.filled(2, cards.length),
      start: const [null, null],
      solution: [cards.indexOf(ca.certificate), cards.indexOf(root)],
      notes: [
        'Nur mit dem Schlüssel aus der echten Karte der ${own.name} CA passt '
            'die Signatur. Die zweite Karte mit diesem Namen hat einen anderen '
            'Schlüssel und ist von der falschen Root unterschrieben.',
        'Die Signatur der ${own.name} CA passt nur zur echten TrustNet Root. '
            'Die zweite Karte mit diesem Namen trägt einen fremden Schlüssel.',
      ],
      explanation:
          'Zwei Karten trugen die richtigen Namen und waren trotzdem falsch. '
          'Den Unterschied zeigt nur die Signaturprüfung – oder der '
          'Fingerabdruck im Verzeichnis.',
    );
  }
}

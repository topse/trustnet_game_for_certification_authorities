import 'package:trustnet_shared/trustnet_shared.dart'
    show SideTaskKind, TreeBoard, TreeNode;

import '../catalog/requests.dart';
import '../game/authorities.dart';
import '../game/namespace.dart';
import '../scenario/customer.dart';
import 'side_task_type.dart';

const _trusted = 0;
const _lost = 1;

/// Katalog §8, SA8.
class BlastRadius implements SideTaskType {
  const BlastRadius();

  @override
  SideTaskKind get kind => SideTaskKind.blastRadius;

  @override
  int get minRound => 4;

  @override
  String get title => 'Schadensradius';

  @override
  SideTaskInstance build(SideTaskContext context) {
    final random = context.random;
    final nodes = [const TreeNode(name: 'TrustNet Root', parent: null)];
    final cas = <int>[];
    final customers = <int>[];
    for (final (:name, :slug) in [...neighbourCompanies]..shuffle(random)) {
      final ca = nodes.length;
      cas.add(ca);
      nodes.add(TreeNode(name: companyCaName(name), parent: 0));
      final drawn = drawCustomers(namespace: namespaceOf(slug), random: random);
      for (final customer in drawn.take(2 + random.nextInt(2))) {
        final prefix = a1.hostPrefixes[random.nextInt(a1.hostPrefixes.length)];
        customers.add(nodes.length);
        nodes.add(TreeNode(name: '$prefix.${customer.subtree}', parent: ca));
      }
    }
    final ofCa = random.nextBool();
    final candidates = ofCa ? cas : customers;
    final stolen = candidates[random.nextInt(candidates.length)];
    return SideTaskInstance(
      task: 'Markiere alles, dem man jetzt nicht mehr trauen kann.',
      board: PlainBoard(
        TreeBoard(
          incident:
              'Der private Schlüssel von ${nodes[stolen].name} wurde gestohlen.',
          nodes: nodes,
        ),
      ),
      choices: List.filled(nodes.length, 2),
      start: List.filled(nodes.length, _trusted),
      solution: [
        for (final (index, node) in nodes.indexed)
          index == stolen || node.parent == stolen ? _lost : _trusted,
      ],
      notes: List.filled(nodes.length, null),
      explanation: ofCa
          ? 'Wer den Schlüssel einer Zertifizierungsstelle hat, kann in ihrem '
                'Namen beliebige Zertifikate ausstellen. Deshalb ist alles '
                'darunter wertlos – auch die Zertifikate, die ehrlich '
                'ausgestellt wurden.'
          : 'Der Schlüssel eines Kunden betrifft nur dessen eigenes Zertifikat. '
                'Die Zertifizierungsstelle und die anderen Kunden bleiben '
                'vertrauenswürdig.',
    );
  }
}

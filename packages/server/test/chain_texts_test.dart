import 'package:test/test.dart';
import 'package:trustnet_server/application/case_resolution.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_shared/trustnet_shared.dart'
    show Decision, Difficulty, GameAction;

import 'table.dart';

/// What stands at each certificate of the chain picture (Katalog §6).
void main() {
  const noWay = 'Dieses Zertifikat führt nicht zur TrustNet Root.';
  const notItsIssuer =
      'als Aussteller, wurde aber nicht mit dessen Schlüssel signiert.';

  /// The boxes of an attack on the customer of the [owner], a CA name.
  List<(String, List<String>)> expected(
    GateAttack attack, {
    required bool disguised,
    required String target,
    required String owner,
    required String between,
  }) => switch (attack) {
    GateAttack.foreignRoot when disguised => [
      (target, []),
      (
        'TrustNet Services CA',
        [noWay, 'Dieses Zertifikat nennt TrustNet Root $notItsIssuer'],
      ),
      ('TrustNet Root', []),
    ],
    GateAttack.foreignRoot => [
      (target, []),
      ('SecureSign CA', [noWay]),
    ],
    GateAttack.forgedIssuer => [
      (target, [noWay, 'Dieses Zertifikat nennt $owner $notItsIssuer']),
      (owner, []),
      ('TrustNet Root', []),
    ],
    GateAttack.customerAsIssuer when disguised => [
      (target, []),
      (between, []),
      (
        owner,
        [
          'Diese Zertifizierungsstelle durfte keine weitere '
              'Zertifizierungsstelle ausstellen.',
        ],
      ),
      ('TrustNet Root', []),
    ],
    GateAttack.customerAsIssuer => [
      (target, []),
      (
        between,
        [
          'Dieses Zertifikat gehört keiner Zertifizierungsstelle, hat aber ein '
              'anderes ausgestellt.',
        ],
      ),
      (owner, []),
      ('TrustNet Root', []),
    ],
    _ => throw ArgumentError.value(attack),
  };

  void expectBoxes(
    Assessment assessment,
    GateAttack attack, {
    required bool disguised,
  }) {
    final connection = assessment.connection;
    final boxes = connectionResolution(assessment).chain!.boxes;
    final wanted = expected(
      attack,
      disguised: disguised,
      target: connection.target,
      owner: '${connection.owner.name} CA',
      between: connection.sentAlong.subject.commonName!,
    );
    expect(boxes.map((box) => box.name), wanted.map((box) => box.$1));
    expect(boxes.map((box) => box.defects), wanted.map((box) => box.$2));
  }

  for (final difficulty in [Difficulty.normal, Difficulty.hard]) {
    for (final attack in [
      GateAttack.foreignRoot,
      GateAttack.forgedIssuer,
      GateAttack.customerAsIssuer,
    ]) {
      final disguised = difficulty == Difficulty.hard;

      test('${attack.id} at a gate, ${difficulty.name}', () {
        final table = GameTable(config: onlyAttacks);
        final nord = table.join('NordCert', 'ca');
        table
          ..start()
          ..goTo(3, difficulty: difficulty);
        ConnectionCase? shown() => table
            .connections(nord)
            .where((c) => (c.source as AttackSource).attack == attack)
            .firstOrNull;
        while (shown() == null) {
          table.repeatRound();
        }

        final verdict = table.judge(nord, shown()!, Decision.trust);

        expectBoxes(verdict.assessment, attack, disguised: disguised);
      });

      test('${attack.id} on the projection, ${difficulty.name}', () {
        final table = GameTable(config: onlyAttacks)..join('NordCert', 'ca');
        table
          ..start()
          ..goTo(2, difficulty: difficulty)
          ..game.apply(GameAction.endRound);

        expectBoxes(
          table.game.exampleConnection(attack),
          attack,
          disguised: disguised,
        );
      });
    }
  }
}

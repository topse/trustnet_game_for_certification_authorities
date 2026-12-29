import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart' show Decision, Difficulty;

import 'table.dart';

/// A genuine certificate never comes twice, so a host name of a pupils' company
/// that comes back to a gate would be a sure attack (Spielregeln §4.4).
void main() {
  const mixed = CaseShares(
    counterAttack: 0,
    gateAttack: 50,
    gateStudent: 50,
    gateNeighbour: 0,
  );
  const config = GameConfig(
    shares: LevelShares(easy: mixed, normal: mixed, hard: mixed),
    // So that a name is not kept away by this limit.
    maxPresentations: 100,
    // Trusting attacks must not end the game.
    trust: TrustValues(attackTrusted: 0),
  );

  test('no pupils\' host name comes to a gate twice in a game', () {
    var genuine = 0;
    var attacks = 0;
    // Genuine certificates that were there when their name was used up.
    var keptAway = 0;
    var neighboursInstead = 0;
    for (var seed = 1; seed <= 12; seed++) {
      final table = GameTable(config: config, seed: seed);
      final companies = [
        table.join('NordCert', 'ca'),
        table.join('SuedCert', 'customer'),
      ];
      table.start();
      final shown = {for (final company in companies) company: <String>[]};
      final byAttack = {for (final company in companies) company: <String>{}};
      final recorded = <String>{};
      void look() {
        for (final company in companies) {
          for (final connection in table.connections(company)) {
            if (!recorded.add(connection.id)) continue;
            final ofPupils = companies.any(
              (c) => namesLieWithin([connection.target], c.namespace),
            );
            if (!ofPupils) {
              if (connection.source is AttackSource) neighboursInstead++;
              continue;
            }
            shown[company]!.add(connection.target);
            if (connection.source is AttackSource) {
              attacks++;
              byAttack[company]!.add(connection.target);
            } else {
              genuine++;
            }
          }
        }
      }

      for (var i = 0; i < 45; i++) {
        look();
        for (final company in companies) {
          for (final request in table.requests(company)) {
            table.upload(company, of: request);
          }
          for (final connection in table.connections(company)) {
            table.judge(company, connection, Decision.trust);
          }
        }
        table.wait(const Duration(seconds: 5));
        look();
        // Through all rounds, the last one again and again.
        if (i % 15 == 14 && table.game.status.round!.number < 3) {
          table.goTo(
            table.game.status.round!.number + 1,
            difficulty: Difficulty.values[seed % 3],
          );
        } else {
          table.repeatRound();
        }
      }

      for (final company in companies) {
        final names = shown[company]!;
        expect(names.toSet(), hasLength(names.length), reason: 'seed $seed');
        final other = companies.firstWhere((c) => c != company);
        keptAway += table
            .issued(other)
            .where(
              (issued) =>
                  byAttack[company]!.contains(issued.answered.request.hostName),
            )
            .length;
      }
    }

    // Both kinds, both orders and running out of names have been there.
    expect(genuine, greaterThan(100));
    expect(attacks, greaterThan(100));
    expect(keptAway, greaterThan(50));
    expect(neighboursInstead, greaterThan(50));
  });
}

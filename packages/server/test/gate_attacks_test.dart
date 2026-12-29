import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/catalog/customers.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart'
    show Decision, Difficulty, RejectionReason;

import 'pki/profile.dart';
import 'support.dart';
import 'table.dart';

/// The attacks at the gate as Katalog §5 describes them.
void main() {
  const neighbours = ['alpentrust', 'hansesign', 'rheincert'];
  late GameTable table;
  late Company nord;

  /// Two connections of each attack at least.
  Map<GateAttack, List<ConnectionCase>> play(Difficulty difficulty) {
    table = GameTable(config: onlyAttacks);
    nord = table.join('NordCert', 'ca');
    table
      ..join('SuedCert', 'customer')
      ..start()
      ..goTo(4, difficulty: difficulty);
    final seen = <GateAttack, List<ConnectionCase>>{};
    for (var i = 0; i < 30; i++) {
      for (final connection in table.connections(nord)) {
        final source = connection.source as AttackSource;
        expect(
          table.check(connection),
          source.defects,
          reason: '${source.attack.id} ${difficulty.name}',
        );
        seen.putIfAbsent(source.attack, () => []).add(connection);
      }
      table.repeatRound();
    }
    return seen;
  }

  DirectoryListing owner(ConnectionCase connection) =>
      table.game.directory.singleWhere(
        (listing) => namesLieWithin([connection.target], listing.namespace),
      );

  Certificate caOf(ConnectionCase connection) => owner(connection).certificate;

  for (final difficulty in [Difficulty.normal, Difficulty.hard]) {
    group('${difficulty.name}:', () {
      final disguised = difficulty == Difficulty.hard;
      late Map<GateAttack, List<ConnectionCase>> attacks;
      setUp(() => attacks = play(difficulty));

      test('all have exactly the defects of the catalog', () {
        expect(attacks.keys, unorderedEquals(GateAttack.values));
      });

      test('K2 disguised bears the names of the TrustNet', () {
        for (final k2 in attacks[GateAttack.foreignRoot]!) {
          final ca = k2.sentAlong;
          final root = table.game.rootCertificate;
          expect(
            ca.subject.commonName,
            disguised ? 'TrustNet Services CA' : 'SecureSign CA',
          );
          expect(ca.issuer == root.subject, disguised);
          expect(
            '${ca.extensions.authorityKeyId}' ==
                '${root.extensions.subjectKeyId}',
            disguised,
          );
          expect(verifySignature(ca, root.publicKey), isFalse);
          expect(verifySignature(k2.certificate, ca.publicKey), isTrue);
        }
      });

      test('Z2, Z4, N5 and S2 come with the real CA of a neighbour', () {
        for (final attack in [
          GateAttack.caRight,
          GateAttack.wrongPurpose,
          GateAttack.wrongTarget,
          GateAttack.revoked,
        ]) {
          for (final connection in attacks[attack]!) {
            expect(neighbours, contains(owner(connection).slug));
            expect(connection.sentAlong, caOf(connection));
          }
        }
      });

      test('Z2 differs from XCA\'s template in the CA right only', () {
        final xca = profileOf(readCertificate(fixture('xca_tls_server.crt')));
        final z2 = attacks[GateAttack.caRight]!.first.certificate;

        expect(z2.extensions.basicConstraints!.isCa, isTrue);
        expect(z2.extensions.keyUsage, {
          KeyUsage.digitalSignature,
          KeyUsage.nonRepudiation,
          KeyUsage.keyEncipherment,
          KeyUsage.keyAgreement,
          KeyUsage.keyCertSign,
        });
        _expectSameBut(profileOf(z2), xca, ['2.5.29.19', '2.5.29.15']);
      });

      test('Z4 differs from XCA\'s template in the purpose only', () {
        final xca = profileOf(readCertificate(fixture('xca_tls_server.crt')));
        final z4 = attacks[GateAttack.wrongPurpose]!.first.certificate;

        expect(z4.extensions.extendedKeyUsage, {ExtendedKeyUsage.clientAuth});
        _expectSameBut(profileOf(z4), xca, ['2.5.29.37']);
      });

      test('Z3 is signed by another customer of the same neighbour', () {
        for (final z3 in attacks[GateAttack.customerAsIssuer]!) {
          final between = z3.sentAlong;
          expect(z3.certificate.issuer, between.subject);
          expect(verifySignature(z3.certificate, between.publicKey), isTrue);
          expect(verifySignature(between, caOf(z3).publicKey), isTrue);
          expect(between.extensions.basicConstraints!.isCa, disguised);
          expect(
            between.extensions.keyUsage!.contains(KeyUsage.keyCertSign),
            disguised,
          );
          expect(
            _customerOf(between.subject.commonName!),
            isNot(_customerOf(z3.target)),
          );
          expect(
            namesLieWithin([between.subject.commonName!], owner(z3).namespace),
            isTrue,
          );
        }
      });

      test('N5 is about another customer, disguised a name like the real '
          'one', () {
        for (final n5 in attacks[GateAttack.wrongTarget]!) {
          final certified = n5.certificate.subject.commonName!;
          final (prefix, slug) = _parts(n5.target);
          final (otherPrefix, otherSlug) = _parts(certified);
          expect(otherSlug, isNot(slug));
          if (!disguised) continue;
          expect(otherPrefix, prefix);
          expect(otherSlug, confusableSlugs[slug]);
          expect(
            n5.certificate.subject.organization,
            customerCatalog.singleWhere((c) => c.slug == slug).name,
          );
        }
      });

      test('N6 is certified by a neighbour that is not responsible', () {
        for (final n6 in attacks[GateAttack.foreignNamespace]!) {
          final issuer = table.game.directory.singleWhere(
            (listing) => listing.certificate == n6.sentAlong,
          );
          expect(neighbours, contains(issuer.slug));
          expect(issuer.slug, isNot(owner(n6).slug));
          expect(owner(n6).slug, isNot(nord.slug));
          expect(n6.issuer.name, issuer.name);
        }
      });
    });
  }

  test('N6 also uses names of a pupils\' company while its certificates are '
      'about', () {
    table = GameTable(
      config: const GameConfig(
        shares: LevelShares(
          normal: CaseShares(
            counterAttack: 0,
            gateAttack: 50,
            gateStudent: 50,
            gateNeighbour: 0,
          ),
        ),
      ),
    );
    nord = table.join('NordCert', 'ca');
    final sued = table.join('SuedCert', 'customer');
    table
      ..start()
      ..goTo(3);
    final owners = <String>{};
    for (var i = 0; i < 60; i++) {
      table
        ..upload(sued)
        ..wait(const Duration(seconds: 5));
      for (final connection in table.connections(nord)) {
        if (connection.source case AttackSource(
          attack: GateAttack.foreignNamespace,
        )) {
          expect(table.check(connection), [Defect.namespace]);
          owners.add(owner(connection).slug);
        }
      }
      table.repeatRound();
    }
    expect(owners, contains('suedcert'));
  });

  test('a disguise brings its further reasons', () {
    for (final (difficulty, attack, reason, right) in [
      (
        Difficulty.normal,
        GateAttack.customerAsIssuer,
        RejectionReason.caRight,
        false,
      ),
      (
        Difficulty.hard,
        GateAttack.customerAsIssuer,
        RejectionReason.caRight,
        true,
      ),
      (
        Difficulty.normal,
        GateAttack.foreignRoot,
        RejectionReason.signature,
        false,
      ),
      (
        Difficulty.hard,
        GateAttack.foreignRoot,
        RejectionReason.signature,
        true,
      ),
    ]) {
      play(difficulty);
      bool shown(ConnectionCase c) =>
          (c.source as AttackSource).attack == attack;
      while (!table.connections(nord).any(shown)) {
        table.repeatRound();
      }
      final verdict = table.judge(
        nord,
        table.connections(nord).firstWhere(shown),
        Decision.reject,
        reason,
      );
      expect(verdict.reasonRight, right, reason: '${difficulty.name} $attack');
    }
  });

  for (final (difficulty, share) in [
    (Difficulty.easy, 0.3),
    (Difficulty.hard, 0.5),
  ]) {
    test('${difficulty.name} makes ${(share * 100).round()} % of the '
        'connections attacks', () {
      table = GameTable();
      nord = table.join('NordCert', 'ca');
      table
        ..start()
        ..goTo(2, difficulty: difficulty);

      var attacks = 0;
      for (var i = 0; i < 300; i++) {
        attacks += table
            .connections(nord)
            .where((connection) => connection.source is AttackSource)
            .length;
        table.repeatRound();
      }

      expect(attacks / 600, closeTo(share, 0.05));
    });
  }

  test('every customer has a slug that only looks like the own one', () {
    final slugs = [for (final (name: _, :slug) in customerCatalog) slug];
    expect(confusableSlugs.keys, slugs);
    expect(confusableSlugs.values.toSet(), hasLength(slugs.length));
    for (final MapEntry(key: slug, value: other) in confusableSlugs.entries) {
      expect(slugs, isNot(contains(other)));
      expect(other, matches(RegExp(r'^[a-z0-9]+$')));
      // Taking one character away leaves what both have around it.
      expect(
        [
          for (var i = 0; i < slug.length; i++)
            other.length >= slug.length &&
                other.startsWith(slug.substring(0, i)) &&
                other.endsWith(slug.substring(i + 1)),
        ],
        contains(isTrue),
        reason: other,
      );
    }
  });
}

(String prefix, String customer) _parts(String hostName) {
  final [prefix, customer, ...] = hostName.split('.');
  return (prefix, customer);
}

String _customerOf(String hostName) => _parts(hostName).$2;

/// Expects two profiles to differ in the values of exactly these extensions.
void _expectSameBut(
  Map<String, Object> actual,
  Map<String, Object> xca,
  List<String> oids,
) {
  expect({...actual}..remove('extensions'), {...xca}..remove('extensions'));
  final extensions = actual['extensions']! as List;
  final expected = xca['extensions']! as List;
  expect(extensions, hasLength(expected.length));
  for (final (index, extension) in extensions.indexed) {
    final [oid, ...] = extension as List;
    expect((expected[index] as List).first, oid);
    expect(
      extension,
      oids.contains(oid) ? isNot(expected[index]) : expected[index],
    );
  }
}

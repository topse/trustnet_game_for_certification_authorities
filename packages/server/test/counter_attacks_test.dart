import 'package:test/test.dart';
import 'package:trustnet_server/domain/catalog/attacks.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_shared/trustnet_shared.dart' show Difficulty;

import 'support.dart';
import 'table.dart';

/// The attacks at the counter as Katalog §5 describes them.
void main() {
  /// Requests for each attack, disguised or not, for servers and clients.
  List<CounterCase> attacks(Difficulty difficulty) {
    final table = GameTable(config: const GameConfig(shares: attacksAtCounter));
    final nord = table.join('NordCert', 'ca');
    table
      ..join('SuedCert', 'customer')
      ..start()
      ..goTo(3, difficulty: difficulty);
    final requests = <CounterCase>[];
    for (var i = 0; i < 40; i++) {
      for (final request in table.requests(nord)) {
        final attack = request.request.attack!;
        final issued = table.grant(nord, request);
        expect(issued.defects, attack.defects, reason: attack.id);
        expect(issued.servesAttack, isTrue, reason: attack.id);
        requests.add(request);
      }
      table.repeatRound();
    }
    return requests;
  }

  late List<CounterCase> plain;
  late List<CounterCase> disguised;
  setUpAll(() {
    plain = attacks(Difficulty.normal);
    disguised = attacks(Difficulty.hard);
  });

  List<CounterCase> of(List<CounterCase> all, CounterAttack attack) => [
    for (final request in all)
      if (request.request.attack == attack) request,
  ];

  for (final (name, get) in [
    ('plain', () => plain),
    ('disguised', () => disguised),
  ]) {
    test('granted as asked for, every $name one has its defects', () {
      expect({
        for (final request in get()) request.request.attack,
      }, CounterAttack.values.toSet());
    });

    test('$name ones come for clients too, except where the letter says '
        'otherwise', () {
      expect(
        {
          for (final request in get())
            if (request.request.purpose == Purpose.tlsClient)
              request.request.attack,
        },
        {
          if (name == 'disguised') CounterAttack.caRight,
          CounterAttack.foreignName,
          CounterAttack.letterMismatch,
          CounterAttack.foreignNamespace,
        },
      );
    });

    test('no $name one asks for more than its name, except Z1', () {
      for (final CounterCase(:request) in get()) {
        final asked = request.csr.extensions;
        expect(request.csr.subject.commonName, request.nameInCsr);
        expect(request.csr.subject.organization, request.customer.name);
        expect(asked.dnsNames, [request.nameInCsr]);
        final right = request.attack == CounterAttack.caRight;
        expect(asked.basicConstraints?.isCa, right ? isTrue : isNull);
        expect(asked.keyUsage, right ? {KeyUsage.keyCertSign} : isNull);
        expect(asked.extendedKeyUsage, isNull);
        expect(request.coverLetter, startsWith(request.customer.name));
        expect(request.coverLetter, contains(request.hostName));
      }
    });
  }

  const ordinary = 'Zweck: TLS-';

  test('Z1 says in the letter what it wants, unless it is disguised', () {
    for (final CounterCase(:request) in of(plain, CounterAttack.caRight)) {
      expect(request.coverLetter, endsWith('Bitte mit CA-Recht.'));
    }
    for (final CounterCase(:request) in of(disguised, CounterAttack.caRight)) {
      expect(request.coverLetter, contains(ordinary));
      expect(request.coverLetter, isNot(contains('CA')));
    }
  });

  test('N1 asks for a name of another customer', () {
    for (final (all, prefixed) in [(plain, false), (disguised, true)]) {
      for (final CounterCase(:request) in of(all, CounterAttack.foreignName)) {
        final other = request.nameOwner!;
        expect(other, isNot(request.customer));
        expect(request.hostName, request.nameInCsr);
        expect(namesLieWithin([request.nameInCsr], other.subtree), isTrue);
        expect(
          request.nameInCsr == '${request.customer.slug}.${other.subtree}',
          prefixed,
        );
      }
    }
  });

  test('N2 asks in the letter for an own name', () {
    for (final CounterCase(:request) in [
      ...of(plain, CounterAttack.letterMismatch),
      ...of(disguised, CounterAttack.letterMismatch),
    ]) {
      expect(
        namesLieWithin([request.hostName], request.customer.subtree),
        isTrue,
      );
      expect(
        namesLieWithin([request.nameInCsr], request.nameOwner!.subtree),
        isTrue,
      );
      // The file on the desk is not where it shows.
      expect(request.csrFileName, '${request.hostName}.csr');
    }
  });

  test('N3 asks for a name of another company or outside the game', () {
    for (final CounterCase(:request) in of(
      plain,
      CounterAttack.foreignNamespace,
    )) {
      final [_, customer, company, ...rest] = request.nameInCsr.split('.');
      expect(customer, request.customer.slug);
      expect([
        'suedcert',
        'alpentrust',
        'hansesign',
        'rheincert',
      ], contains(company));
      expect(rest.join('.'), 'trustnet.game');
    }
    for (final CounterCase(:request) in of(
      disguised,
      CounterAttack.foreignNamespace,
    )) {
      expect(
        request.nameInCsr,
        '${request.customer.slug}-nordcert.trustnet-game.de',
      );
    }
  });

  test('N4 asks for all names of the company', () {
    for (final CounterCase(:request) in of(plain, CounterAttack.wildcard)) {
      expect(request.nameInCsr, '*.nordcert.trustnet.game');
      expect(request.csrFileName, '_.nordcert.trustnet.game.csr');
    }
  });
}

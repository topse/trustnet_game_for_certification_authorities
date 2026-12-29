import 'dart:math';

import 'package:clock/clock.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/company.dart';
import 'package:trustnet_server/domain/game/company_clock.dart';
import 'package:trustnet_server/domain/game/counter.dart';
import 'package:trustnet_server/domain/game/game_config.dart';
import 'package:trustnet_server/domain/game/gate.dart';
import 'package:trustnet_server/domain/game/play_clock.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/domain/scenario/customer.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_type.dart';
import 'package:trustnet_server/domain/sidetasks/side_task_types.dart';
import 'package:trustnet_shared/trustnet_shared.dart' hide BasicConstraints;

import 'support.dart';

final _now = DateTime.utc(2026, 3, 2, 9);
final _authorities = testAuthorities(_now);

SideTaskInstance _build(SideTaskKind kind, int seed) {
  final random = Random(seed);
  const config = GameConfig();
  final keys = TestKeys(empty: true);
  final company = Company(
    name: 'NordCert',
    slug: 'nordcert',
    joinCode: '123456',
    counter: Counter(
      customers: drawCustomers(
        namespace: 'nordcert.trustnet.game',
        random: random,
      ),
      config: config,
      random: random,
      keys: keys,
    ),
    gate: Gate(config: config, random: random, keys: keys),
    clock: CompanyClock(PlayClock(Clock.fixed(_now))),
  );
  return sideTaskTypes
      .singleWhere((type) => type.kind == kind)
      .build(
        SideTaskContext(
          company: company,
          authorities: _authorities,
          now: _now,
          random: random,
          namesNeeded: 7,
        ),
      );
}

T _board<T extends SideTaskBoard>(SideTaskInstance instance) =>
    (instance.board as PlainBoard).board as T;

/// The solution, with any choice where any is right.
List<int?> _model(SideTaskInstance instance) => [
  for (final choice in instance.solution) choice ?? 0,
];

/// The model solution with the choice in [rows] changed.
List<int?> _changed(SideTaskInstance instance, Iterable<int> rows) {
  final answer = _model(instance);
  for (final row in rows) {
    answer[row] = (answer[row]! + 1) % instance.choices;
  }
  return answer;
}

/// The rows where the choice matters.
List<int> _asked(SideTaskInstance instance) => [
  for (final (row, choice) in instance.solution.indexed)
    if (choice != null) row,
];

const _seeds = 100;

void main() {
  test('each kind is there once, with its first round', () {
    expect(
      {for (final type in sideTaskTypes) type.kind: type.minRound},
      {
        SideTaskKind.chainPuzzle: 1,
        SideTaskKind.keyMatch: 1,
        SideTaskKind.certAssembly: 1,
        SideTaskKind.templateBuild: 2,
        SideTaskKind.nameBlitz: 3,
        SideTaskKind.revocationTimeline: 4,
      },
    );
    expect(sideTaskTypes, hasLength(6));
  });

  for (final kind in SideTaskKind.values.where(
    (kind) => sideTaskTypes.any((type) => type.kind == kind),
  )) {
    group(kind.name, () {
      test(
        'the model solution solves, one changed row only the name blitz',
        () {
          for (var seed = 0; seed < _seeds; seed++) {
            final instance = _build(kind, seed);
            expect(instance.notes, hasLength(instance.solution.length));
            expect(instance.start, hasLength(instance.solution.length));
            expect(instance.solvedBy(_model(instance)), isTrue);
            expect(instance.solvedBy(instance.start), isFalse);
            for (final row in _asked(instance)) {
              expect(
                instance.solvedBy(_changed(instance, [row])),
                kind == SideTaskKind.nameBlitz,
              );
            }
          }
        },
      );
    });
  }

  group('chain puzzle', () {
    test('only the right cards verify', () {
      for (var seed = 0; seed < _seeds; seed++) {
        final instance = _build(SideTaskKind.chainPuzzle, seed);
        final board = instance.board as ChainCards;
        final [ca!, root!] = instance.solution;
        final cards = board.cards;
        expect(cards, hasLength(5));
        expect(cards[root], _authorities.root.certificate);
        expect(
          _authorities.neighbours.values.map((it) => it.certificate),
          contains(cards[ca]),
        );
        expect(
          [
            for (final card in cards)
              verifySignature(board.certificate, card.publicKey),
          ],
          [for (var i = 0; i < 5; i++) i == ca],
        );
        expect(
          [
            for (final card in cards)
              verifySignature(cards[ca], card.publicKey),
          ],
          [for (var i = 0; i < 5; i++) i == root],
        );
        final fakeCa = cards.singleWhere(
          (card) =>
              card != cards[ca] && '${card.subject}' == '${cards[ca].subject}',
        );
        // Reading alone does not tell the two apart.
        expect('${fakeCa.issuer}', '${cards[ca].issuer}');
        final fakeRoot = cards.singleWhere(
          (card) =>
              card != cards[root] &&
              '${card.subject}' == '${cards[root].subject}',
        );
        expect(verifySignature(fakeRoot, fakeRoot.publicKey), isTrue);
        expect(
          [for (final card in cards) verifySignature(fakeCa, card.publicKey)],
          [for (final card in cards) card == fakeRoot],
        );
        expect(
          instance.notes.first,
          contains(
            'hat einen anderen Schlüssel und ist von der falschen Root '
            'unterschrieben',
          ),
        );
      }
    });

    test('differs between seeds', () {
      final first = _build(SideTaskKind.chainPuzzle, 1).board as ChainCards;
      final second = _build(SideTaskKind.chainPuzzle, 2).board as ChainCards;
      expect(first.certificate, isNot(second.certificate));
    });
  });

  test('choice kinds and names and timeline differ between seeds', () {
    List<Object> seen(SideTaskKind kind, int seed) {
      final board = (_build(kind, seed).board as PlainBoard).board;
      return switch (board) {
        ChoiceBoard() => board.rows,
        NamesBoard() => [for (final pair in board.pairs) pair.certificateName],
        TimelineBoard() => board.attempts,
        TemplateBoard() => [board.order],
        ChainBoard() => const [],
      };
    }

    for (final kind in [
      SideTaskKind.keyMatch,
      SideTaskKind.certAssembly,
      SideTaskKind.nameBlitz,
      SideTaskKind.revocationTimeline,
    ]) {
      expect(seen(kind, 1), isNot(seen(kind, 2)), reason: kind.name);
    }
    expect({
      for (var seed = 0; seed < _seeds; seed++)
        seen(SideTaskKind.templateBuild, seed).single,
    }, hasLength(3));
  });

  test('key match asks five different activities', () {
    for (var seed = 0; seed < _seeds; seed++) {
      final board = _board<ChoiceBoard>(_build(SideTaskKind.keyMatch, seed));
      expect(board.rows.toSet(), hasLength(5));
      expect(board.options, hasLength(5));
    }
  });

  /// Which option the solution gives to each row, in all seeds.
  Map<String, String> pairs(
    SideTaskKind kind,
    String Function(ChoiceBoard board, String text) generic,
  ) {
    final found = <String, Set<String>>{};
    for (var seed = 0; seed < _seeds; seed++) {
      final instance = _build(kind, seed);
      final board = _board<ChoiceBoard>(instance);
      for (final (row, text) in board.rows.indexed) {
        found
            .putIfAbsent(generic(board, text), () => {})
            .add(generic(board, board.options[instance.solution[row]!]));
      }
    }
    return found.map((text, options) => MapEntry(text, options.single));
  }

  test('key match knows the key for each activity of the catalog', () {
    expect(
      pairs(
        SideTaskKind.keyMatch,
        (board, text) => text.replaceAll(
          board.options[2].substring('privater Schlüssel von '.length),
          'KUNDE',
        ),
      ),
      {
        'ein Zertifikat für KUNDE signieren':
            'privater Schlüssel der NordCert CA',
        'die Signatur des Zertifikats für KUNDE prüfen':
            'öffentlicher Schlüssel der NordCert CA',
        'die Sperrliste von NordCert signieren':
            'privater Schlüssel der NordCert CA',
        'einen Antrag (CSR) von KUNDE signieren':
            'privater Schlüssel von KUNDE',
        'die Signatur eines Antrags von KUNDE prüfen':
            'öffentlicher Schlüssel von KUNDE',
        'steht im Zertifikat für KUNDE': 'öffentlicher Schlüssel von KUNDE',
        'steht im Zertifikat der NordCert CA':
            'öffentlicher Schlüssel der NordCert CA',
        'die Signatur des Zertifikats der NordCert CA prüfen':
            'öffentlicher Schlüssel der TrustNet Root',
      },
    );
  });

  test('certificate assembly knows the origin the catalog names', () {
    expect(pairs(SideTaskKind.certAssembly, (_, text) => text), {
      'Name des Inhabers': 'kommt aus dem Antrag',
      'öffentlicher Schlüssel des Inhabers': 'kommt aus dem Antrag',
      'Name des Ausstellers': 'legt der Aussteller fest',
      'Seriennummer': 'legt der Aussteller fest',
      'Gültigkeit': 'legt der Aussteller fest',
      'CA: Ja/Nein': 'legt der Aussteller fest',
      'privater Schlüssel des Inhabers': 'steht nicht im Zertifikat',
      'privater Schlüssel des Ausstellers': 'steht nicht im Zertifikat',
    });
  });

  test('template build asks for what the checklist asks for', () {
    for (var seed = 0; seed < _seeds; seed++) {
      final instance = _build(SideTaskKind.templateBuild, seed);
      final board = _board<TemplateBoard>(instance);
      expect(instance.start, List.filled(7, 0));
      expect(instance.solution, switch (board.order) {
        'Zertifikat für einen Webserver' => [0, null, null, 0, 0, 1, null],
        'Zertifikat, mit dem sich ein Gerät an einem Server anmeldet' => [
          0,
          null,
          null,
          0,
          0,
          null,
          1,
        ],
        _ => [1, null, null, 1, null, null, null],
      });
    }
  });

  test('name blitz: seven of eight solve it, six do not', () {
    for (var seed = 0; seed < _seeds; seed++) {
      final instance = _build(SideTaskKind.nameBlitz, seed);
      final pairs = _board<NamesBoard>(instance).pairs;
      expect(pairs, hasLength(8));
      expect(instance.solvedBy(_changed(instance, [seed % 8])), isTrue);
      expect(instance.solvedBy(_changed(instance, [0, 1])), isFalse);
      for (final (row, pair) in pairs.indexed) {
        final fits =
            pair.certificateName == pair.target ||
            (pair.certificateName.startsWith('*.') &&
                pair.target.substring(pair.target.indexOf('.') + 1) ==
                    pair.certificateName.substring(2));
        expect(instance.solution[row], fits ? 0 : 1, reason: '$pair');
      }
      expect(instance.solution.where((choice) => choice == 0), hasLength(2));
    }
  });

  test('revocation timeline: each attempt lies in its own interval', () {
    for (var seed = 0; seed < _seeds; seed++) {
      final instance = _build(SideTaskKind.revocationTimeline, seed);
      final board = _board<TimelineBoard>(instance);
      final [stolen, reported, published] = [
        for (final event in board.events) event.time,
      ];
      for (final gap in [reported - stolen, published - reported]) {
        expect(gap.inMinutes, inInclusiveRange(2, 20));
      }
      expect(board.attempts, hasLength(4));
      final sorted = [...board.attempts]..sort();
      expect(sorted[0], lessThan(stolen));
      expect(sorted[1], allOf(greaterThan(stolen), lessThan(reported)));
      expect(sorted[2], allOf(greaterThan(reported), lessThan(published)));
      expect(sorted[3], greaterThan(published));
      expect(sorted[0], greaterThan(Duration.zero));
      expect(sorted[3], lessThan(const Duration(days: 1)));
      expect(
        [
          for (final time in sorted)
            instance.solution[board.attempts.indexOf(time)],
        ],
        [0, 2, 2, 1],
      );
    }
  });

  test('certificate assembly: two from the request, two not in it', () {
    final instance = _build(SideTaskKind.certAssembly, 1);
    expect(_board<ChoiceBoard>(instance).rows, hasLength(8));
    expect(
      [
        for (var choice = 0; choice < 3; choice++)
          instance.solution.where((it) => it == choice).length,
      ],
      [2, 4, 2],
    );
  });
}

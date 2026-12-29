import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/application/game_journal.dart';
import 'package:trustnet_server/application/recorded_game.dart';
import 'package:trustnet_server/application/restoration.dart';
import 'package:trustnet_server/domain/game/game.dart';
import 'package:trustnet_server/infrastructure/persistence/authority_database.dart';
import 'package:trustnet_server/infrastructure/persistence/authority_store.dart';
import 'package:trustnet_server/infrastructure/persistence/game_journal_store.dart';
import 'package:trustnet_server/infrastructure/persistence/side_task_draw_store.dart';
import 'package:trustnet_shared/trustnet_shared.dart' show SideTaskKind;

import 'support.dart';

GameStep _step(int number) => GameStep(
  at: DateTime.utc(2027, 1, 11, 8, 0, number, 0, 7),
  seed: Uint8List.fromList([number, 0, 255]),
  kind: 'found',
  arguments: '{"name":"Größe $number"}',
  inputs: '{}',
  check: 'c$number',
);

void main() {
  // Tests open the file several times, each time with an executor of its own.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory folder;
  late String path;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('trustnet');
    path = '${folder.path}/trustnet.sqlite';
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<StoredGame?> stored() async {
    final journal = await openGameJournal(path);
    final game = journal.takeStored();
    await journal.close();
    return game;
  }

  Future<void> change(String statement) async {
    final database = AuthorityDatabase(
      NativeDatabase(File(path)),
      onUnusable: fail,
    );
    await database.customStatement(statement);
    await database.close();
  }

  void expectSteps(StoredGame? game, List<int> numbers) {
    expect(game!.readable, isTrue);
    expect(game.steps, hasLength(numbers.length));
    for (final (index, number) in numbers.indexed) {
      final (step, expected) = (game.steps[index], _step(number));
      expect(step.at, expected.at);
      expect(step.at.isUtc, isTrue);
      expect(step.seed, expected.seed);
      expect(step.kind, expected.kind);
      expect(step.arguments, expected.arguments);
      expect(step.inputs, expected.inputs);
      expect(step.check, expected.check);
    }
  }

  test('a game is there after a restart and goes on', () async {
    final first = await openGameJournal(path);
    expect(first.takeStored(), isNull);
    first
      ..begin('Kopf', replace: false)
      ..append(_step(1))
      ..append(_step(2));
    await first.close();

    final second = await openGameJournal(path);
    final found = second.takeStored();
    expect(found!.header, 'Kopf');
    expectSteps(found, [1, 2]);
    second.append(_step(3));
    await second.close();

    expectSteps(await stored(), [1, 2, 3]);
  });

  test('a new game deletes the one before at once', () async {
    final journal = await openGameJournal(path);
    journal
      ..begin('alt', replace: false)
      ..append(_step(1))
      ..begin('neu', replace: true);
    await journal.close();
    final found = await stored();
    expect(found!.header, 'neu');
    expect(found.steps, isEmpty);
  });

  test('a game begun instead of one that cannot be continued sets it aside '
      'with its first step', () async {
    final first = await openGameJournal(path);
    first
      ..begin('alt', replace: false)
      ..append(_step(1));
    await first.close();
    final second = await openGameJournal(path);
    second.begin('statt dessen', replace: false);
    await second.close();
    expect((await stored())!.header, 'alt');

    final third = await openGameJournal(path);
    third
      ..begin('statt dessen', replace: false)
      ..append(_step(2));
    await third.close();
    final found = await stored();
    expect(found!.header, 'statt dessen');
    expectSteps(found, [2]);

    // The old one is still in the file.
    await change('DELETE FROM games WHERE id = 2');
    expectSteps(await stored(), [1]);
  });

  test('what cannot be written is reported once and written later', () async {
    final database = AuthorityDatabase(
      NativeDatabase.memory(),
      onUnusable: fail,
    );
    addTearDown(database.close);
    final reported = <String>[];
    final journal = await GameJournalStore.load(
      database,
      onFailure: (error, _) => reported.add('fehlt'),
      onRecovery: () => reported.add('wieder da'),
    );
    journal
      ..begin('Kopf', replace: false)
      ..append(_step(1));
    await journal.saved;
    await database.customStatement('ALTER TABLE game_steps RENAME TO away');
    journal.append(_step(2));
    await journal.saved;
    journal.append(_step(3));
    await journal.saved;
    expect(reported, ['fehlt']);

    await database.customStatement('ALTER TABLE away RENAME TO game_steps');
    journal.append(_step(4));
    await journal.saved;
    expect(reported, ['fehlt', 'wieder da']);
    final again = await GameJournalStore.load(database);
    expectSteps(again.takeStored(), [1, 2, 3, 4]);
  });

  test('a new game may begin while the one before is being written', () async {
    final journal = await openGameJournal(path);
    journal
      ..begin('alt', replace: false)
      ..append(_step(1));
    // The write begins with the next microtask.
    await Future<void>.value();
    journal
      ..begin('neu', replace: true)
      ..append(_step(2));
    await journal.close();
    final found = await stored();
    expect(found!.header, 'neu');
    expectSteps(found, [2]);
  });

  group('after a step that can never be written', () {
    late AuthorityDatabase database;
    late GameJournalStore journal;
    late List<String> reported;

    setUp(() async {
      database = AuthorityDatabase(NativeDatabase.memory(), onUnusable: fail);
      addTearDown(database.close);
      reported = [];
      journal = await GameJournalStore.load(
        database,
        onFailure: (error, _) => reported.add('fehlt'),
        onRecovery: () => reported.add('wieder da'),
      );
      await database.customStatement(
        "CREATE TRIGGER never BEFORE INSERT ON game_steps WHEN NEW.check_value = 'c2' "
        "BEGIN SELECT RAISE(ABORT, 'nie'); END",
      );
      journal
        ..begin('alt', replace: false)
        ..append(_step(1))
        ..append(_step(2));
    });

    /// A new game is saved, whatever has become of the one before.
    Future<void> expectNewGameSaved() async {
      journal
        ..begin('neu', replace: true)
        ..append(_step(3));
      await journal.saved;
      journal.append(_step(4));
      await journal.saved;
      expect(reported, ['fehlt', 'wieder da']);
      final again = (await GameJournalStore.load(database)).takeStored();
      expect(again!.header, 'neu');
      expectSteps(again, [3, 4]);
      final games = await database.customSelect('SELECT id FROM games').get();
      expect(games, hasLength(1));
    }

    test('a new game is saved again', () async {
      await journal.saved;
      expect(reported, ['fehlt']);
      await expectNewGameSaved();
    });

    test('also if it begins while the step is being written', () async {
      final writing = journal.saved;
      await Future<void>.value();
      await expectNewGameSaved();
      await writing;
    });
  });

  test('columns with something else make the game unreadable', () async {
    final journal = await openGameJournal(path);
    journal
      ..begin('Kopf', replace: false)
      ..append(_step(1));
    await journal.close();
    await change("UPDATE game_steps SET seed = 'Text'");
    expect((await stored())!.readable, isFalse);
  });

  for (final version in [1, 2]) {
    test('a file of version $version keeps what it has', () async {
      Future<Authorities> openRoot() => openAuthorities(
        path,
        clock: Clock.fixed(DateTime.utc(2027, 1, 11, 8)),
        random: Random(1),
        newKey: () async => fixtureKey('root'),
      );
      final root = (await openRoot()).root.certificate;
      if (version == 2) {
        final draws = await openSideTaskDraws(path);
        draws.add(SideTaskKind.nameBlitz);
        await draws.close();
      } else {
        await change('DROP TABLE side_task_draws');
      }
      await change('DROP TABLE games');
      await change('DROP TABLE game_steps');
      await change('PRAGMA user_version = $version');

      expect((await openRoot()).root.certificate, root);
      final draws = await openSideTaskDraws(path);
      expect(draws.countOf(SideTaskKind.nameBlitz), version - 1);
      await draws.close();
      final journal = await openGameJournal(path);
      journal
        ..begin('Kopf', replace: false)
        ..append(_step(1));
      await journal.close();
      expectSteps(await stored(), [1]);
    });
  }

  test('a real game is continued from the file', () async {
    final server = TestServer();
    GameSurroundings with_(GameJournal journal) {
      final other = server.surroundings;
      return GameSurroundings(
        clock: other.clock,
        random: other.random,
        authorities: other.authorities,
        keys: other.keys,
        sideTaskTypes: other.sideTaskTypes,
        sideTaskDraws: other.sideTaskDraws,
        journal: journal,
        config: other.config,
      );
    }

    final journal = await openGameJournal(path);
    final game = RecordedGame(with_(journal));
    final token = game.run(GameChange.found, {
      'name': 'NordCert',
    }).value<String>();
    await journal.close();

    final again = await openGameJournal(path);
    final (restored, restoration) = await RecordedGame.restore(
      again.takeStored()!,
      with_(again),
    );
    expect(restoration, isA<GameRestored>());
    expect(restored.companyOf(token)!.name, 'NordCert');
    restored.run(GameChange.leave, {'token': token});
    await again.close();

    final last = await openGameJournal(path);
    final (empty, _) = await RecordedGame.restore(
      last.takeStored()!,
      with_(last),
    );
    expect(empty.game.companies, isEmpty);
    await last.close();
  });
}

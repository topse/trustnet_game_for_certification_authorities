import 'dart:io';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/infrastructure/persistence/authority_database.dart';
import 'package:trustnet_server/infrastructure/persistence/authority_store.dart';
import 'package:trustnet_server/infrastructure/persistence/side_task_draw_store.dart';
import 'package:trustnet_shared/trustnet_shared.dart' show SideTaskKind;

import 'support.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('the counts are there after a restart', () async {
    final database = AuthorityDatabase(
      NativeDatabase.memory(),
      onUnusable: fail,
    );
    addTearDown(database.close);
    final first = await SideTaskDrawStore.load(database);
    expect(first.countOf(SideTaskKind.keyMatch), 0);
    first
      ..add(SideTaskKind.keyMatch)
      ..add(SideTaskKind.keyMatch)
      ..add(SideTaskKind.nameBlitz);
    expect(first.countOf(SideTaskKind.keyMatch), 2);
    await first.saved;

    final second = await SideTaskDrawStore.load(database);

    expect(second.countOf(SideTaskKind.keyMatch), 2);
    expect(second.countOf(SideTaskKind.nameBlitz), 1);
    expect(second.countOf(SideTaskKind.chainPuzzle), 0);
  });

  test('a kind this version does not know is passed over', () async {
    final database = AuthorityDatabase(
      NativeDatabase.memory(),
      onUnusable: fail,
    );
    addTearDown(database.close);
    await database.customStatement(
      "INSERT INTO side_task_draws (kind, count) VALUES ('laterKind', 3)",
    );

    final store = await SideTaskDrawStore.load(database);

    expect(SideTaskKind.values.map(store.countOf), everyElement(0));
  });

  test('a count that cannot be saved is reported and still counts', () async {
    final reported = <Object>[];
    final database = AuthorityDatabase(
      NativeDatabase.memory(),
      onUnusable: fail,
    );
    addTearDown(database.close);
    final store = await SideTaskDrawStore.load(
      database,
      onFailure: (error, _) => reported.add(error),
    );
    await database.customStatement('DROP TABLE side_task_draws');

    store.add(SideTaskKind.keyMatch);
    await store.saved;

    expect(reported, hasLength(1));
    expect(store.countOf(SideTaskKind.keyMatch), 1);
  });

  test('they share the file with Root and neighbours, also one from before '
      'there were side tasks', () async {
    final folder = Directory.systemTemp.createTempSync('trustnet');
    addTearDown(() => folder.deleteSync(recursive: true));
    final path = '${folder.path}/trustnet.sqlite';
    var made = 0;
    Future<void> openRoot() => openAuthorities(
      path,
      clock: Clock.fixed(DateTime.utc(2027, 1, 11, 8)),
      random: Random(1),
      newKey: () async {
        made++;
        return fixtureKey('root');
      },
    );
    await openRoot();
    final before = AuthorityDatabase(
      NativeDatabase(File(path)),
      onUnusable: fail,
    );
    await before.customStatement('DROP TABLE side_task_draws');
    await before.customStatement('PRAGMA user_version = 1');
    await before.close();
    final keys = made;

    await openRoot();
    final store = await openSideTaskDraws(path);
    store.add(SideTaskKind.keyMatch);
    await store.close();
    await openRoot();
    final again = await openSideTaskDraws(path);
    expect(again.countOf(SideTaskKind.keyMatch), 1);
    await again.close();
    expect(made, keys);
  });
}

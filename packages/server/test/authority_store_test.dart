import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/application/game_journal.dart';
import 'package:trustnet_server/domain/game/authorities.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/infrastructure/persistence/authority_database.dart';
import 'package:trustnet_server/infrastructure/persistence/authority_store.dart';
import 'package:trustnet_server/infrastructure/persistence/game_journal_store.dart';

import 'support.dart';

void main() {
  // Tests open the file several times, each time with an executor of its own.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory folder;
  late String path;
  late int keysMade;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('trustnet');
    path = '${folder.path}/trustnet.sqlite';
    keysMade = 0;
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<PrivateKey> newKey() async => fixtureKey(
    [
      'root',
      'other_ca',
      'second',
      'other_root',
      'openssl',
      'attacker',
      'customer',
      'ca',
      'root',
    ][keysMade++],
  );

  Future<Authorities> open([DateTime? time]) => openAuthorities(
    path,
    clock: Clock.fixed(time ?? DateTime.utc(2027, 1, 11, 8)),
    random: Random(1),
    newKey: newKey,
  );

  Matcher unusable({required bool damaged}) => throwsA(
    isA<AuthorityStoreException>()
        .having((e) => e.damaged, 'damaged', damaged)
        .having((e) => e.message, 'message', contains('trustnet.sqlite')),
  );

  /// Changes the stored data behind the server's back.
  Future<void> tamper(String statement) async {
    final database = AuthorityDatabase(
      NativeDatabase(File(path)),
      onUnusable: fail,
    );
    await database.customStatement(statement);
    await database.close();
  }

  List<List<int>> contents(Authorities authorities) => [
    for (final authority in [
      authorities.root,
      ...authorities.neighbours.values,
      authorities.foreignRoot,
      authorities.foreignCa,
      authorities.sampleChain.root,
      authorities.sampleChain.ca,
      authorities.sampleChain.server,
    ]) ...[authority.certificate.encoded, authority.key.encoded],
  ];

  test('later starts load what the first one made', () async {
    final first = await open();
    final second = await open();

    expect(keysMade, 9);
    expect(contents(second), contents(first));
    expect(first.neighbours.keys, ['alpentrust', 'hansesign', 'rheincert']);
    expect(
      verifySignature(
        first.neighbours['rheincert']!.certificate,
        first.root.certificate.publicKey,
      ),
      isTrue,
    );
  });

  test(
    'the foreign CAs differ from the real ones only in name and key',
    () async {
      final made = await open();

      final root = made.foreignRoot.certificate;
      final ca = made.foreignCa.certificate;
      expect('${root.subject}', 'CN=Global Trust Root');
      expect('${ca.subject}', 'CN=SecureSign CA');
      expect(ca.issuer, root.subject);
      expect(verifySignature(root, root.publicKey), isTrue);
      expect(verifySignature(ca, root.publicKey), isTrue);
      for (final (foreign, real) in [
        (root, made.root.certificate),
        (ca, made.neighbours['rheincert']!.certificate),
      ]) {
        expect(foreign.notBefore, real.notBefore);
        expect(foreign.notAfter, real.notAfter);
        expect(
          foreign.extensions.basicConstraints!.isCa,
          real.extensions.basicConstraints!.isCa,
        );
        expect(
          foreign.extensions.basicConstraints!.pathLength,
          real.extensions.basicConstraints!.pathLength,
        );
        expect(foreign.extensions.keyUsage, real.extensions.keyUsage);
      }
      expect(ca.extensions.nameConstraints!.permittedDnsNames, [
        'trustnet.game',
      ]);
    },
  );

  test('a file without foreign CAs keeps its own and gets them', () async {
    final first = await open();
    await tamper("DELETE FROM authorities WHERE id LIKE 'foreign%'");
    keysMade = 4;

    final migrated = await open();

    expect(keysMade, 6);
    expect(contents(migrated).take(8), contents(first).take(8));
    expect('${migrated.foreignCa.certificate.subject}', 'CN=SecureSign CA');
    expect(contents(await open()), contents(migrated));
  });

  test('the sample chain leads from Beispiel-Root to the server', () async {
    final (:root, :ca, :server) = (await open()).sampleChain;

    expect(
      [
        for (final link in [root, ca, server])
          ('${link.certificate.issuer}', '${link.certificate.subject}'),
      ],
      [
        ('CN=Beispiel-Root', 'CN=Beispiel-Root'),
        ('CN=Beispiel-Root', 'CN=Beispiel-CA'),
        ('CN=Beispiel-CA', 'CN=www.beispiel.test'),
      ],
    );
    expect(verifySignature(ca.certificate, root.key.publicKey), isTrue);
    expect(verifySignature(server.certificate, ca.key.publicKey), isTrue);
  });

  test('a file without a sample chain keeps its own and gets one', () async {
    final first = await open();
    await tamper("DELETE FROM authorities WHERE id LIKE 'sample%'");
    keysMade = 6;

    final migrated = await open();

    expect(keysMade, 9);
    expect(contents(migrated).take(12), contents(first).take(12));
    expect(contents(await open()), contents(migrated));
  });

  test('an expiring neighbour certificate is replaced for good', () async {
    final first = await open();
    final later = DateTime.utc(2028, 6);

    final renewed = await open(later);
    final again = await open(later);

    final before = first.neighbours['hansesign']!;
    final after = renewed.neighbours['hansesign']!;
    expect(after.certificate.notAfter, DateTime.utc(2030, 6));
    expect(after.certificate.publicKey, before.certificate.publicKey);
    expect(renewed.foreignCa.certificate.notAfter, DateTime.utc(2030, 6));
    expect(
      renewed.sampleChain.server.certificate.notAfter,
      DateTime.utc(2030, 6),
    );
    expect(contents(again), contents(renewed));
    expect(keysMade, 9);
  });

  test('a stored game keeps its certificates until they run out', () async {
    final first = await open();
    Future<void> store(void Function(GameJournalStore) write) async {
      final journal = await openGameJournal(path);
      write(journal);
      await journal.close();
    }

    final step = GameStep(
      at: DateTime.utc(2027, 1, 11, 9),
      seed: Uint8List(32),
      kind: 'time',
      arguments: '{}',
      inputs: '{}',
      check: '',
    );
    await store(
      (journal) => journal
        ..begin('Kopf', replace: false)
        ..append(step),
    );
    // Less than a year is left, then less than 30 days.
    final later = DateTime.utc(2028, 6);
    expect(contents(await open(later)), contents(first));
    final urgent = await open(DateTime.utc(2029, 1, 2));
    expect(contents(urgent), isNot(contents(first)));

    // A new game without a step depends on nothing.
    final again = DateTime.utc(2030, 6);
    expect(contents(await open(again)), contents(urgent));
    await store((journal) => journal.begin('neu', replace: true));
    expect(contents(await open(again)), isNot(contents(urgent)));
  });

  for (final (name, content) in [
    ('text', List.filled(4096, 0x41)),
    ('a single byte', [0x41]),
  ]) {
    test('a file holding $name is left as it is', () async {
      File(path).writeAsBytesSync(content);

      await expectLater(open(), unusable(damaged: true));

      expect(File(path).readAsBytesSync(), content);
      expect(keysMade, 0);
    });
  }

  test('an empty file counts as a first start', () async {
    File(path).writeAsBytesSync([]);

    await open();

    expect(keysMade, 9);
  });

  test('a first start that was interrupted is completed', () async {
    await open();
    await tamper('DELETE FROM authorities');
    keysMade = 0;

    final completed = await open();

    expect(keysMade, 9);
    expect(contents(await open()), contents(completed));
  });

  test('tables created without their version are completed', () async {
    await open();
    await tamper('DELETE FROM authorities');
    await tamper('PRAGMA user_version = 0');
    keysMade = 0;

    await open();

    expect(keysMade, 9);
  });

  test('two starts at once agree on one Root', () async {
    // Neither gets its first key before both have found the file without any.
    final bothLooked = Completer<void>();
    var waiting = 0;
    Future<Authorities> start(List<String> keys) {
      var next = 0;
      return openAuthorities(
        path,
        clock: Clock.fixed(DateTime.utc(2027, 1, 11, 8)),
        random: Random(1),
        newKey: () async {
          if (next == 0 && ++waiting == 2) bothLooked.complete();
          await bothLooked.future;
          return fixtureKey(keys[next++]);
        },
      );
    }

    final [first, second] = await Future.wait([
      start([
        'root',
        'other_ca',
        'second',
        'other_root',
        'openssl',
        'ca',
        'attacker',
        'customer',
        'second',
      ]),
      start([
        'ca',
        'attacker',
        'customer',
        'openssl',
        'root',
        'second',
        'other_ca',
        'other_root',
        'customer',
      ]),
    ]);

    expect(contents(second), contents(first));
    expect(contents(await open()), contents(first));
  });

  for (final version in [0, 1]) {
    test('the database of another program with version $version is left '
        'alone', () async {
      await open();
      await tamper('DROP TABLE authorities');
      await tamper('DROP TABLE side_task_draws');
      await tamper('CREATE TABLE other (x)');
      await tamper('PRAGMA user_version = $version');
      final content = File(path).readAsBytesSync();

      await expectLater(open(), unusable(damaged: true));

      expect(File(path).readAsBytesSync(), content);
    });
  }

  for (final (name, statement) in [
    ('an entry is missing', "DELETE FROM authorities WHERE id = 'hansesign'"),
    (
      'one of the foreign CAs is missing',
      "DELETE FROM authorities WHERE id = 'foreign_ca'",
    ),
    (
      'a part of the sample chain is missing',
      "DELETE FROM authorities WHERE id = 'sample_ca'",
    ),
    (
      'a certificate is unreadable',
      "UPDATE authorities SET certificate = x'00'",
    ),
    (
      'a key belongs elsewhere',
      'UPDATE authorities SET private_key = '
          "(SELECT private_key FROM authorities WHERE id = 'root')",
    ),
    ('a newer program wrote it', 'PRAGMA user_version = 9'),
    ('the table is missing', 'DROP TABLE authorities'),
    ('a column holds text', "UPDATE authorities SET certificate = 'text'"),
    ('a column holds a number', 'UPDATE authorities SET private_key = 7'),
  ]) {
    test('the file is rejected when $name', () async {
      await open();
      await tamper(statement);

      await expectLater(open(), unusable(damaged: true));
      expect(keysMade, 9);
    });
  }

  test('a place that cannot be written is reported', () async {
    Directory(path).createSync();

    await expectLater(open(), unusable(damaged: false));
  });

  test('a read only file is reported at the start', () async {
    await open();
    final attribute = Platform.isWindows
        ? Process.runSync('attrib', ['+R', File(path).absolute.path])
        : Process.runSync('chmod', ['a-w', path]);
    expect(attribute.exitCode, 0);
    addTearDown(
      () => Platform.isWindows
          ? Process.runSync('attrib', ['-R', File(path).absolute.path])
          : Process.runSync('chmod', ['u+w', path]),
    );

    await expectLater(open(), unusable(damaged: false));
  });
}

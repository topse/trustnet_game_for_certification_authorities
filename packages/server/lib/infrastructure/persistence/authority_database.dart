import 'package:drift/drift.dart';

part 'authority_database.g.dart';

/// Root, neighbour companies and foreign CAs; the game itself is not stored yet.
@DataClassName('AuthorityRow')
class AuthorityTable extends Table {
  @override
  String get tableName => 'authorities';

  /// `root`, the slug of a neighbour company, `foreign_root` or `foreign_ca`.
  TextColumn get id => text()();

  /// PKCS#8, unencrypted (Architektur.md §5).
  BlobColumn get privateKey => blob()();

  BlobColumn get certificate => blob()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [AuthorityTable])
class AuthorityDatabase extends _$AuthorityDatabase {
  AuthorityDatabase(super.executor, {required this.onUnusable});

  /// Called instead of creating or converting tables in a file that must not be
  /// touched; it has to throw.
  final void Function(String detail) onUnusable;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      // Version 0 is a new database, an interrupted first start or the
      // database of another program.
      final foreign = await customSelect(
        "SELECT name FROM sqlite_master WHERE name <> 'authorities' "
        "AND name NOT LIKE 'sqlite_%'",
      ).get();
      if (foreign.isNotEmpty) onUnusable('sie gehört nicht zu TrustNet');
      await migrator.createAll();
    },
    // There is no older version, so this can only be a newer one.
    onUpgrade: (migrator, from, to) async =>
        onUnusable('unbekannte Version $from der Daten'),
  );
}

import 'package:drift/drift.dart';

part 'authority_database.g.dart';

/// Root, neighbour companies and foreign CAs.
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

/// How often each kind of side task has been drawn in all games.
@DataClassName('SideTaskDrawRow')
class SideTaskDrawTable extends Table {
  @override
  String get tableName => 'side_task_draws';

  /// The name of the `SideTaskKind`.
  TextColumn get kind => text()();

  IntColumn get count => integer()();

  @override
  Set<Column> get primaryKey => {kind};
}

/// The games in the file. The one with the highest number is running; those
/// before could not be continued.
@DataClassName('GameRow')
class GameTable extends Table {
  @override
  String get tableName => 'games';

  IntColumn get id => integer()();

  /// See `StoredGame.header`.
  TextColumn get header => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The steps of the games (docs/adr/0001). For the columns see `GameStep`.
@DataClassName('GameStepRow')
class GameStepTable extends Table {
  @override
  String get tableName => 'game_steps';

  IntColumn get game => integer()();

  /// Counts from 1.
  IntColumn get number => integer()();

  /// In microseconds since 1970, UTC.
  IntColumn get at => integer()();
  BlobColumn get seed => blob()();
  TextColumn get kind => text()();
  TextColumn get arguments => text()();

  /// With private keys of customers, unencrypted like those of the
  /// [AuthorityTable].
  TextColumn get inputs => text()();

  TextColumn get checkValue => text()();

  @override
  Set<Column> get primaryKey => {game, number};
}

/// What outlives the server.
@DriftDatabase(
  tables: [AuthorityTable, SideTaskDrawTable, GameTable, GameStepTable],
)
class AuthorityDatabase extends _$AuthorityDatabase {
  AuthorityDatabase(super.executor, {required this.onUnusable});

  /// Called instead of creating or converting tables in a file that must not be
  /// touched; it has to throw.
  final void Function(String detail) onUnusable;

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      // Version 0 is a new database, an interrupted first start or the
      // database of another program.
      final foreign = await customSelect(
        "SELECT name FROM sqlite_master WHERE name NOT IN ('authorities', "
        "'side_task_draws', 'games', 'game_steps') "
        "AND name NOT LIKE 'sqlite_%'",
      ).get();
      if (foreign.isNotEmpty) onUnusable('sie gehört nicht zu TrustNet');
      await migrator.createAll();
    },
    onUpgrade: (migrator, from, to) async {
      // Any other than those before is a newer one.
      if (from != 1 && from != 2) {
        onUnusable('unbekannte Version $from der Daten');
      }
      final own = await customSelect(
        "SELECT name FROM sqlite_master WHERE name = 'authorities'",
      ).get();
      if (own.isEmpty) onUnusable('sie gehört nicht zu TrustNet');
      if (from == 1) await migrator.createTable(sideTaskDrawTable);
      await migrator.createTable(gameTable);
      await migrator.createTable(gameStepTable);
    },
  );
}

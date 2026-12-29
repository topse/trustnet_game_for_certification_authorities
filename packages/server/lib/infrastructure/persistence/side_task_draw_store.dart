import 'package:trustnet_shared/trustnet_shared.dart' show SideTaskKind;

import '../../domain/game/side_task_draws.dart';
import 'authority_database.dart';
import 'authority_store.dart';

/// Hears of a count that could not be saved.
typedef SaveFailure = void Function(Object error, StackTrace stackTrace);

/// Opens the counts in the data file at [path], as [openAuthorities] does with
/// Root and neighbours.
Future<SideTaskDrawStore> openSideTaskDraws(
  String path, {
  SaveFailure? onFailure,
}) => withDataFile(path, (database, _) async {
  try {
    return await SideTaskDrawStore.load(database, onFailure: onFailure);
  } on Object {
    await database.close();
    rethrow;
  }
});

/// The counts of the data file. The game does not wait until a new one is
/// saved.
class SideTaskDrawStore implements SideTaskDraws {
  SideTaskDrawStore._(this._database, this._counts, this._onFailure);

  /// Without [onFailure] a count that can't be saved is an uncaught error.
  static Future<SideTaskDrawStore> load(
    AuthorityDatabase database, {
    SaveFailure? onFailure,
  }) async {
    final rows = await database.select(database.sideTaskDrawTable).get();
    final kinds = SideTaskKind.values.asNameMap();
    return SideTaskDrawStore._(database, {
      for (final row in rows) ?kinds[row.kind]: row.count,
    }, onFailure);
  }

  final AuthorityDatabase _database;
  final Map<SideTaskKind, int> _counts;
  final SaveFailure? _onFailure;

  Future<void> _saved = Future.value();

  /// Completes when all counts so far are saved or have failed.
  Future<void> get saved => _saved;

  @override
  int countOf(SideTaskKind kind) => _counts[kind] ?? 0;

  @override
  void add(SideTaskKind kind) {
    final count = _counts[kind] = countOf(kind) + 1;
    final saving = _saved.then((_) => _save(kind, count));
    final onFailure = _onFailure;
    _saved = onFailure == null ? saving : saving.catchError(onFailure);
  }

  Future<void> _save(SideTaskKind kind, int count) => _database
      .into(_database.sideTaskDrawTable)
      .insertOnConflictUpdate(
        SideTaskDrawTableCompanion.insert(kind: kind.name, count: count),
      );

  Future<void> close() async {
    await saved;
    await _database.close();
  }
}

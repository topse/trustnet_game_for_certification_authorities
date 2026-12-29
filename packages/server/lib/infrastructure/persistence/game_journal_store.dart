import 'package:drift/drift.dart';

import '../../application/game_journal.dart';
import 'authority_database.dart';
import 'authority_store.dart';
import 'side_task_draw_store.dart' show SaveFailure;

/// Opens the journal in the data file at [path], as [openAuthorities] does with
/// Root and neighbours.
Future<GameJournalStore> openGameJournal(
  String path, {
  SaveFailure? onFailure,
  void Function()? onRecovery,
}) => withDataFile(path, (database, _) async {
  try {
    return await GameJournalStore.load(
      database,
      onFailure: onFailure,
      onRecovery: onRecovery,
    );
  } on Object {
    await database.close();
    rethrow;
  }
});

/// The journal of the data file. The steps are written in their order, those
/// that have come together in one transaction. What can't be written is tried
/// again with the next step, so that the file never has a gap; a new game drops
/// it.
class GameJournalStore implements GameJournal {
  GameJournalStore._(
    this._database,
    this._stored,
    this._game,
    this._onFailure,
    this._onRecovery,
  ) : _number = _stored?.steps.length ?? 0;

  /// [onFailure] hears when the game begins not to be saved any more,
  /// [onRecovery] when everything is saved again.
  static Future<GameJournalStore> load(
    AuthorityDatabase database, {
    SaveFailure? onFailure,
    void Function()? onRecovery,
  }) async {
    final last = await database
        .customSelect('SELECT id, header FROM games ORDER BY id DESC LIMIT 1')
        .getSingleOrNull();
    final id = last?.data['id'] as int? ?? 0;
    return GameJournalStore._(
      database,
      last == null ? null : await _read(database, id, last.data['header']),
      id,
      onFailure,
      onRecovery,
    );
  }

  final AuthorityDatabase _database;
  final SaveFailure? _onFailure;
  final void Function()? _onRecovery;

  StoredGame? _stored;

  /// The game the steps belong to, and the number of the last one.
  int _game;
  int _number;

  /// The header of a game without a step, unless it is written.
  String? _unwrittenHeader;

  final _pending = <Future<void> Function()>[];
  Future<void> _saved = Future.value();
  bool _failing = false;

  /// Completes when everything so far is saved or has failed.
  Future<void> get saved => _saved;

  /// The game to be continued, null if there is none. It is handed out once, as
  /// it takes much memory.
  StoredGame? takeStored() {
    final stored = _stored;
    _stored = null;
    return stored;
  }

  @override
  void begin(String header, {required bool replace}) {
    _game++;
    _number = 0;
    _unwrittenHeader = header;
    if (!replace) return;
    // Nobody misses them, and one that can never be written would hold up the
    // new game for good.
    _pending.clear();
    _pending.add(() async {
      await _database.delete(_database.gameStepTable).go();
      await _database.delete(_database.gameTable).go();
    });
    _writeHeader();
    _flush();
  }

  @override
  void append(GameStep step) {
    _writeHeader();
    final row = GameStepTableCompanion.insert(
      game: _game,
      number: ++_number,
      at: step.at.microsecondsSinceEpoch,
      seed: step.seed,
      kind: step.kind,
      arguments: step.arguments,
      inputs: step.inputs,
      checkValue: step.check,
    );
    _pending.add(() => _database.into(_database.gameStepTable).insert(row));
    _flush();
  }

  void _writeHeader() {
    final header = _unwrittenHeader;
    if (header == null) return;
    _unwrittenHeader = null;
    final row = GameTableCompanion.insert(id: Value(_game), header: header);
    _pending.add(() => _database.into(_database.gameTable).insert(row));
  }

  void _flush() => _saved = _saved.then((_) => _write());

  Future<void> _write() async {
    final writes = [..._pending];
    if (writes.isEmpty) return;
    try {
      await _database.transaction(() async {
        for (final write in writes) {
          await write();
        }
      });
    } on Object catch (error, stackTrace) {
      final report = _onFailure;
      if (report == null) rethrow;
      if (!_failing) report(error, stackTrace);
      _failing = true;
      return;
    }
    // A new game may have dropped some of them in the meantime.
    _pending.removeWhere((Set.identity()..addAll(writes)).contains);
    if (_failing) _onRecovery?.call();
    _failing = false;
  }

  Future<void> close() async {
    _flush();
    await saved;
    await _database.close();
  }
}

/// The columns are checked by hand: another program may have put anything into
/// them.
Future<StoredGame> _read(
  AuthorityDatabase database,
  int game,
  Object? header,
) async {
  final rows = await database
      .customSelect(
        'SELECT at, seed, kind, arguments, inputs, check_value '
        'FROM game_steps WHERE game = ? ORDER BY number',
        variables: [Variable(game)],
      )
      .get();
  final steps = <GameStep>[];
  for (final row in rows) {
    if (row.data case {
      'at': final int at,
      'seed': final Uint8List seed,
      'kind': final String kind,
      'arguments': final String arguments,
      'inputs': final String inputs,
      'check_value': final String check,
    }) {
      steps.add(
        GameStep(
          at: DateTime.fromMicrosecondsSinceEpoch(at, isUtc: true),
          seed: seed,
          kind: kind,
          arguments: arguments,
          inputs: inputs,
          check: check,
        ),
      );
    }
  }
  return StoredGame(
    header is String ? header : '',
    steps,
    readable: steps.length == rows.length,
  );
}

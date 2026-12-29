import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:drift/native.dart';
// Errors from the database isolate arrive wrapped in this type, which drift
// still calls experimental.
// ignore: experimental_member_use
import 'package:drift/remote.dart';

import '../../domain/game/authorities.dart';
import '../../domain/pki/pki.dart';
import 'authority_database.dart';

const _rootId = 'root';
const _foreignRootId = 'foreign_root';
const _foreignCaId = 'foreign_ca';
const _sampleRootId = 'sample_root';
const _sampleCaId = 'sample_ca';
const _sampleServerId = 'sample_server';

/// What files of earlier versions lack altogether; one of them alone missing is
/// damage.
const _foreignIds = [_foreignRootId, _foreignCaId];
const _sampleIds = [_sampleRootId, _sampleCaId, _sampleServerId];

/// SQLite's result codes for a file that is no database or a broken one. 1 is
/// its general error, which here means a table or column is missing.
const _damagedCodes = {1, 11, 26};

/// How an SQLite database begins.
const _sqliteHeader = 'SQLite format 3\u0000';

/// How long to wait for another process that is writing the file.
const _lockWaitMilliseconds = 10000;

/// Why the data file can't be used, in words for the facilitator.
class AuthorityStoreException implements Exception {
  const AuthorityStoreException(this.message, {required this.damaged});

  factory AuthorityStoreException.damaged(String path, String detail) =>
      AuthorityStoreException(
        'Die Datei "$path" mit Root und Nachbarfirmen ist beschädigt: '
        '$detail.\n'
        'Der Server legt sie nicht neu an. Sie aus einer Sicherung '
        'wiederherstellen oder verschieben, um mit neuen Schlüsseln zu '
        'beginnen – dann gelten alle bisherigen Zertifikate nicht mehr.',
        damaged: true,
      );

  factory AuthorityStoreException.inaccessible(String path, String detail) =>
      AuthorityStoreException(
        'Die Datei "$path" lässt sich nicht lesen oder schreiben: $detail.\n'
        'Rechte prüfen oder mit --data-file einen anderen Ort wählen.',
        damaged: false,
      );

  final String message;

  /// Whether the content is at fault, not the access.
  final bool damaged;

  @override
  String toString() => message;
}

/// Reads the [Authorities] from the file at [path]. If it holds none they are
/// made and stored; a file from before the foreign CAs or the sample chain gets
/// them added. Later a certificate that is about to expire is issued anew; see
/// [renewExpiring].
///
/// No file is ever deleted or replaced: anything wrong with it is an
/// [AuthorityStoreException].
Future<Authorities> openAuthorities(
  String path, {
  required Clock clock,
  required Random random,
  required Future<PrivateKey> Function() newKey,
}) => withDataFile(path, (database, path) async {
  try {
    return await _readOrCreate(
      database,
      path,
      clock: clock,
      random: random,
      newKey: newKey,
    );
  } finally {
    // Rolls back whatever was not committed.
    await database.close();
  }
});

/// Opens the data file at [path] for [use], which has to close it. Whatever is
/// wrong with it is an [AuthorityStoreException].
Future<T> withDataFile<T>(
  String path,
  Future<T> Function(AuthorityDatabase database, String path) use,
) async {
  final file = File(path).absolute;
  try {
    _requireDatabaseOrNothing(file);
    final database = AuthorityDatabase(
      // In an isolate of its own, so that waiting for a lock blocks nothing.
      NativeDatabase.createInBackground(file, setup: _waitForLocks),
      onUnusable: (detail) =>
          throw AuthorityStoreException.damaged(file.path, detail),
    );
    return await use(database, file.path);
  } on DriftRemoteException catch (error) {
    Object cause = error;
    while (cause is DriftRemoteException) {
      cause = cause.remoteCause;
    }
    if (cause is AuthorityStoreException) throw cause;
    if (cause is SqliteException) throw _sqliteFailure(file.path, cause);
    rethrow;
  } on SqliteException catch (error) {
    throw _sqliteFailure(file.path, error);
  } on FileSystemException catch (error) {
    throw AuthorityStoreException.inaccessible(file.path, error.message);
  }
}

// Sent to the database isolate, so it must not capture anything. A variable
// because the type of its parameter belongs to a package we only use through
// drift.
// ignore: prefer_function_declarations_over_variables
final DatabaseSetup _waitForLocks = (database) =>
    database.execute('PRAGMA busy_timeout = $_lockWaitMilliseconds');

AuthorityStoreException _sqliteFailure(String path, SqliteException error) =>
    _damagedCodes.contains(error.resultCode)
    ? AuthorityStoreException.damaged(path, error.message)
    : AuthorityStoreException.inaccessible(path, error.message);

/// SQLite takes some short files for empty databases and would write over them.
void _requireDatabaseOrNothing(File file) {
  if (!file.existsSync() || file.lengthSync() == 0) return;
  final handle = file.openSync();
  try {
    final start = String.fromCharCodes(handle.readSync(_sqliteHeader.length));
    if (start != _sqliteHeader) {
      throw AuthorityStoreException.damaged(
        file.path,
        'sie ist keine SQLite-Datenbank',
      );
    }
  } finally {
    handle.closeSync();
  }
}

Future<Authorities> _readOrCreate(
  AuthorityDatabase database,
  String path, {
  required Clock clock,
  required Random random,
  required Future<PrivateKey> Function() newKey,
}) async {
  Future<List<Map<String, Object?>>> rows() async => [
    for (final row
        in await database
            .customSelect(
              'SELECT id, private_key, certificate FROM authorities',
            )
            .get())
      row.data,
  ];

  // Keys take a while, so they are made before the file is locked.
  final before = await rows();
  final created = before.isEmpty
      ? createAuthorities(
          rootKey: await newKey(),
          neighbourKeys: {
            for (final (name: _, :slug) in neighbourCompanies)
              slug: await newKey(),
          },
          foreignRootKey: await newKey(),
          foreignCaKey: await newKey(),
          sampleRootKey: await newKey(),
          sampleCaKey: await newKey(),
          sampleServerKey: await newKey(),
          now: clock.now(),
          random: random,
        )
      : null;
  final foreignKeys = before.isNotEmpty && !_hasAny(_foreignIds, before)
      ? (root: await newKey(), ca: await newKey())
      : null;
  final sampleKeys = before.isNotEmpty && !_hasAny(_sampleIds, before)
      ? (root: await newKey(), ca: await newKey(), server: await newKey())
      : null;

  // From here on no other process can write, so what is read now stays true.
  await database.customStatement('BEGIN EXCLUSIVE');
  final found = await rows();
  final Authorities authorities;
  if (found.isEmpty && created != null) {
    authorities = created;
    await _save(database, authorities);
  } else {
    // Also if another start was quicker: its authorities are the ones.
    final foreign = foreignKeys != null && !_hasAny(_foreignIds, found)
        ? createForeignAuthorities(
            rootKey: foreignKeys.root,
            caKey: foreignKeys.ca,
            now: clock.now(),
            random: random,
          )
        : null;
    final sample = sampleKeys != null && !_hasAny(_sampleIds, found)
        ? createSampleChain(
            rootKey: sampleKeys.root,
            caKey: sampleKeys.ca,
            serverKey: sampleKeys.server,
            now: clock.now(),
            random: random,
          )
        : null;
    final stored = _decode(found, path, foreign: foreign, sample: sample);
    authorities = renewExpiring(
      stored,
      now: clock.now(),
      random: random,
      gameStored: await _holdsGame(database),
    );
    if (foreign != null || sample != null || authorities != stored) {
      await _save(database, authorities);
    }
  }
  // Shows at the start, not in the middle of a game, that the file can't be
  // written.
  await database.customStatement(
    'PRAGMA user_version = ${database.schemaVersion}',
  );
  await database.customStatement('COMMIT');
  return authorities;
}

/// Whether the next game to be continued has a step. Without one nothing is lost
/// if it can't be.
Future<bool> _holdsGame(AuthorityDatabase database) async {
  final steps = await database
      .customSelect(
        'SELECT 1 FROM game_steps '
        'WHERE game = (SELECT max(id) FROM games) LIMIT 1',
      )
      .get();
  return steps.isNotEmpty;
}

bool _hasAny(List<String> ids, List<Map<String, Object?>> rows) =>
    rows.any((row) => ids.contains(row['id']));

Future<void> _save(AuthorityDatabase database, Authorities authorities) async {
  for (final MapEntry(key: id, value: authority) in {
    _rootId: authorities.root,
    ...authorities.neighbours,
    _foreignRootId: authorities.foreignRoot,
    _foreignCaId: authorities.foreignCa,
    _sampleRootId: authorities.sampleChain.root,
    _sampleCaId: authorities.sampleChain.ca,
    _sampleServerId: authorities.sampleChain.server,
  }.entries) {
    await database
        .into(database.authorityTable)
        .insertOnConflictUpdate(
          AuthorityTableCompanion.insert(
            id: id,
            privateKey: authority.key.encoded,
            certificate: authority.certificate.encoded,
          ),
        );
  }
}

/// The columns are checked by hand: another program may have put anything
/// into them. [foreign] and [sample] stand for what a file does not have yet.
Authorities _decode(
  List<Map<String, Object?>> rows,
  String path, {
  ({Authority foreignRoot, Authority foreignCa})? foreign,
  SampleChain? sample,
}) {
  final byId = {for (final row in rows) row['id']: row};
  Never damaged(String detail) =>
      throw AuthorityStoreException.damaged(path, detail);

  Authority read(String id) {
    final row = byId[id] ?? damaged('der Eintrag "$id" fehlt');
    final certificateBytes = row['certificate'];
    final keyBytes = row['private_key'];
    if (certificateBytes is! Uint8List || keyBytes is! Uint8List) {
      damaged('der Eintrag "$id" hat den falschen Datentyp');
    }
    try {
      final certificate = readCertificate(certificateBytes);
      final key = readPrivateKey(keyBytes);
      if (certificate.publicKey != key.publicKey) {
        damaged('Zertifikat und Schlüssel von "$id" passen nicht zusammen');
      }
      return (certificate: certificate, key: key);
    } on PkiException {
      damaged('der Eintrag "$id" ist nicht lesbar');
    }
  }

  final root = read(_rootId);
  final authorities = Authorities(
    root: root,
    foreignRoot: foreign?.foreignRoot ?? read(_foreignRootId),
    foreignCa: foreign?.foreignCa ?? read(_foreignCaId),
    neighbours: {
      for (final (name: _, :slug) in neighbourCompanies) slug: read(slug),
    },
    sampleChain:
        sample ??
        (
          root: read(_sampleRootId),
          ca: read(_sampleCaId),
          server: read(_sampleServerId),
        ),
  );
  for (final authority in [root, ...authorities.neighbours.values]) {
    if (!verifySignature(authority.certificate, root.key.publicKey)) {
      damaged('ein Zertifikat ist nicht von der Root signiert');
    }
  }
  final foreignKey = authorities.foreignRoot.key.publicKey;
  for (final authority in [authorities.foreignRoot, authorities.foreignCa]) {
    if (!verifySignature(authority.certificate, foreignKey)) {
      damaged('ein Zertifikat ist nicht von der fremden Root signiert');
    }
  }
  final chain = authorities.sampleChain;
  for (final (authority, issuer) in [
    (chain.root, chain.root),
    (chain.ca, chain.root),
    (chain.server, chain.ca),
  ]) {
    if (!verifySignature(authority.certificate, issuer.key.publicKey)) {
      damaged('die Beispielkette hat eine Lücke');
    }
  }
  return authorities;
}

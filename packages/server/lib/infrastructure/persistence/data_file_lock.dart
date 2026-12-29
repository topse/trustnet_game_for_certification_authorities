import 'dart:io';

import 'authority_store.dart';

/// What the systems answer if somebody else holds the lock: EAGAIN on Linux and
/// macOS, EACCES, and ERROR_LOCK_VIOLATION on Windows.
const _takenCodes = {11, 35, 13, 33};

/// Keeps other servers away from the data file at [dataFile] until the returned
/// file is closed or the process ends, also by a crash. Null if a server is
/// using it already: two would each write their own game into it.
///
/// The lock is on a file next to it, which stays there, because SQLite locks
/// the data file itself.
Future<RandomAccessFile?> lockDataFile(String dataFile) async {
  final path = File(dataFile).absolute.path;
  AuthorityStoreException inaccessible(FileSystemException error) =>
      AuthorityStoreException.inaccessible(
        path,
        error.osError?.message.trim() ?? error.message,
      );

  final RandomAccessFile file;
  try {
    file = await File('$path.lock').open(mode: FileMode.append);
  } on FileSystemException catch (error) {
    throw inaccessible(error);
  }
  try {
    return await file.lock();
  } on FileSystemException catch (error) {
    await file.close();
    if (_takenCodes.contains(error.osError?.errorCode)) return null;
    throw inaccessible(error);
  }
}

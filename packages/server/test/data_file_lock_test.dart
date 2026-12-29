import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:trustnet_server/infrastructure/persistence/authority_store.dart';
import 'package:trustnet_server/infrastructure/persistence/data_file_lock.dart';

void main() {
  late Directory folder;
  late String path;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('trustnet');
    path = '${folder.path}/trustnet.sqlite';
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('only one process at a time has the data file, and a crash frees '
      'it', () async {
    // The lock belongs to a process, so the other one has to be real.
    final other = await Process.start(Platform.resolvedExecutable, [
      'test/lock_holder.dart',
      path,
    ]);
    addTearDown(other.kill);
    final said = await other.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .first;
    expect(said, startsWith('locked '));

    expect(await lockDataFile(path), isNull);
    // Another file is free.
    final elsewhere = await lockDataFile('${folder.path}/zwei.sqlite');
    expect(elsewhere, isNotNull);
    await elsewhere!.close();

    Process.killPid(int.parse(said.split(' ').last), ProcessSignal.sigkill);
    await other.exitCode;
    final lock = await lockDataFile(path);
    expect(lock, isNotNull);
    await lock!.close();
    // The lock leaves the data file itself alone.
    expect(File(path).existsSync(), isFalse);
  });

  test('a folder that is not there is no running server', () async {
    await expectLater(
      lockDataFile('${folder.path}/fehlt/trustnet.sqlite'),
      throwsA(
        isA<AuthorityStoreException>().having(
          (e) => e.damaged,
          'damaged',
          isFalse,
        ),
      ),
    );
  });
}

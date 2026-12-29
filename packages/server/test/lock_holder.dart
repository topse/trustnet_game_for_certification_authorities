import 'dart:io';

import 'package:trustnet_server/infrastructure/persistence/data_file_lock.dart';

/// Another server on the data file named by the argument, as far as the lock
/// goes. Runs until it is stopped.
Future<void> main(List<String> arguments) async {
  final lock = await lockDataFile(arguments.single);
  // The one who started it may only know the process of the dart command.
  stdout.writeln(lock == null ? 'taken' : 'locked $pid');
  await stdin.drain<void>();
  await lock?.close();
}

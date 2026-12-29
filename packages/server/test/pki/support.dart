import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:trustnet_server/domain/pki/pki.dart';

final DateTime now = DateTime.utc(2026, 12, 29, 12);
final DateTime yesterday = now.subtract(const Duration(days: 1));
final DateTime nextYear = now.add(const Duration(days: 365));

Uint8List fixture(String name) =>
    File('test/pki/fixtures/$name').readAsBytesSync();

final _keys = <String, PrivateKey>{};

/// One of the committed test keys; generating keys in every test would be slow.
PrivateKey key(String name) =>
    _keys[name] ??= readPrivateKey(fixture('key_$name.pem'));

Random seededRandom([int seed = 1]) => Random(seed);

/// The `skip` of the tests that call the openssl program. Without it they are
/// skipped, which has to be seen.
Object get opensslSkip {
  if (_hasOpenssl) return false;
  const reason = 'the openssl program is not installed';
  stderr.writeln('!!! SKIPPED: tests against OpenSSL, as $reason !!!');
  return reason;
}

final bool _hasOpenssl = () {
  try {
    return Process.runSync('openssl', ['version']).exitCode == 0;
  } on ProcessException {
    return false;
  }
}();

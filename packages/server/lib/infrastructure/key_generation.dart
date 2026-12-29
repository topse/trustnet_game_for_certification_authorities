import 'dart:isolate';
import 'dart:math';

import '../domain/pki/pki.dart';

/// A new RSA 2048 key, made in an isolate of its own so that the server stays
/// responsive meanwhile.
Future<PrivateKey> generateKeyInIsolate() => Isolate.run(_newKey);

PrivateKey _newKey() => generateKey(bits: 2048, random: Random.secure());

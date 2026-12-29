import 'dart:math';
import 'dart:typed_data';

import '../domain/pki/pki.dart' show sha256;

/// The randomness of one step of the game: everything follows from its seed, so
/// that a replay draws the same. Tokens, join codes and case ids come from here.
/// Every 32 bytes are a SHA-256 hash of the seed and a counter, so none can be
/// told from the others.
class StepRandom implements Random {
  Uint8List _seed = Uint8List(0);
  int _blocks = 0;
  ByteData _block = ByteData(0);
  int _offset = 0;
  bool _open = false;

  /// Whether a step is running.
  bool get isOpen => _open;

  int _drawn = 0;

  /// How many numbers of 32 bits the step has used.
  int get drawn => _drawn;

  /// Begins a step.
  void open(Uint8List seed) {
    _seed = seed;
    _blocks = 0;
    _block = ByteData(0);
    _offset = 0;
    _drawn = 0;
    _open = true;
  }

  /// Ends it.
  void close() => _open = false;

  int _next() {
    // Whoever draws while only reading changes the game without a step.
    if (!_open) throw StateError('Random numbers drawn outside of a step.');
    if (_offset == _block.lengthInBytes) {
      final input = Uint8List(_seed.length + 8)..setAll(0, _seed);
      input.buffer.asByteData().setUint64(_seed.length, _blocks++);
      _block = sha256(input).buffer.asByteData();
      _offset = 0;
    }
    _drawn++;
    final value = _block.getUint32(_offset);
    _offset += 4;
    return value;
  }

  @override
  int nextInt(int max) {
    const range = 1 << 32;
    RangeError.checkValueInInterval(max, 1, range, 'max');
    // What lies above the last multiple would make small numbers more likely.
    final limit = range - range % max;
    while (true) {
      final value = _next();
      if (value < limit) return value % max;
    }
  }

  @override
  bool nextBool() => _next().isEven;

  @override
  double nextDouble() =>
      ((_next() >> 5) * (1 << 26) + (_next() >> 6)) / (1 << 53);
}

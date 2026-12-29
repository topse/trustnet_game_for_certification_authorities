import 'dart:async';
import 'dart:collection';

import 'package:logging/logging.dart';

import '../domain/game/key_source.dart';
import '../domain/pki/pki.dart';

/// A class of 20 companies starts a round at once: two requests each and up to
/// two keys for each of two connections, with room to spare.
const keyStockTarget = 100;

/// Leaves the computer enough to serve the class meanwhile.
const _maxParallel = 2;

final _log = Logger('keys');

/// A stock of customer keys that fills itself in the background.
class KeyPool implements KeySource {
  KeyPool(this._generate, {this.target = keyStockTarget}) {
    _fill();
  }

  final Future<PrivateKey> Function() _generate;
  final int target;

  final _stock = Queue<PrivateKey>();
  final _running = <Future<bool>>{};
  final _arrivals = StreamController<void>.broadcast();
  bool _closed = false;

  @override
  Stream<void> get arrivals => _arrivals.stream;

  @override
  PrivateKey? take() {
    final key = _stock.isEmpty ? null : _stock.removeFirst();
    _fill();
    return key;
  }

  /// Starts nothing more and waits for what is being generated.
  Future<void> close() async {
    _closed = true;
    await Future.wait(_running);
    await _arrivals.close();
  }

  void _fill() {
    while (!_closed &&
        _running.length < _maxParallel &&
        _stock.length + _running.length < target) {
      final task = _addKey();
      _running.add(task);
      unawaited(
        task.then((added) {
          _running.remove(task);
          // After a failure only the next take tries again: it would fail
          // over and over otherwise.
          if (added) _fill();
        }),
      );
    }
  }

  Future<bool> _addKey() async {
    try {
      final key = await _generate();
      final wasEmpty = _stock.isEmpty;
      _stock.add(key);
      if (wasEmpty && !_closed) _arrivals.add(null);
      return true;
    } on Object catch (error, stackTrace) {
      _log.severe('Kein Schlüssel erzeugt', error, stackTrace);
      return false;
    }
  }
}

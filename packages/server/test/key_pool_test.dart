import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:logging/logging.dart';
import 'package:test/test.dart';
import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/infrastructure/key_pool.dart';

import 'support.dart';

void main() {
  late List<Completer<PrivateKey>> generating;

  setUp(() => generating = []);

  Future<PrivateKey> generate() {
    final key = Completer<PrivateKey>();
    generating.add(key);
    return key.future;
  }

  int unfinished() => generating.where((key) => !key.isCompleted).length;

  void finishOne() => generating
      .firstWhere((key) => !key.isCompleted)
      .complete(fixtureKey('customer'));

  test('fills its stock, two keys at a time', () {
    fakeAsync((time) {
      final pool = KeyPool(generate, target: 3);
      expect(generating, hasLength(2));
      expect(pool.take(), isNull);

      while (unfinished() > 0) {
        finishOne();
        time.flushMicrotasks();
        expect(unfinished(), lessThanOrEqualTo(2));
      }

      expect(generating, hasLength(3));
      expect(pool.take(), isNotNull);
      expect(generating, hasLength(4));
    });
  });

  test('says when there is a key again', () {
    fakeAsync((time) {
      final pool = KeyPool(generate, target: 3);
      var arrivals = 0;
      pool.arrivals.listen((_) => arrivals++);

      finishOne();
      finishOne();
      time.flushMicrotasks();

      expect(arrivals, 1);
    });
  });

  test('logs a failure and tries again only when asked for a key', () {
    fakeAsync((time) {
      final logged = <LogRecord>[];
      final subscription = Logger.root.onRecord.listen(logged.add);
      final pool = KeyPool(generate, target: 3);

      generating[0].completeError(StateError('kaputt'));
      generating[1].completeError(StateError('kaputt'));
      time.flushMicrotasks();

      expect(generating, hasLength(2));
      expect(logged, hasLength(2));
      expect(logged.first.error, isStateError);
      expect(pool.take(), isNull);
      expect(generating, hasLength(4));
      subscription.cancel();
    });
  });

  test('closing waits for what is being made and starts nothing more', () {
    fakeAsync((time) {
      final pool = KeyPool(generate, target: 3);
      var closed = false;
      pool.close().then((_) => closed = true);
      time.flushMicrotasks();
      expect(closed, isFalse);

      finishOne();
      finishOne();
      time.flushMicrotasks();

      expect(closed, isTrue);
      expect(generating, hasLength(2));
      pool.take();
      expect(generating, hasLength(2));
    });
  });
}

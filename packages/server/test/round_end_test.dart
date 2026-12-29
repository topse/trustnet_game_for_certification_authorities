import 'package:fake_async/fake_async.dart';
import 'package:test/test.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'support.dart';

void main() {
  /// Runs [body] in fake time with a running round; [changes] counts the change
  /// events since the start of the round. Tests count them before they ask for
  /// a view, because that ends an overdue round too.
  void inRunningRound(
    void Function(
      FakeAsync time,
      void Function(GameAction) act,
      GameState Function() state,
      int Function() changes,
    )
    body,
  ) {
    fakeAsync((time) {
      final server = TestServer(
        clock: time.getClock(DateTime.utc(2027, 1, 11, 8)),
      );
      T done<T>(Future<T> future) {
        late T result;
        future.then((value) => result = value);
        time.flushMicrotasks();
        return result;
      }

      final token = done(server.login()).token;
      void act(GameAction action) => done(server.act(token, action));
      act(GameAction.skipTutorial);
      act(GameAction.startRound);

      var changes = 0;
      final subscription = server.service.changes.listen((_) => changes++);
      body(
        time,
        act,
        () => done(server.projection()).game.state,
        () => changes,
      );
      subscription.cancel();
      time.flushMicrotasks();
    });
  }

  test('a round ends when its time is up and says so', () {
    inRunningRound((time, act, state, changes) {
      time.elapse(const Duration(minutes: 12) - const Duration(seconds: 1));
      // Half time.
      expect(changes(), 1);

      time.elapse(const Duration(seconds: 1));

      expect(changes(), 2);
      expect(state(), GameState.settlement);
    });
  });

  test('a pause holds the end of the round back', () {
    inRunningRound((time, act, state, changes) {
      time.elapse(const Duration(minutes: 5));
      act(GameAction.pauseRound);
      time.elapse(const Duration(hours: 1));
      expect(changes(), 1);

      act(GameAction.resumeRound);
      time.elapse(const Duration(minutes: 7));

      // The resumption, half time and the end.
      expect(changes(), 4);
      expect(state(), GameState.settlement);
    });
  });

  test('an extension moves the end of the round', () {
    inRunningRound((time, act, state, changes) {
      act(GameAction.extendRound);
      time.elapse(const Duration(minutes: 13));
      // The extension and half time.
      expect(changes(), 2);

      time.elapse(const Duration(minutes: 1));

      expect(changes(), 3);
    });
  });

  test('half time is announced, later after an extension and a pause', () {
    inRunningRound((time, act, state, changes) {
      act(GameAction.extendRound);
      time.elapse(const Duration(minutes: 5));
      act(GameAction.pauseRound);
      time.elapse(const Duration(hours: 1));
      act(GameAction.resumeRound);
      expect(changes(), 3);

      time.elapse(const Duration(minutes: 2) - const Duration(seconds: 1));
      expect(changes(), 3);
      time.elapse(const Duration(seconds: 1));

      expect(changes(), 4);
    });
  });

  test('a round ended early leaves nothing scheduled', () {
    inRunningRound((time, act, state, changes) {
      act(GameAction.endRound);

      expect(time.pendingTimers, isEmpty);
    });
  });
}

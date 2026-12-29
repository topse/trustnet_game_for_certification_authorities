import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trustnet_client/server/api_client.dart';
import 'package:trustnet_client/server/live_updates.dart';
import 'package:trustnet_client/server/view_feed.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../support/fake_server.dart';

void main() {
  /// A feed of the projection, started under a fake clock.
  void withFeed(
    FakeServer server,
    void Function(FakeAsync async, ViewFeed<ProjectionView> feed) body,
  ) {
    fakeAsync((async) {
      final api = TrustNetApi(server.client, origin);
      final feed = ViewFeed<ProjectionView>(
        fetch: api.projection,
        live: ({required onChange, required onPoll}) => LiveUpdates(
          open: server.openChannel,
          uri: api.liveUri,
          onChange: onChange,
          onPoll: onPoll,
        ),
        clock: async.getClock(DateTime.utc(2027, 1, 11, 8)),
        roundOf: (view) => view.game.round,
      )..start();
      async.flushMicrotasks();
      body(async, feed);
      feed.dispose();
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
    });
  }

  GameState? state(ViewFeed<ProjectionView> feed) => feed.data?.game.state;

  test('loads the view and opens the channel on the page\'s own origin', () {
    final server = FakeServer();
    withFeed(server, (async, feed) {
      expect(state(feed), GameState.lobby);
      expect(server.channelUris, [
        Uri.parse('ws://192.168.1.20:4211/api/live'),
      ]);
    });
  });

  test('a message on the channel fetches again, without polling', () {
    final server = FakeServer();
    withFeed(server, (async, feed) {
      async.elapse(const Duration(seconds: 10));
      expect(server.fetches, 1);

      server.game = status(GameState.tutorial);
      server.change();
      async.flushMicrotasks();

      expect(state(feed), GameState.tutorial);
    });
  });

  test('polls every 2 seconds while the channel can\'t be opened', () {
    final server = FakeServer()..channelsWork = false;
    withFeed(server, (async, feed) {
      server.game = status(GameState.tutorial);
      async.elapse(const Duration(seconds: 2));

      expect(state(feed), GameState.tutorial);
    });
  });

  test('polls when the channel breaks off and returns to it', () {
    final server = FakeServer();
    withFeed(server, (async, feed) {
      server.channelsWork = false;
      server.dropChannels();
      async.flushMicrotasks();

      server.game = status(GameState.tutorial);
      async.elapse(const Duration(seconds: 2));
      expect(state(feed), GameState.tutorial);
      expect(server.channels.length, greaterThan(1));

      server.channelsWork = true;
      async.elapse(const Duration(seconds: 4));
      final fetches = server.fetches;
      async.elapse(const Duration(seconds: 30));

      expect(server.fetches, fetches, reason: 'the polling stopped');
    });
  });

  test('keeps the data when the connection is lost and notices it is back', () {
    final server = FakeServer();
    withFeed(server, (async, feed) {
      server
        ..online = false
        ..channelsWork = false
        ..dropChannels();
      async.elapse(const Duration(seconds: 2));

      expect(feed.connectionLost, isTrue);
      expect(state(feed), GameState.lobby);

      server.online = true;
      async.elapse(const Duration(seconds: 2));

      expect(feed.connectionLost, isFalse);
    });
  });

  test('takes a channel that stays silent for 40 seconds for broken', () {
    final server = FakeServer();
    withFeed(server, (async, feed) {
      async.elapse(const Duration(seconds: 30));
      server.change();
      async.elapse(const Duration(seconds: 39));
      expect(server.fetches, 2);
      expect(server.channels.single.closed, isFalse);

      server.game = status(GameState.tutorial);
      async.elapse(const Duration(seconds: 1));
      expect(server.channels.first.closed, isTrue);
      expect(state(feed), GameState.tutorial);

      async.elapse(const Duration(seconds: 2));
      expect(server.channels.length, 2);
    });
  });

  test('shows answers that are slower than the polling interval', () {
    final server = FakeServer()..channelsWork = false;
    withFeed(server, (async, feed) {
      server
        ..delay = const Duration(seconds: 5)
        ..game = status(GameState.tutorial);
      async.elapse(const Duration(seconds: 8));

      expect(state(feed), GameState.tutorial);
      server.delay = null;
      async.elapse(const Duration(seconds: 5));
    });
  });

  test('a change during a fetch shows the answer and fetches again', () {
    final server = FakeServer();
    withFeed(server, (async, feed) {
      final first = Completer<void>();
      final second = Completer<void>();
      server
        ..hold = first
        ..game = status(GameState.tutorial)
        ..change();
      async.flushMicrotasks();
      server
        ..hold = second
        ..game = status(GameState.ready)
        ..change();
      async.flushMicrotasks();
      first.complete();
      async.flushMicrotasks();
      expect(state(feed), GameState.tutorial);

      second.complete();
      async.flushMicrotasks();
      expect(state(feed), GameState.ready);
    });
  });

  test('a late action answer does not leave older data standing', () {
    final server = FakeServer();
    withFeed(server, (async, feed) {
      server.game = status(GameState.ready);
      server.change();
      async.flushMicrotasks();

      // The answer to an action that was overtaken by another change.
      feed.put(
        ProjectionView(
          gameAddress: addresses.first,
          companies: const [],
          game: status(GameState.tutorial),
          trust: 100,
          handledCases: 0,
        ),
      );
      async.flushMicrotasks();

      expect(state(feed), GameState.ready);
    });
  });

  test('an answer that was on its way when a newer one came is dropped', () {
    final server = FakeServer();
    withFeed(server, (async, feed) {
      final slow = server.hold = Completer<void>();
      server.change();
      async.flushMicrotasks();
      final again = server.hold = Completer<void>();
      final shown = <GameState?>[];
      feed
        ..addListener(() => shown.add(state(feed)))
        ..put(
          ProjectionView(
            gameAddress: addresses.first,
            companies: const [],
            game: status(GameState.tutorial),
            trust: 100,
            handledCases: 0,
          ),
        );
      slow.complete();
      async.flushMicrotasks();

      expect(shown, [GameState.tutorial]);
      again.complete();
      async.flushMicrotasks();
    });
  });
}

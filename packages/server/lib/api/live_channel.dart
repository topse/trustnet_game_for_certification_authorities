import 'dart:async';

import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';

import '../application/game_service.dart';

final _log = Logger('trustnet.live');

/// The client takes a channel that stays silent much longer than this for
/// broken (live_updates.dart).
const _heartbeat = Duration(seconds: 15);

Handler liveChannel(GameService service) => webSocketHandler(
  (channel, _) => followChanges(service, channel.stream, channel.sink),
  pingInterval: const Duration(seconds: 20),
);

/// Tells a connected browser that it should fetch its view again: once on
/// connecting, as it may have missed changes, after every change and in
/// intervals, as a browser can't tell a dead connection from a quiet one.
void followChanges(
  GameService service,
  Stream<Object?> incoming,
  StreamSink<Object?> outgoing,
) {
  void announce() => outgoing.add('changed');

  announce();
  final heartbeat = Timer.periodic(_heartbeat, (_) => announce());
  final changes = service.changes.listen(
    (_) => announce(),
    onDone: () {
      heartbeat.cancel();
      outgoing.close();
    },
  );
  // Browsers send nothing; listening is how the end of a connection shows.
  incoming.listen(
    (_) {},
    onError: (Object error) => _log.warning('Live-Kanal: $error'),
    onDone: () {
      heartbeat.cancel();
      changes.cancel();
    },
  );
}

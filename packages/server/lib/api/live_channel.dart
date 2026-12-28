import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';

import '../application/game_service.dart';

final _log = Logger('trustnet.live');

/// Tells a connected browser that it should fetch its view again: once on
/// connecting, as it may have missed changes, and then after every change.
Handler liveChannel(GameService service) => webSocketHandler((channel, _) {
  void announce() => channel.sink.add('changed');

  announce();
  final changes = service.changes.listen(
    (_) => announce(),
    onDone: channel.sink.close,
  );
  // Browsers send nothing; listening is how the end of a connection shows.
  channel.stream.listen(
    (_) {},
    onError: (Object error) => _log.warning('Live-Kanal: $error'),
    onDone: changes.cancel,
  );
}, pingInterval: const Duration(seconds: 20));

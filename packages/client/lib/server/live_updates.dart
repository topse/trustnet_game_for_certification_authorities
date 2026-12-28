import 'dart:async';

import 'package:web_socket_channel/web_socket_channel.dart';

typedef ChannelFactory = WebSocketChannel Function(Uri uri);

/// Says when the view should be fetched again: on every message of the live
/// channel, and in intervals while there is no channel (Architektur.md §6).
/// The server sends a message at least every 15 seconds, so a channel that stays
/// silent is broken, even if the browser doesn't know it.
class LiveUpdates {
  LiveUpdates({
    required this._open,
    required this._uri,
    required this._onChange,
    required this._onPoll,
  });

  static const pollInterval = Duration(seconds: 2);
  static const _firstRetry = Duration(seconds: 2);
  static const _longestRetry = Duration(seconds: 30);
  static const _connectTimeout = Duration(seconds: 10);
  static const _silenceTimeout = Duration(seconds: 40);

  final ChannelFactory _open;
  final Uri _uri;
  final void Function() _onChange;
  final void Function() _onPoll;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _messages;
  Timer? _poll;
  Timer? _retry;
  Timer? _silence;
  Duration _retryDelay = _firstRetry;
  bool _closed = false;

  Future<void> start() async {
    try {
      final channel = _channel = _open(_uri);
      await channel.ready.timeout(_connectTimeout);
      if (_closed) return;
      _poll?.cancel();
      _poll = null;
      _retryDelay = _firstRetry;
      _expectMessage();
      _messages = channel.stream.listen(
        (_) {
          _expectMessage();
          _onChange();
        },
        onError: (Object _) => _fallBack(),
        onDone: _fallBack,
        cancelOnError: true,
      );
    } on Exception {
      // Blocked or not reachable: polling takes over.
      _fallBack();
    }
  }

  void _expectMessage() {
    _silence?.cancel();
    _silence = Timer(_silenceTimeout, _fallBack);
  }

  void _fallBack() {
    if (_closed) return;
    _drop();
    if (_poll == null) {
      _poll = Timer.periodic(pollInterval, (_) => _onPoll());
      _onPoll();
    }
    _retry = Timer(_retryDelay, start);
    final next = _retryDelay * 2;
    _retryDelay = next > _longestRetry ? _longestRetry : next;
  }

  void _drop() {
    _silence?.cancel();
    _messages?.cancel();
    _messages = null;
    _channel?.sink.close().ignore();
    _channel = null;
  }

  void close() {
    _closed = true;
    _poll?.cancel();
    _retry?.cancel();
    _drop();
  }
}

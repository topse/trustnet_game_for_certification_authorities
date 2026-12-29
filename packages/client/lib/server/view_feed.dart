import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'api_client.dart';
import 'countdown.dart';
import 'live_updates.dart';

/// The model of a view: what the server last said, kept up to date.
class ViewFeed<T extends Object> extends ChangeNotifier {
  ViewFeed({
    required this._fetch,
    required LiveUpdates Function({
      required void Function() onChange,
      required void Function() onPoll,
    })
    live,
    required Clock clock,
    this._roundOf,
  }) : countdown = Countdown(clock) {
    _live = live(onChange: refresh, onPoll: _poll);
  }

  final Future<T> Function() _fetch;
  final RoundStatus? Function(T data)? _roundOf;

  late final LiveUpdates _live;

  final Countdown countdown;

  /// The last answer; it stays when the connection is lost. Null while loading.
  T? get data => _data;
  T? _data;

  bool get connectionLost => _connectionLost;
  bool _connectionLost = false;

  bool _fetching = false;

  /// Something changed since the running request was sent.
  bool _again = false;

  /// The answer of the running request is older than what is shown.
  bool _superseded = false;
  bool _disposed = false;

  /// Starts fetching and following changes. With [data] the view is already
  /// known, and the server's first message on the channel confirms it.
  void start([T? data]) {
    if (data != null) {
      _show(data);
    } else {
      refresh();
    }
    _live.start();
  }

  /// One request at a time, so that answers can't overtake each other. An
  /// answer is shown even if something changed meanwhile: otherwise a slow
  /// network could keep the view empty for good.
  Future<void> refresh() async {
    if (_fetching) {
      _again = true;
      return;
    }
    _fetching = true;
    // An unexpected error must not stop all further requests.
    try {
      do {
        _again = _superseded = false;
        try {
          final data = await _fetch();
          if (_disposed) return;
          if (!_superseded) _show(data);
        } on ApiException {
          if (_disposed) return;
          _lose();
        }
      } while (_again);
    } finally {
      _fetching = false;
    }
  }

  /// A tick while a request is running would only ask for the same again.
  void _poll() {
    if (!_fetching) refresh();
  }

  /// Takes over an answer that came with another request; it is newer than
  /// whatever is being fetched. As it may itself have been overtaken on its way,
  /// the view is fetched once more.
  void put(T data) {
    if (_fetching) _superseded = true;
    _show(data);
    refresh();
  }

  void _show(T data) {
    _data = data;
    _connectionLost = false;
    final round = _roundOf?.call(data);
    countdown.show(round?.remaining, paused: round?.paused ?? false);
    notifyListeners();
  }

  void _lose() {
    if (_connectionLost) return;
    _connectionLost = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _live.close();
    countdown.dispose();
    super.dispose();
  }
}

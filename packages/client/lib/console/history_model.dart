import 'package:flutter/foundation.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../server/api_client.dart';
import 'console_model.dart';

/// The history, fetched again whenever the console hears of something new.
class HistoryModel extends ChangeNotifier {
  HistoryModel(this.console) {
    console.addListener(_follow);
    _follow();
  }

  final ConsoleModel console;

  /// The last answer; null while there is none.
  HistoryView? get history => _history;
  HistoryView? _history;

  ApiException? get failure => _failure;
  ApiException? _failure;

  ConsoleView? _view;
  bool _fetching = false;
  bool _again = false;
  bool _disposed = false;

  void _follow() {
    final view = console.feed.data?.view;
    if (view == null || identical(view, _view)) return;
    _view = view;
    load();
  }

  Future<void> load() async {
    if (_fetching) {
      _again = true;
      return;
    }
    _fetching = true;
    try {
      do {
        _again = false;
        try {
          final history = await console.history();
          if (_disposed) return;
          _history = history;
          _failure = null;
        } on ApiException catch (failure) {
          if (_disposed) return;
          _failure = failure;
        }
        notifyListeners();
      } while (_again);
    } finally {
      _fetching = false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    console.removeListener(_follow);
    super.dispose();
  }
}

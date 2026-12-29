import 'package:flutter/foundation.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../server/api_client.dart';
import 'company_model.dart';

/// The rounds the company has behind it, fetched whenever the server has
/// something new while they can be seen.
class SettlementsModel extends ChangeNotifier {
  SettlementsModel(this.company) {
    company.addListener(_follow);
    _follow();
  }

  final CompanyModel company;

  /// The last answer; null while there is none.
  List<RoundSettlement>? get rounds => _rounds;
  List<RoundSettlement>? _rounds;

  /// Why the last request gave none.
  ApiException? get failure => _failure;
  ApiException? _failure;

  /// Which of them the user has opened or closed, over what is open at first.
  final _toggled = <String>{};

  bool toggled(String key) => _toggled.contains(key);

  void toggle(String key) {
    _toggled.contains(key) ? _toggled.remove(key) : _toggled.add(key);
    notifyListeners();
  }

  CompanyView? _view;
  String? _slug;
  bool _fetching = false;
  bool _again = false;
  bool _disposed = false;

  void _follow() {
    final view = company.feed.data?.company;
    if (identical(view, _view)) return;
    _view = view;
    if (view?.slug != _slug) {
      _slug = view?.slug;
      _rounds = null;
      _failure = null;
      _toggled.clear();
      notifyListeners();
    }
    final state = view?.game.state;
    // What was shown belongs to the round before this one.
    if (state == GameState.round) {
      _toggled.clear();
      _rounds = null;
      _failure = null;
    }
    if (state == GameState.settlement || state == GameState.ended) load();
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
        final slug = _slug;
        try {
          final rounds = await company.settlements();
          if (_disposed) return;
          if (slug != _slug) continue;
          _rounds = rounds.rounds;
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
    company.removeListener(_follow);
    super.dispose();
  }
}

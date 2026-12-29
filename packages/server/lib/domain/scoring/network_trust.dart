import 'dart:math';

import '../game/game_config.dart';

/// An amount of trust in tenths, the precision of Spielregeln §9. Whole numbers
/// keep the sum of many cases exact.
typedef Tenths = int;

/// As shown to people.
int rounded(Tenths amount) => (amount / 10).round();

/// The trust of the network, which all companies share (Spielregeln §9).
class NetworkTrust {
  NetworkTrust(this.values) : _now = values.start * 10;

  final TrustValues values;

  Tenths _now;
  Tenths get now => _now;

  bool _recovers = false;

  /// Every round begins with some recovery, except the first, a [repeated] one
  /// and the one after an outage the class went on from.
  void startRound({required bool repeated}) {
    if (_recovers && !repeated) {
      _now = min(_now + values.recovery * 10, values.start * 10);
    }
    _recovers = true;
  }

  void suffer(Tenths damage) => _now = max(0, _now - damage);

  /// The round that led to an outage is played again from the trust it began
  /// with.
  void restore(Tenths before) => _now = before;

  void continueAfterOutage() {
    _now = values.afterOutage * 10;
    _recovers = false;
  }

  /// What one case takes in a class of this many operational [companies].
  Tenths damageOf(int value, {required int companies}) =>
      (value * 10 * values.referenceCompanies / max(2, companies)).round();
}

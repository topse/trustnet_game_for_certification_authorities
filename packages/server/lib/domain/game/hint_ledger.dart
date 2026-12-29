import 'package:trustnet_shared/trustnet_shared.dart' show ApiErrorCode;

import 'refusal.dart';

/// How many levels are [bought] and what the next one takes from the score;
/// null after the last one.
typedef HintState = ({int bought, int? next});

/// Which hints have been paid for (Spielregeln §6.4). What they say does not
/// matter here.
class HintLedger {
  HintLedger(this.prices);

  /// What each level takes from the score, the first first.
  final List<int> prices;

  /// The levels by the id of the case. Ids never come back, so what is bought
  /// vanishes with its case.
  final _bought = <String, int>{};

  HintState on(String caseId) {
    final bought = _bought[caseId] ?? 0;
    return (
      bought: bought,
      next: bought < prices.length ? prices[bought] : null,
    );
  }

  /// Returns what the [level] takes from the score. It has to be the next one,
  /// so that two devices don't buy two.
  int buy(String caseId, int level) {
    final (:bought, :next) = on(caseId);
    if (next == null || level != bought + 1) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    _bought[caseId] = level;
    return next;
  }
}

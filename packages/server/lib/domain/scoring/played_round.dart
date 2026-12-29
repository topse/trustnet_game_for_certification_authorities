import '../game/company.dart';
import 'network_trust.dart';
import 'ranking.dart';
import 'scoring_event.dart';

/// One run of a round; a repeated round is another one with the same [number].
class PlayedRound {
  PlayedRound({required this.number, required this.trustBefore});

  final int number;

  /// The network's trust the round began with.
  final Tenths trustBefore;

  /// The oldest first.
  final List<ScoringEvent> events = [];

  Tenths get damage => events.fold(0, (sum, event) => sum + event.damage);

  /// Both are known from the end of the round on.
  late final Tenths trustAfter;
  late final List<Standing> ranking;

  Iterable<ScoringEvent> eventsOf(Company company) =>
      events.where((event) => event.company == company);
}

import 'package:dart_mappable/dart_mappable.dart';

import 'duration_mapper.dart';

part 'game_status.mapper.dart';

/// Spielregeln §1.
@MappableEnum()
enum GameState { lobby, tutorial, ready, round, settlement, ended }

@MappableClass()
class GameStatus with GameStatusMappable {
  const GameStatus({required this.state, this.round});

  final GameState state;

  /// The upcoming round in [GameState.ready], the current one in
  /// [GameState.round], the last one played from [GameState.settlement] on.
  final RoundStatus? round;
}

@MappableClass(includeCustomMappers: [DurationMapper()])
class RoundStatus with RoundStatusMappable {
  const RoundStatus({
    required this.number,
    required this.topic,
    this.remaining,
    this.untilHalftime,
    this.paused = false,
    this.last = false,
  });

  final int number;
  final String topic;

  /// Time left when the server answered; only during [GameState.round].
  ///
  /// A duration instead of an end time, because the clocks of the devices may
  /// be wrong.
  final Duration? remaining;

  /// Time left until the companies are told to swap desks; null once that is
  /// over, and outside [GameState.round].
  final Duration? untilHalftime;

  final bool paused;

  /// Whether no further round follows this one.
  final bool last;
}

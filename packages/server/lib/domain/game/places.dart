import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart' show ApiErrorCode;

import 'hex.dart';
import 'refusal.dart';

/// A case with a deadline that stands on one of the places of a workplace.
abstract interface class TimedCase {
  /// Random; nothing can be read from it.
  String get id;

  /// In game time. From this moment on the case has expired.
  Duration get deadline;
}

/// The id of a new case.
String newCaseId(Random random) =>
    hexWithColons(List.generate(16, (_) => random.nextInt(256)));

/// One place for an open case. [T] is what is left of a closed one.
class Place<C extends TimedCase, T> {
  C? open;

  /// What stood here until just now; null as soon as the next case is there.
  T? lastClosed;

  /// In game time; null while there is nothing to wait for.
  Duration? refillAt;
}

/// The places of one workplace and their time: a case expires at its deadline
/// and a free place is filled again after a while (Spielregeln §4.3). All times
/// are game time.
class Places<C extends TimedCase, T> {
  Places({
    required this.count,
    required this.refillDelay,
    required this.expiredCase,
  }) {
    clear();
  }

  final int count;
  final Duration refillDelay;

  /// What is left of a case that has expired.
  final T Function(C) expiredCase;

  late List<Place<C, T>> _places;
  List<Place<C, T>> get all => List.unmodifiable(_places);

  int _expired = 0;

  /// How many cases have passed their deadline.
  int get expired => _expired;

  /// The open cases.
  Iterable<C> get open => [for (final place in _places) ?place.open];

  /// When the next case expires or the next place is refilled.
  Iterable<Duration> get events => [
    for (final place in _places) ?place.open?.deadline ?? place.refillAt,
  ];

  /// Closes the cases whose deadline has passed; says whether there were any.
  bool expire(Duration now) {
    var any = false;
    for (final place in _places) {
      final open = place.open;
      if (open == null || now < open.deadline) continue;
      close(place, expiredCase(open), at: open.deadline);
      _expired++;
      any = true;
    }
    return any;
  }

  /// Asks [next] for a case for every free place whose waiting time is over;
  /// null leaves the place free until the next call. Says whether there is a
  /// new case.
  bool fill(Duration now, C? Function(Place<C, T>) next) {
    var any = false;
    for (final place in _places) {
      final waiting = place.refillAt;
      if (place.open != null || (waiting != null && now < waiting)) continue;
      place.refillAt = null;
      final opened = next(place);
      if (opened == null) continue;
      place
        ..open = opened
        ..lastClosed = null;
      any = true;
    }
    return any;
  }

  /// The place of the open case with this [id].
  Place<C, T> of(String id) => _places.firstWhere(
    (place) => place.open?.id == id,
    orElse: () => throw const Refusal(ApiErrorCode.caseClosed),
  );

  void close(Place<C, T> place, T closed, {required Duration at}) {
    place
      ..open = null
      ..lastClosed = closed
      ..refillAt = at + refillDelay;
  }

  /// The round is over: open cases are discarded without any consequence.
  void clear() => _places = List.generate(count, (_) => Place<C, T>());
}

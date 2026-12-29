import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart' show ApiErrorCode;

import 'hex.dart';
import 'refusal.dart';

/// A case that stands on one of the places of a workplace.
abstract interface class PlacedCase {
  /// Random; nothing can be read from it.
  String get id;

  /// By the company's clock. From this moment on the case has expired. Null for a
  /// briefing case, which has none.
  Duration? get deadline;

  /// Whether this is a briefing case (Spielregeln §7).
  bool get briefing;
}

/// The id of a new case.
String newCaseId(Random random) =>
    hexWithColons(List.generate(16, (_) => random.nextInt(256)));

/// One place for an open case. [T] is what is left of a closed one, [J] a
/// verdict.
class Place<C extends PlacedCase, T, J> {
  C? open;

  /// A briefing case that has been judged; it keeps the place until the company
  /// has read why.
  J? judgedBriefing;

  /// What stood here until just now; null as soon as the next case is there.
  T? lastClosed;

  /// By the company's clock; null if there is nothing to wait for.
  Duration? refillAt;
}

/// A place at one moment; [remaining] belongs to [open] and is null for a
/// briefing case.
typedef PlaceState<C, T, J> = ({
  C? open,
  Duration? remaining,
  J? judgedBriefing,
  T? lastClosed,
});

/// The places of one workplace and their time: a case expires at its deadline
/// and a free place is filled again after a while (Spielregeln §4.3). All times
/// are by the company's clock.
class Places<C extends PlacedCase, T, J> {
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

  late List<Place<C, T, J>> _places;
  List<Place<C, T, J>> get all => List.unmodifiable(_places);

  int _expired = 0;

  /// How many cases have passed their deadline.
  int get expired => _expired;

  /// The open cases.
  Iterable<C> get open => [for (final place in _places) ?place.open];

  /// When the next case expires or the next place is refilled. A place whose
  /// waiting time is over [now] waits for something else.
  Iterable<Duration> eventsAfter(Duration now) => [
    for (final place in _places)
      if (place.open?.deadline ?? place.refillAt case final event?
          when event > now)
        event,
  ];

  /// Closes the cases whose deadline has passed and returns them.
  List<C> expire(Duration now) {
    final expired = <C>[];
    for (final place in _places) {
      final open = place.open;
      final deadline = open?.deadline;
      if (open == null || deadline == null || now < deadline) continue;
      close(place, expiredCase(open), at: deadline);
      expired.add(open);
    }
    _expired += expired.length;
    return expired;
  }

  /// Whether a briefing case is on, judged or not. Until it is closed the other
  /// places stay empty, so that no deadline passes while the company learns the
  /// new rule.
  bool get inBriefing => _places.any(
    (place) => place.judgedBriefing != null || (place.open?.briefing ?? false),
  );

  /// Asks [next] for a case for every free place whose waiting time is over;
  /// null leaves the place free until the next call. A briefing case is
  /// [single]: only the first place gets it. Says whether there is a new case;
  /// if not, nothing has changed.
  bool fill(
    Duration now,
    C? Function(Place<C, T, J>) next, {
    bool single = false,
  }) {
    if (inBriefing) return false;
    var any = false;
    for (final place in single ? _places.take(1) : _places) {
      final waiting = place.refillAt;
      if (place.open != null || (waiting != null && now < waiting)) continue;
      final opened = next(place);
      if (opened == null) continue;
      place
        ..open = opened
        ..lastClosed = null
        ..refillAt = null;
      any = true;
    }
    return any;
  }

  List<PlaceState<C, T, J>> statesAt(Duration now) => [
    for (final place in _places)
      (
        open: place.open,
        remaining: switch (place.open?.deadline) {
          final deadline? => deadline - now,
          null => null,
        },
        judgedBriefing: place.judgedBriefing,
        lastClosed: place.lastClosed,
      ),
  ];

  /// The open case with this [id], if there is one.
  C? openWith(String id) => open.where((open) => open.id == id).firstOrNull;

  /// The place of the open case with this [id].
  Place<C, T, J> of(String id) => _places.firstWhere(
    (place) => place.open?.id == id,
    orElse: () => throw const Refusal(ApiErrorCode.caseClosed),
  );

  void close(Place<C, T, J> place, T closed, {required Duration at}) {
    place
      ..open = null
      ..lastClosed = closed
      ..refillAt = at + refillDelay;
  }

  /// The [verdict] on a briefing case leaves it on its place.
  void judgeBriefing(Place<C, T, J> place, J verdict) => place
    ..open = null
    ..judgedBriefing = verdict;

  /// Frees the place of the judged briefing case that [isMeant]; says whether
  /// there was one. It is filled again at once: the company has had its time
  /// while reading.
  bool closeBriefing(bool Function(J) isMeant) {
    for (final place in _places) {
      final judged = place.judgedBriefing;
      if (judged == null || !isMeant(judged)) continue;
      place.judgedBriefing = null;
      return true;
    }
    return false;
  }

  /// The round is over: open cases are discarded without any consequence.
  void clear() => _places = List.generate(count, (_) => Place<C, T, J>());
}

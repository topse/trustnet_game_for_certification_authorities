import 'dart:math';

import '../catalog/attacks.dart';

/// Which attack a workplace of a company gets next (Spielregeln §4.4): each of
/// them once before one comes again, in random order and never the same twice
/// in a row, those of the running round more often than older ones.
class AttackRotation<A extends Attack> {
  AttackRotation({required this.random, required this.currentRoundWeight});

  final Random random;
  final int currentRoundWeight;

  /// Those seen since all of them have been seen once, and the last one.
  final Set<A> _seen = {};
  A? _last;

  /// One of the [attacks] introduced up to the [round]; there has to be one.
  A draw(Iterable<A> attacks, {required int round}) {
    final eligible = attacks.where((a) => a.round <= round).toList();
    var left = eligible.where((a) => !_seen.contains(a)).toList();
    if (left.isEmpty) {
      _seen.removeAll(eligible);
      // Not the same twice in a row where one round through them ends.
      left = eligible.where((a) => a != _last).toList();
      if (left.isEmpty) left = eligible;
    }
    final weighted = [
      for (final attack in left)
        for (
          var i = 0;
          i < (attack.round == round ? currentRoundWeight : 1);
          i++
        )
          attack,
    ];
    final drawn = weighted[random.nextInt(weighted.length)];
    saw(drawn);
    return drawn;
  }

  /// The company gets this [attack] without its having been drawn.
  void saw(A attack) {
    _seen.add(attack);
    _last = attack;
  }
}

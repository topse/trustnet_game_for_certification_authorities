import 'dart:math';

/// Who has played against whom in one game, and who does next (Spielregeln
/// §14.6).
class Pairings<T> {
  Pairings(this._random);

  final Random _random;
  final _met = <T, Set<T>>{};

  /// The members of a [group] play against each other.
  void met(List<T> group) {
    for (final one in group) {
      _met.putIfAbsent(one, () => {}).addAll([
        for (final other in group)
          if (other != one) other,
      ]);
    }
  }

  /// Groups of two, and one of three if the number of [players] is odd, with as
  /// few as possible that have [met]. There are at least two players.
  List<List<T>> draw(List<T> players) {
    if (players.length < 2) throw ArgumentError.value(players, 'players');
    final shuffled = [...players]..shuffle(_random);
    for (var repeats = 0; ; repeats++) {
      final groups = _split(shuffled, repeats);
      if (groups != null) return groups;
    }
  }

  bool _haveMet(T one, T other) => _met[one]?.contains(other) ?? false;

  /// Null if it takes more than so many [repeats].
  List<List<T>>? _split(List<T> players, int repeats) {
    if (players.isEmpty) return const [];
    int choices(T one) =>
        players.where((other) => other != one && !_haveMet(one, other)).length;
    // Whoever has the least choice goes first, so that a dead end shows early.
    final one = players.reduce((a, b) => choices(b) < choices(a) ? b : a);
    final others = [
      for (final other in players)
        if (other != one) other,
    ];
    List<List<T>>? withGroup(List<T> group) {
      var left = repeats;
      for (final (index, a) in group.indexed) {
        for (final b in group.skip(index + 1)) {
          if (_haveMet(a, b)) left--;
        }
      }
      if (left < 0) return null;
      final rest = _split([
        for (final player in players)
          if (!group.contains(player)) player,
      ], left);
      return rest == null ? null : [group, ...rest];
    }

    if (players.length != 3) {
      for (final other in others) {
        if (withGroup([one, other]) case final groups?) return groups;
      }
    }
    if (players.length.isOdd) {
      for (final (index, second) in others.indexed) {
        for (final third in others.skip(index + 1)) {
          if (withGroup([one, second, third]) case final groups?) return groups;
        }
      }
    }
    return null;
  }
}

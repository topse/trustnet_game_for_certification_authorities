import 'package:trustnet_shared/trustnet_shared.dart';

/// What became of the stored game when the server started.
sealed class Restoration {
  const Restoration();

  /// For the facilitator.
  String get message;
}

class GameRestored extends Restoration {
  const GameRestored({
    required this.companies,
    required this.status,
    required this.otherConfig,
  });

  final int companies;
  final GameStatus status;

  /// Whether the numbers the server was started with are not those of the game.
  final bool otherConfig;

  @override
  String get message {
    final GameStatus(:state, :round) = status;
    final where = switch (state) {
      GameState.lobby => 'Lobby',
      GameState.tutorial => 'Tutorial',
      GameState.ready => 'bereit für Runde 1',
      GameState.round => 'Runde ${round!.number} (pausiert)',
      GameState.settlement => 'Abrechnung von Runde ${round!.number}',
      GameState.ended => 'Ende',
    };
    final count = companies == 1 ? '1 Firma' : '$companies Firmen';
    return [
      'Gespeichertes Spiel fortgesetzt: $count, $where.',
      if (otherConfig)
        'Die Konfiguration ist inzwischen eine andere. Dieses Spiel behält '
            'seine Zahlenwerte; die neuen gelten ab „Neues Spiel“ im Leitstand.',
    ].join('\n');
  }
}

/// A new game has begun instead.
class RestorationFailed extends Restoration {
  const RestorationFailed(this.reason);

  RestorationFailed.atStep(int number, int total)
    : this(
        'Schritt $number von $total ergibt nicht mehr dasselbe (andere '
        'Programmversion oder beschädigte Datei)',
      );

  static const unreadable = RestorationFailed(
    'Es ist beschädigt oder stammt von einer anderen Programmversion',
  );
  static const otherAuthorities = RestorationFailed(
    'Root oder Nachbarfirmen sind inzwischen andere',
  );

  final String reason;

  @override
  String get message =>
      'Das gespeicherte Spiel ließ sich nicht fortsetzen: $reason.\n'
      'Ein neues Spiel hat begonnen. Das alte bleibt in der Datei, bis im '
      'Leitstand „Neues Spiel“ gewählt wird. Solange im neuen noch nichts '
      'geschehen ist, versucht der nächste Start das alte erneut.';
}

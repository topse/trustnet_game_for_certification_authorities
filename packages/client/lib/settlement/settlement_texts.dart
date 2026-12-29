import 'package:trustnet_shared/trustnet_shared.dart';

/// The German texts around resolutions, chain pictures and rankings
/// (Bildschirme.md §2.10, §2.14, §2.17).
abstract final class SettlementTexts {
  static String isCa(bool isCa) => 'CA: ${isCa ? 'Ja' : 'Nein'}';
  static String origin(ChainOrigin origin) => switch (origin) {
    ChainOrigin.presented => 'vorgelegt',
    ChainOrigin.sentAlong => 'mitgeschickt',
    ChainOrigin.directory => 'aus dem Verzeichnis',
  };
  static const anchor = 'Vertrauensanker';
  static const anchorHyphenated = 'Vertrauens-\nanker';
  static const noAnchor = 'kein Vertrauensanker';
  static const matches = 'Signatur passt';
  static const matchesNot = 'Signatur passt nicht';
  static const flawless = 'einwandfrei';
  static String defect(String text) => 'Mangel: $text';

  /// Read aloud for one arrow.
  static String link(String holder, String key, {required bool matches}) =>
      'Die Signatur von $holder passt '
      '${matches ? '' : 'nicht '}zum Schlüssel von $key.';
  static String end(String reason) =>
      'Die Kette endet ohne Vertrauensanker: $reason';

  static const chainTitle = 'Kettenbild';
  static String rightVerdict(String verdict) => 'Richtig wäre: $verdict';
  static const decisive = 'Darauf kommt es an';

  static const right = 'Richtig';
  static const wrong = 'Falsch';
  static const notRight = 'Nicht richtig';

  static String place(int rank) => '$rank.';
  static String points(int points) => '$points Punkte';
  static String shortPoints(int points) => '$points P.';
  static const own = 'ihr';
  static const same = 'gleich';
  static const newcomer = 'neu';

  /// Read aloud; [change] is positive for a climb.
  static String change(int? change) => switch (change) {
    null => 'neu in der Rangliste',
    0 => 'Rang unverändert',
    1 => 'einen Platz höher',
    -1 => 'einen Platz tiefer',
    > 0 => '$change Plätze höher',
    _ => '${-change} Plätze tiefer',
  };
  static const noRanking = 'Noch keine Firma in der Rangliste.';

  static String result(ClassResult result) => switch (result) {
    ClassResult.stable => 'stabil',
    ClassResult.damaged => 'angeschlagen',
    ClassResult.critical => 'kritisch',
  };
  static String classResult(ClassResult result) =>
      'Das Netz ist ${SettlementTexts.result(result)}.';
  static const trust = 'Netzvertrauen';
}

/// The German texts around the workbench at a station. Orders, answers and
/// explanations come from the server.
abstract final class StationTexts {
  static const step = 'Schritt';
  static const loading = 'Wird geladen …';
  static const begin = 'Station beginnen';
  static const next = 'Weiter';
  static const again = 'Noch einmal';
  static const restart = 'Von vorn beginnen';
  static const passed = 'Station bestanden';
  static String points(int points) => '+$points Punkte';
  static const tamper = 'Inhalt verändern';
  static const restore = 'Zurücksetzen';
  static String publicKeyOf(String name) => 'öffentlicher Schlüssel von $name';
  static String right(String answer) => 'Richtig: $answer';
  static const wrong = 'falsch';
}

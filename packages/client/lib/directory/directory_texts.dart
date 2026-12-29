/// The German texts of the directory.
abstract final class DirectoryTexts {
  static const title = 'Verzeichnis';
  static const loading = 'Wird geladen …';
  static const close = 'Schließen';
  static const root = 'TrustNet Root';
  static const companies = 'Firmen';
  static const noCompanies = 'Noch keine Firma im Verzeichnis.';
  static const own = 'Deine Firma';
  static const fingerprint = 'Fingerabdruck (SHA-256):';
  static const download = 'Herunterladen';

  static const revocationList = 'Sperrliste';
  static const noRevocationList = 'Keine Sperrliste veröffentlicht';
  static const hideRevocationList = 'Sperrliste zuklappen';
  static String publishedAt(String time) => 'Veröffentlicht am $time';
  static const serialNumbers = 'Gesperrte Seriennummern:';
  static const serialList = 'Liste der gesperrten Seriennummern';
  static String revocationListOf(String company) => 'Sperrliste von $company';
  static String hideRevocationListOf(String company) =>
      'Sperrliste von $company zuklappen';
  static const noSerialNumbers = 'Die Liste enthält keine Seriennummer.';
  static String serialCount(int count) => count == 1
      ? 'Auf der Liste steht 1 Seriennummer.'
      : 'Auf der Liste stehen $count Seriennummern.';
}

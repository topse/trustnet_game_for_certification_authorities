/// The German texts of the projection.
abstract final class ProjectionTexts {
  static const title = 'TrustNet';
  static const loading = 'Wird geladen …';
  static String qrCode(String address) => 'QR-Code für $address';
  static const companies = 'Firmen';
  static const noCompanies = 'Noch keine Firma.';
  static String round(int number) => 'Runde $number';
  static String nextRound(int number, String topic) => 'Runde $number: $topic';
  static const pause = 'Pause';

  static const tutorialTitle = 'Tutorial';
  static const tutorialText =
      'Die Firmen arbeiten am Tutorial. Den Fortschritt je Firma zeigt diese '
      'Version noch nicht.';
  static const settlementTitle = 'Abrechnung';
  static const settlementText =
      'Die Runde ist vorbei. Die Auflösung an der Projektion gibt es in dieser '
      'Version noch nicht.';
  static const endedTitle = 'Endstand';
  static const endedText =
      'Das Spiel ist zu Ende. Den Endstand gibt es in dieser Version noch '
      'nicht.';
}

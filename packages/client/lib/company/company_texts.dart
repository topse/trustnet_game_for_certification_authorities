import 'package:trustnet_shared/trustnet_shared.dart';

import '../server/api_client.dart';
import 'xca_language.dart';

/// The German texts of the company view.
abstract final class CompanyTexts {
  static const loading = 'Wird geladen …';

  static const foundTitle = 'Neue Firma gründen';
  static const nameLabel = 'Firmenname';
  static const foundButton = 'Firma gründen';

  static const joinTitle = 'Einer Firma beitreten';
  static const codeLabel = 'Beitrittscode (6 Ziffern)';
  static const joinButton = 'Beitreten';

  static const downloadXca = 'XCA 2.9.0 herunterladen';

  static const sessionLost =
      'Der Server kennt deine Anmeldung nicht mehr, vielleicht hat die '
      'Spielleitung ein neues Spiel begonnen. Gründe deine Firma neu oder '
      'tritt ihr mit dem Code bei.';

  static const foundedTitle = 'Firma gegründet';
  static String slug(String slug) => 'Kürzel: $slug';
  static String namespace(String namespace) => 'Namensraum: $namespace';
  static const joinCode = 'Beitrittscode';
  static const joinCodeHint =
      'Mit diesem Code meldet sich dein Teampartner an.';
  static const proceed = 'Weiter';

  static const leave = 'Firma verlassen';
  static String leaveConsequence(CompanyView company) =>
      company.vanishesOnLeaving
      ? 'Kein anderes Gerät ist bei „${company.name}“ angemeldet. Wenn du die '
            'Firma verlässt, verschwindet sie, und ihr Name wird wieder frei.'
      : '„${company.name}“ bleibt bestehen. Mit dem Beitrittscode '
            '${company.joinCode} kannst du wieder beitreten.';

  static const showCode = 'Beitrittscode anzeigen';

  static String score(int points, int trust) =>
      'Punkte: $points · Netzvertrauen: $trust';
  static const briefings = 'Dienstanweisungen';
  static const closeBriefings = 'Schließen';
  static const noBriefings = 'Noch keine Dienstanweisung.';
  static String briefingNumber(int number) => 'Dienstanweisung Nr. $number';
  static const understood = 'Verstanden';

  static const youIssued = 'Ihr habt ausgestellt.';
  static String youRefused(String? reason) =>
      reason == null ? 'Ihr habt abgelehnt.' : 'Ihr habt abgelehnt: $reason.';
  static String youRejected(String? reason) =>
      reason == null ? 'Ihr habt abgewiesen.' : 'Ihr habt abgewiesen: $reason.';

  static const settlement = 'Abrechnung';
  static const noSettlement = 'Für diese Runde gibt es bei euch nichts.';
  static String leftComplaints(List<String> customers, {required bool last}) =>
      'Noch offene Reklamationen (${customers.join(', ')}) '
      '${last ? 'verfallen mit dem Spielende' : 'könnt ihr in der nächsten '
                'Runde beheben'}.';
  static String leftNotice(String hostName, String serialNumber) =>
      'Noch offene Eilmeldung: Das Zertifikat für $hostName (Seriennummer '
      '$serialNumber) ist noch nicht gesperrt. Veröffentlicht eure Sperrliste, '
      'das geht auch schon jetzt.';
  static String whatNext({required bool last}) => last
      ? 'Das war die letzte Runde. Wie es weitergeht, entscheidet die '
            'Spielleitung.'
      : 'Die nächste Runde startet die Spielleitung.';
  static String roundPoints(int points) =>
      'Punkte in dieser Runde: ${_signed(points)}';
  static String total(int total) => 'Punktestand: $total';
  static String rank(int rank, int count) => 'Rang $rank von $count';
  static String trustBefore(int trust) => 'Netzvertrauen vorher: $trust';
  static const trustNow = 'Netzvertrauen nachher';
  static const verdicts = 'Eure Urteile';
  static const hintsAndSideTask = 'Hinweise und Sonderauftrag';
  static String boughtHints(int count, int points) =>
      'Gekaufte Hinweise: $count · Punkte: ${_signed(points)}';
  static const noOwnVerdicts = 'Ihr habt in dieser Runde nichts entschieden.';
  static String ownCertificates(int trusted, int rejected) =>
      'Eure Zertifikate bei anderen Firmen: $trusted-mal vertraut, '
      '$rejected-mal abgewiesen.';
  static const expiredStamp = 'Abgelaufen';
  static const stillOpenStamp = 'Noch offen';
  static String ownReason(String reason) => 'Euer Grund: $reason';
  static const showResolution = 'Auflösung zeigen';
  static const hideResolution = 'Auflösung zuklappen';

  static String caseKind(SettledCase item) => [
    item.desk == Desk.counter ? 'Schalter' : 'Pforte',
    if (item.notice) 'Eilmeldung',
    if (item.briefing) 'Einweisung (zählt nicht)',
    if (item.complaint) 'Reklamation',
  ].join(' · ');

  static String casePoints(SettledCase item) => [
    'Punkte: ${_signed(item.points)}',
    if (item.damage > 0) 'Schaden für das Netz: ${item.damage}',
  ].join(' · ');

  static String _signed(int number) => number > 0 ? '+$number' : '$number';

  static const standings = 'Endstand';
  static const allSettlements = 'Eure Abrechnungen';
  static String ownPlace(int rank, int count, int points) =>
      'Ihr seid auf Rang $rank von $count mit $points Punkten.';
  static String roundToRead(int number, int time) =>
      'Abrechnung Runde $number${time > 1 ? ' ($time. Durchlauf)' : ''}';
  static String round(int number, String topic) => 'Runde $number: $topic';
  static const pause = 'Pause';

  static (String title, String text) screen(
    GameState state, {
    required bool paused,
  }) => switch (state) {
    GameState.lobby => (
      'Lobby',
      'Deine Firma ist angemeldet. Warte, bis es losgeht.',
    ),
    GameState.tutorial => ('Tutorial', 'Das Tutorial ist freigegeben.'),
    GameState.ready => (
      'Bereit',
      'Warte, bis die Spielleitung die Runde startet.',
    ),
    GameState.round => (
      'Firmenpult',
      paused ? 'Die Runde ist pausiert.' : 'Die Runde läuft.',
    ),
    GameState.settlement => (
      settlement,
      'Wie es weitergeht, entscheidet die Spielleitung.',
    ),
    GameState.ended => (standings, 'Das Spiel ist zu Ende.'),
  };

  static const publishList = 'Sperrliste veröffentlichen';
  static const closePublishing = 'Schließen';
  static const publishListPasteLabel =
      'Oder füge den PEM-Text der Sperrliste ein (Strg+V)';
  static const listPublished =
      'Sperrliste veröffentlicht. Alle Firmen können sie jetzt abrufen.';
  static const ownList = 'Eure veröffentlichte Sperrliste';
  static const noOwnList = 'Ihr habt noch keine Sperrliste veröffentlicht.';
  static const publishingNotYet =
      'Eine Sperrliste lässt sich erst ab Runde 4 veröffentlichen.';
  static const listTooLarge =
      'Die Datei ist größer als 64 KB, eine Sperrliste ist viel kleiner. '
      'Exportiere in XCA nur die Sperrliste als PEM.';
  static const publishingHelp = 'So sperrst du in XCA';

  static List<String> publishingSteps(XcaLanguage xca) => switch (xca) {
    XcaLanguage.german => [
      '1. Reiter „Zertifikate“, Rechtsklick auf das Zertifikat, dann '
          '„Sperren“.',
      '2. Rechtsklick auf eure Firmen-CA, „CA“, dann „CRL erstellen“.',
      '3. Reiter „Sperrlisten“, Rechtsklick auf die neue Liste, dann „Export“ '
          'als PEM.',
      '4. Die Datei hier hochladen. Widerrufen in XCA allein genügt nicht.',
    ],
    XcaLanguage.english => [
      '1. Reiter „Certificates“, Rechtsklick auf das Zertifikat, dann '
          '„Revoke“.',
      '2. Rechtsklick auf eure Firmen-CA, „CA“, dann „Generate CRL“.',
      '3. Reiter „Revocation lists“, Rechtsklick auf die neue Liste, dann '
          '„Export“ als PEM.',
      '4. Die Datei hier hochladen. Widerrufen in XCA allein genügt nicht.',
    ],
  };

  /// As [failure], in words for a revocation list.
  static String publishingFailure(ApiException problem) => switch (problem) {
    RefusedException(code: ApiErrorCode.containsPrivateKey) =>
      'Diese Datei enthält einen privaten Schlüssel. Der private Schlüssel '
          'verlässt deine Firma nie. Exportiere nur die Sperrliste.',
    _ => failure(problem),
  };

  static String failure(ApiException failure) => switch (failure) {
    NoConnectionException() =>
      'Keine Verbindung zum Server. Prüfe das Netzwerk und versuche es noch '
          'einmal.',
    RefusedException(:final code) => switch (code) {
      ApiErrorCode.companyNameLength =>
        'Der Name muss 2 bis 24 Zeichen lang sein.',
      ApiErrorCode.companyNameReserved =>
        'Namen, die mit „TrustNet“ beginnen, sind nicht erlaubt. Wähle einen '
            'anderen.',
      ApiErrorCode.companyNameUnusable =>
        'Aus diesem Namen lässt sich kein Kürzel bilden. Nimm mindestens zwei '
            'Buchstaben oder Ziffern.',
      ApiErrorCode.companyNameTaken =>
        'Diesen Namen gibt es schon. Wähle einen anderen.',
      ApiErrorCode.unknownJoinCode =>
        'Zu diesem Code gibt es keine Firma. Frag dein Team nach dem Code und '
            'gib ihn noch einmal ein.',
      ApiErrorCode.notACsr =>
        'Das ist kein lesbarer Antrag. Exportiere in XCA im Reiter '
            '„Zertifikatsanträge“ (Certificate signing requests) genau einen Antrag als PEM (*.csr) und reiche '
            'diese Datei ein.',
      ApiErrorCode.csrSignatureInvalid =>
        'Die Signatur des Antrags passt nicht zu seinem Inhalt, die Datei ist '
            'wohl verändert worden. Exportiere den Antrag in XCA neu und reiche '
            'ihn noch einmal ein.',
      ApiErrorCode.csrKeyUnsuitable =>
        'Der Schlüssel des Antrags ist nicht RSA mit mindestens 2048 Bit. '
            'Erzeuge in XCA einen neuen RSA-Schlüssel mit 2048 Bit und damit '
            'einen neuen Antrag.',
      ApiErrorCode.containsPrivateKey =>
        'Diese Datei enthält einen privaten Schlüssel. Der private Schlüssel '
            'verlässt deine Firma nie. Exportiere nur den Antrag.',
      ApiErrorCode.notARevocationList =>
        'Das ist nicht genau eine lesbare Sperrliste. Exportiere in XCA im '
            'Reiter „Sperrlisten“ (Revocation lists) genau eine Liste als PEM '
            'und lade diese Datei hoch.',
      ApiErrorCode.revocationListSignatureInvalid =>
        'Diese Sperrliste ist nicht von eurer Firmen-CA unterschrieben. '
            'Erzeuge sie in XCA mit eurer jetzigen Firmen-CA neu (Rechtsklick '
            'auf die CA, „CA“, „CRL erstellen“ / „Generate CRL“).',
      ApiErrorCode.notDuringRound =>
        'Ein Firmen-CA-Zertifikat lässt sich nicht während einer Runde '
            'ersetzen. Versuche es nach der Runde noch einmal.',
      ApiErrorCode.actionNotPossible =>
        'Das geht gerade nicht, der Spielstand hat sich geändert. Sieh nach, '
            'was die Seite jetzt anbietet, und versuche es noch einmal.',
      ApiErrorCode.unknownCompany =>
        'Deine Firma gibt es auf dem Server nicht mehr. Lade die Seite neu.',
      // The view offers nothing that could be refused this way; the desk has
      // its own texts for what it sends.
      ApiErrorCode.caseClosed ||
      ApiErrorCode.notACertificate ||
      ApiErrorCode.certificateKeyMismatch ||
      ApiErrorCode.invalidRequest ||
      ApiErrorCode.unauthorized ||
      ApiErrorCode.wrongPassword ||
      ApiErrorCode.unknownAddress =>
        'Das hat nicht geklappt. Lade die Seite neu und versuche es noch '
            'einmal.',
    },
  };
}

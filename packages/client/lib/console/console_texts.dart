import 'package:trustnet_shared/trustnet_shared.dart';

import '../server/api_client.dart';

/// The German texts of the console.
abstract final class ConsoleTexts {
  static const title = 'Leitstand';
  static const loading = 'Wird geladen …';

  static const passwordLabel = 'Kennwort';
  static const logIn = 'Anmelden';
  static const sessionLost =
      'Der Server kennt diese Anmeldung nicht mehr, er wurde wohl neu '
      'gestartet. Melde dich neu an.';

  static String state(GameState state) =>
      'Zustand: ${switch (state) {
        GameState.lobby => 'Lobby',
        GameState.tutorial => 'Tutorial',
        GameState.ready => 'Bereit',
        GameState.round => 'Runde',
        GameState.settlement => 'Abrechnung',
        GameState.ended => 'Ende',
      }}';
  static String round(int number, String topic) => 'Runde $number: $topic';
  static const pause = 'Pause';
  static const noActions = 'Das Spiel ist zu Ende.';

  static String action(GameAction action, int? round) => switch (action) {
    GameAction.openTutorial => 'Tutorial freigeben',
    GameAction.skipTutorial => 'Tutorial überspringen',
    GameAction.prepareRounds => 'Spielphase vorbereiten',
    GameAction.startRound => 'Runde $round starten',
    GameAction.pauseRound => 'Pausieren',
    GameAction.resumeRound => 'Fortsetzen',
    GameAction.extendRound => '+2 Minuten',
    GameAction.endRound => 'Runde beenden',
    GameAction.startNextRound => 'Nächste Runde',
    GameAction.repeatRound => 'Runde wiederholen',
    GameAction.endGame => 'Spiel beenden',
  };

  /// What an action that needs a confirmation leads to; null for the others.
  static String? consequence(GameAction action, int? round) => switch (action) {
    GameAction.endRound =>
      'Die laufende Runde endet sofort und geht in die Abrechnung. Die '
          'Restzeit verfällt.',
    GameAction.repeatRound =>
      'Runde $round startet sofort noch einmal von vorn. Punkte und Schaden '
          'aus dem ersten Durchlauf bleiben bestehen.',
    GameAction.endGame =>
      'Das Spiel endet mit dem Endstand. Danach lässt sich keine Runde mehr '
          'starten.',
    GameAction.openTutorial ||
    GameAction.skipTutorial ||
    GameAction.prepareRounds ||
    GameAction.startRound ||
    GameAction.pauseRound ||
    GameAction.resumeRound ||
    GameAction.extendRound ||
    GameAction.startNextRound => null,
  };

  static const projection = 'Projektion';
  static const openProjection = 'Projektion öffnen';
  static const gameAddress = 'Adresse des Spiels:';
  static const chooseAddress = 'Welche Adresse zeigt die Projektion?';

  static const searchAddresses = 'Adressen neu suchen';
  static const noNetwork =
      'Es wurde kein Netzwerk gefunden, die Lernenden können deshalb nicht '
      'beitreten.';

  static const companies = 'Firmen';
  static const noCompanies = 'Noch keine Firma.';

  static String counterLine(CounterRecord counter) {
    final flawed = counter.issued.where((c) => c.defects.isNotEmpty).length;
    return 'Anträge: ${counter.open} offen · ${counter.issued.length} '
        'ausgestellt, davon $flawed mit Mangel · ${counter.expired} '
        'abgelaufen';
  }

  static String gateLine(GateRecord gate) {
    final wrong = gate.verdicts.where((v) => !v.decisionRight).length;
    return 'Pforte: ${gate.open} offen · ${gate.verdicts.length} beurteilt, '
        'davon $wrong falsch · ${gate.expired} abgelaufen';
  }

  static const gate = 'Pforte';
  static String gateCounts(GateRecord gate) =>
      'Offen: ${gate.open} · Abgelaufen: ${gate.expired}';
  static const noVerdicts = 'Noch keine Urteile.';
  static String verdict(GateVerdictRecord record) =>
      'Runde ${record.round} · ${record.target}';
  static String decision(GateVerdictRecord record) =>
      '${record.decision == Decision.trust ? 'vertraut' : 'abgewiesen'}: '
      '${record.decisionRight ? 'richtig' : 'falsch'}';
  static String reasonRight(bool right) =>
      'Grund ${right ? 'richtig' : 'falsch'}';
  static String complaint(ComplaintState state) =>
      'Reklamation: ${switch (state) {
        ComplaintState.open => 'offen',
        ComplaintState.resolved => 'behoben',
        ComplaintState.discarded => 'verworfen',
      }}';

  static const issuedCertificates = 'Ausgestellte Zertifikate';
  static const nothingIssued = 'Noch nichts ausgestellt.';
  static String issued(IssuedRecord record) =>
      'Runde ${record.round} · ${record.customerName}';
  static const flawless = 'ohne Mangel';
  static String defect(DefectNote defect, {required int round}) {
    final later = defect.effectiveFromRound > round
        ? ' (zählt erst ab Runde ${defect.effectiveFromRound})'
        : '';
    return 'Mangel: ${defect.text}$later';
  }

  static String devices(int count) => 'Angemeldete Geräte: $count';
  static String companyState(String state) => 'Zustand: $state';
  static const showJoinCode = 'Beitrittscode anzeigen';
  static String joinCode(String code) => 'Beitrittscode: $code';
  static const resetOnboarding = 'Betriebsaufnahme zurücksetzen';
  static const notResettableInRound =
      'Während einer Runde lässt sich die Betriebsaufnahme nicht zurücksetzen.';
  static const notResettableYet =
      'Die Firma ist nicht betriebsbereit, es gibt deshalb keine '
      'Betriebsaufnahme zurückzusetzen.';
  static const notResettableAfterGame =
      'Das Spiel ist zu Ende, die Betriebsaufnahme bleibt, wie sie ist.';
  static String resetConsequence(String company) =>
      '„$company“ ist dann nicht mehr betriebsbereit und kann einen neuen '
      'Antrag einreichen. Das alte Firmen-CA-Zertifikat bleibt im Verzeichnis, '
      'bis das neue es ersetzt. Mit dem alten Schlüssel ausgestellte '
      'Zertifikate gelten dann als fehlerhaft.';

  static const info = 'Info';
  static String version(String version) => 'TrustNet, Version $version';
  static const licences = 'Lizenzen';
  static const close = 'Schließen';

  static String failure(ApiException failure) => switch (failure) {
    NoConnectionException() =>
      'Keine Verbindung zum Server. Prüfe, ob er läuft, und versuche es noch '
          'einmal.',
    RefusedException(:final code) => switch (code) {
      ApiErrorCode.wrongPassword =>
        'Das Kennwort stimmt nicht. Es steht im Fenster des Servers.',
      ApiErrorCode.actionNotPossible =>
        'Das geht gerade nicht mehr, der Spielstand hat sich geändert. Nimm '
            'eine der Schaltflächen, die jetzt angeboten werden.',
      ApiErrorCode.unknownAddress =>
        'Unter dieser Adresse ist der Server nicht erreichbar. Wähle eine '
            'andere.',
      ApiErrorCode.notDuringRound =>
        'Während einer Runde lässt sich die Betriebsaufnahme nicht '
            'zurücksetzen. Warte, bis die Runde beendet ist.',
      ApiErrorCode.unknownCompany => 'Diese Firma gibt es nicht mehr.',
      // The console sends nothing that could be refused this way.
      ApiErrorCode.invalidRequest ||
      ApiErrorCode.unauthorized ||
      ApiErrorCode.companyNameLength ||
      ApiErrorCode.companyNameReserved ||
      ApiErrorCode.companyNameUnusable ||
      ApiErrorCode.companyNameTaken ||
      ApiErrorCode.unknownJoinCode ||
      ApiErrorCode.notACsr ||
      ApiErrorCode.csrSignatureInvalid ||
      ApiErrorCode.csrKeyUnsuitable ||
      ApiErrorCode.containsPrivateKey ||
      ApiErrorCode.caseClosed ||
      ApiErrorCode.notACertificate ||
      ApiErrorCode.certificateKeyMismatch =>
        'Das hat nicht geklappt. Lade die Seite neu und versuche es noch '
            'einmal.',
    },
  };
}

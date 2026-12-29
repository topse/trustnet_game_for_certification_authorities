import 'package:trustnet_shared/trustnet_shared.dart';

import '../../server/api_client.dart';
import '../company_texts.dart';
import '../xca_language.dart';

/// The German texts of the desk (Bildschirme.md §2.4 and §2.5).
abstract final class DeskTexts {
  static const title = 'Firmenpult';
  static const counter = 'Schalter';
  static const gate = 'Pforte';
  static String tab(String station, int open) => '$station ($open)';
  static const nextSoon = 'Nächster Vorgang kommt gleich';
  static const afterBriefing = 'Nächster Vorgang kommt nach der Einweisung';
  static const issuedStamp = 'Ausgestellt';
  static const refusedStamp = 'Abgelehnt';
  static String refused(String customer) => '$customer: Ihr habt abgelehnt.';
  static const expired = 'Frist abgelaufen';
  static const lastMinute = 'Letzte Minute';
  static const paused =
      'Die Runde ist pausiert. Die Fristen stehen still, und es lässt sich '
      'nichts einreichen.';
  static String heldCompany({required bool canPublish}) =>
      'Die Spielleitung hat eure Firma angehalten. Eure Fristen stehen still, '
      'die Rundenzeit läuft weiter. Ihr könnt Vorgänge ansehen und in XCA '
      'arbeiten, aber keine Urteile abgeben, keine Zertifikate einreichen und '
      'keine Hinweise kaufen.'
      '${canPublish ? ' Die Sperrliste könnt ihr weiterhin '
                'veröffentlichen.' : ''}';
  static const heldBlocked =
      'Eure Firma ist angehalten, deshalb geht das gerade nicht.';
  static const heldHeld =
      'Eure Firma ist angehalten, deshalb wurde nichts eingereicht.';

  static const hint = 'Hinweis';
  static String buyHint(int price) =>
      'Hinweis (kostet $price ${price == 1 ? 'Punkt' : 'Punkte'})';
  static String hintText(int level, String text) => '$level. $text';
  static const hintsWait =
      'Hinweise könnt ihr erst wieder kaufen, wenn es weitergeht.';

  static String delivered(String customer) =>
      '$customer: Zertifikat ist beim Kunden.';
  static String resolved(String customer) => '$customer: Reklamation behoben.';
  static String judged(String target, Decision decision) =>
      '$target: Ihr habt ${decision == Decision.trust ? 'vertraut' : 'abgewiesen'}.';
  static String deadline(String customer) => 'Frist für $customer';
  static String lastMinuteOf(String customer) => '$lastMinute: $customer';
  static const notAccepted = 'Nicht angenommen';
  static const noAnswer = 'Keine Antwort vom Server';
  static String newRequest(String customer) => 'Neuer Antrag: $customer';
  static String newComplaint(String customer) => 'Neue Reklamation: $customer';
  static String newConnection(String target) =>
      'Neue Verbindungsanfrage: $target';

  static const kind = 'Antrag';
  static const briefingCase = 'Einweisung';
  static const readResolution = 'Auflösung ansehen';
  static const briefingHint =
      'Dieser Vorgang zählt nicht und hat keine Frist. Nach eurem '
      'Urteil seht ihr die Auflösung.';
  static const checklist = 'Prüfliste für euer Zertifikat';
  static const passed = 'erfüllt';
  static const failed = 'nicht erfüllt';
  static const proceed = 'Weiter';
  static const halftime =
      'Halbzeit – tauscht die Plätze: Wer am Schalter saß, geht an die '
      'Pforte.';
  static String purpose(CertificatePurpose purpose) => switch (purpose) {
    CertificatePurpose.tlsServer => 'TLS-Server',
    CertificatePurpose.tlsClient => 'TLS-Client',
  };
  static String summary(CustomerRequest request) =>
      '${request.customer.name} · ${purpose(request.purpose)}';
  static String folder(String customer) => '$kind · $customer';

  static const back = 'Zurück zum Pult';
  static const coverLetter = 'Anschreiben';
  static String customerFile(int number) => 'Kundenakte Nr. $number';
  static String customer(String name) => 'Kunde: $name';
  static String registeredNames(String subtree) =>
      'Registrierte Namen: $subtree und alle Namen darunter';

  static const csr = 'CSR';
  static const downloadCsr = 'CSR herunterladen';
  static const readCsrInXca = 'Was im CSR steht, liest du in XCA.';

  static const refuse = 'Ablehnen';
  static const chooseRefusalReason = 'Warum lehnt ihr ab?';
  static const sendRefusal = 'Ablehnung absenden';

  /// Spielregeln.md §5.3.
  static String refusalReason(RefusalReason reason) => switch (reason) {
    RefusalReason.rights => 'unzulässige Rechte beantragt',
    RefusalReason.notOwner => 'Antragsteller besitzt den Namen nicht',
    RefusalReason.letterMismatch => 'Anschreiben und CSR stimmen nicht überein',
    RefusalReason.namespace => 'Name liegt außerhalb unseres Namensraums',
  };

  static const issue = 'Ausstellen';
  static const pasteLabel =
      'Oder füge den PEM-Text des Zertifikats ein (Strg+V)';

  static const signingHelp = 'So unterschreibst du in XCA';

  static List<String> signingSteps(
    String company,
    CertificatePurpose purpose,
    XcaLanguage xca,
  ) {
    final template = switch (purpose) {
      CertificatePurpose.tlsServer => '[default] TLS_server',
      CertificatePurpose.tlsClient => '[default] TLS_client',
    };
    return switch (xca) {
      XcaLanguage.german => [
        '1. Lade den CSR herunter. Reiter „Zertifikatsanträge“, dann „Import“.',
        '2. Rechtsklick auf den Antrag, dann „Unterschreiben“.',
        '3. Zum Unterschreiben eure Firmen-CA „$company CA“ wählen, Vorlage '
            '„$template“, dann „Alles übernehmen“.',
        '4. „OK“.',
        '5. Reiter „Zertifikate“, Rechtsklick auf das neue Zertifikat, '
            '„Export“ als PEM (*.crt), dann hier einreichen.',
      ],
      XcaLanguage.english => [
        '1. Lade den CSR herunter. Reiter „Certificate signing requests“, '
            'dann „Import“.',
        '2. Rechtsklick auf den Antrag, dann „Sign“.',
        '3. Zum Unterschreiben eure Firmen-CA „$company CA“ wählen, Vorlage '
            '„$template“, dann „Apply all“.',
        '4. „OK“.',
        '5. Reiter „Certificates“, Rechtsklick auf das neue Zertifikat, '
            '„Export“ als PEM (*.crt), dann hier einreichen.',
      ],
    };
  }

  static const goneIssued =
      'Für diesen Antrag wurde schon ein Zertifikat eingereicht, der Vorgang '
      'ist erledigt.';
  static const goneRefused =
      'Für diesen Antrag ist ein Urteil angekommen: abgelehnt.';
  static const goneExpired =
      'Die Frist ist abgelaufen, der Vorgang ist geschlossen.';
  static const goneRoundOver =
      'Die Runde ist vorbei, der Vorgang ist nicht mehr offen.';
  static String roundClosedCase({
    required bool complaint,
    required bool unsent,
    required bool gameOver,
    bool notice = false,
  }) {
    if (notice && !gameOver) {
      return 'Die Runde ist vorbei. Die Eilmeldung bleibt offen: Sperre das '
          'Zertifikat und veröffentliche deine Sperrliste.';
    }
    const closed = 'Die Runde ist vorbei, der geöffnete Vorgang ist zu.';
    if (!unsent) return closed;
    return complaint && !gameOver
        ? '$closed Dein eingefügter Text steht noch bei der Reklamation.'
        : '$closed $notHandedIn';
  }

  static const gone = 'Der Vorgang ist nicht mehr offen.';
  static const notHandedIn = 'Dein eingefügter Text wurde nicht eingereicht.';
  static const goneArrived =
      'Für diesen Antrag ist ein Zertifikat angekommen, der Vorgang ist '
      'erledigt.';

  static const heldPaused =
      'Die Runde ist pausiert, deshalb wurde nichts eingereicht.';
  static const heldBusy =
      'Gerade wird noch etwas übertragen, deshalb wurde nichts eingereicht. '
      'Versuche es gleich noch einmal.';
  static const heldGone =
      'Der Vorgang ist nicht mehr offen, deshalb wurde nichts eingereicht.';

  static const fileTooLarge =
      'Die Datei ist größer als 64 KB, ein Zertifikat ist viel kleiner. '
      'Exportiere in XCA nur das Kundenzertifikat als PEM (*.crt).';

  /// The first three are the messages of the acceptance check
  /// (Spielregeln.md §6.1).
  static String failure(ApiException failure) => switch (failure) {
    RefusedException(code: ApiErrorCode.notACertificate) =>
      'Das ist nicht genau ein Zertifikat. Exportiere in XCA nur das '
          'Kundenzertifikat als PEM (*.crt).',
    RefusedException(code: ApiErrorCode.certificateKeyMismatch) =>
      'Dieses Zertifikat passt nicht zum Antrag: Der öffentliche Schlüssel ist '
          'ein anderer.',
    RefusedException(code: ApiErrorCode.containsPrivateKey) =>
      'Diese Datei enthält einen privaten Schlüssel. Der private Schlüssel '
          'verlässt deine Firma nie. Exportiere nur das Zertifikat.',
    RefusedException(code: ApiErrorCode.caseClosed) => gone,
    _ => CompanyTexts.failure(failure),
  };

  static const complaint = 'Reklamation';
  static String complaintSummary(ComplaintCase complaint) =>
      '${complaint.request.customer.name} · abgewiesen von '
      '${complaint.rejectedBy}';
  static String complaintFolder(String customer) => '$complaint · $customer';
  static String complaintHeading(String company, String hostName) =>
      '$complaint: $company hat euer Zertifikat für $hostName abgewiesen.';
  static const defects = 'Mängel';
  static String defect(String text) => '· $text';
  static const originalRequest = 'Ursprünglicher Antrag';
  static const complainedCertificate = 'Beanstandetes Zertifikat';
  static const downloadCertificate = 'Zertifikat herunterladen';
  static String retryRejected(List<String> defects) =>
      'Das neue Zertifikat wurde nicht angenommen.\n'
      '${defects.map(defect).join('\n')}';
  static const goneComplaint = 'Die Reklamation ist erledigt.';

  static const notice = 'Eilmeldung';
  static const noticeHead = '+++ EILMELDUNG +++';
  static String noticeSummary(String customer) =>
      '$customer: privater Schlüssel gestohlen';
  static String noticeAlert(String customer) =>
      '${noticeSummary(customer)}. Anklicken zum Öffnen.';

  /// Spielregeln.md §8.2, in the parts before and after the serial number.
  static (String, String) noticeText(String customer, String hostName) => (
    'Eilmeldung: Kunde $customer meldet, dass sein privater Schlüssel '
        'gestohlen wurde. Betroffen ist das Zertifikat für $hostName, '
        'Seriennummer ',
    '. Sperre es und veröffentliche deine Sperrliste.',
  );
  static const noticeSince = 'Seit der Eilmeldung:';
  static const notRevoked =
      'Seriennummer steht noch nicht auf eurer veröffentlichten Sperrliste';
  static String revokedAfter(String time) => 'Gesperrt nach $time';
  static const numberMissingAgain =
      'Achtung: Auf eurer neuesten Sperrliste fehlt die Seriennummer wieder.';
  static const goneNotice = 'Die Eilmeldung ist erledigt.';
  static const revokedStamp = 'Gesperrt';

  /// Before and after the serial number.
  static const revokeFirst = (
    'Sperre zuerst das fehlerhafte Zertifikat (Seriennummer ',
    ') und veröffentliche deine Sperrliste.',
  );
  static const oldRevoked =
      'Die Seriennummer steht auf eurer veröffentlichten Sperrliste.';
  static const oldNotRevoked =
      'Die Seriennummer steht noch nicht auf eurer veröffentlichten '
      'Sperrliste.';
  static const replacementAccepted = 'Das neue Zertifikat ist angenommen.';
  static const replacementMissing = 'Das neue Zertifikat fehlt noch.';
  static const onlyListMissing = 'Es fehlt nur noch die Sperrliste.';

  static const fetchRevocationList = 'Sperrliste abrufen';
  static const whoseRevocationList = 'Wessen Sperrliste?';
  static String revocationListOf(String company) => 'Sperrliste von $company';
  static const fetchAgain = 'Erneut abrufen';

  /// In local time, to the second, so that a new fetch can be told apart.
  static String fetchedAt(DateTime time) {
    final local = time.toLocal();
    String two(int number) => '$number'.padLeft(2, '0');
    return 'Abgerufen um ${two(local.hour)}:${two(local.minute)}:'
        '${two(local.second)} Uhr';
  }

  static const connection = 'Verbindungsanfrage';
  static String target(String host) =>
      'Dein Kunde will sich mit $host verbinden. Die Gegenseite legt vor:';
  static const chain = 'Vorgelegte Kette';
  static String holder(String name) => 'Inhaber: $name';
  static String issuer(String name) => 'Aussteller: $name';
  static const checkSignature = 'Signatur prüfen';
  static const download = 'Herunterladen';
  static const checking = 'Wird geprüft …';
  static const gatePaused =
      'Die Runde ist pausiert. Die Fristen stehen still, und es lässt sich '
      'weder prüfen noch urteilen.';

  static const chooseKey = 'Gegen welches Zertifikat prüfen?';
  static String keyOption(String name, KeyOrigin keyOrigin) =>
      '$name (${origin(keyOrigin)})';
  static const fromDirectory = 'Aus dem Verzeichnis';
  static const sentAlong = 'Mitgeschickt';
  static const itself = 'Dieses Zertifikat selbst';
  static const cancel = 'Abbrechen';
  static const loading = 'Wird geladen …';
  static const retry = 'Noch einmal versuchen';

  static const results = 'Prüfergebnisse';
  static const noResults = 'Noch nichts geprüft.';
  static const showSteps = 'Schritte zeigen';

  static String origin(KeyOrigin origin) => switch (origin) {
    KeyOrigin.directory => 'aus dem Verzeichnis',
    KeyOrigin.sentAlong => 'mitgeschickt',
    KeyOrigin.itself => 'das Zertifikat selbst',
  };

  /// The sentence of Spielregeln.md §13.2, in the parts before, at and after
  /// the word that carries the result.
  static (String, String, String) checkSentence({
    required String certificate,
    required String key,
    required KeyOrigin keyOrigin,
    required bool matches,
  }) => (
    'Die Signatur von $certificate passt ',
    matches ? '' : 'nicht ',
    'zum Schlüssel von $key (${origin(keyOrigin)}).',
  );

  static const verdict = 'Urteil';
  static const trust = 'Vertrauen';
  static const reject = 'Abweisen';
  static const chooseReason = 'Warum weist ihr ab?';
  static const reasonMissing = 'Wähle zuerst einen Grund.';
  static const sendRejection = 'Abweisung absenden';

  /// Spielregeln.md §5.3.
  static String reason(RejectionReason reason) => switch (reason) {
    RejectionReason.chain => 'Kette führt nicht zur TrustNet Root',
    RejectionReason.signature =>
      'Signatur passt nicht zum angegebenen Aussteller',
    RejectionReason.issuerNotCa => 'Aussteller ist keine Zertifizierungsstelle',
    RejectionReason.caRight => 'unzulässiges CA-Recht',
    RejectionReason.purpose => 'Verwendungszweck passt nicht',
    RejectionReason.targetName => 'Name passt nicht zum Ziel',
    RejectionReason.namespace =>
      'Name liegt außerhalb des Namensraums des Ausstellers',
    RejectionReason.revoked => 'Zertifikat ist gesperrt',
  };

  static const trustedStamp = 'Vertraut';
  static const rejectedStamp = 'Abgewiesen';

  static const goneTrusted =
      'Für diese Verbindungsanfrage ist ein Urteil angekommen: vertraut.';
  static const goneRejected =
      'Für diese Verbindungsanfrage ist ein Urteil angekommen: abgewiesen.';

  static const workbench = 'Werkbank';
  static const close = 'Schließen';
  static const certificate = 'Zertifikat';
  static const content = 'Inhalt';
  static const signature = 'Signatur';
  static const allFields = 'Alle Felder';

  /// While the content on the workbench is tampered with.
  static const allGenuineFields = 'Alle Felder des echten Zertifikats';
  static const changed = 'verändert';
  static const fromRequest = 'aus dem Antrag übernommen';
  static const fromIssuer = 'vom Aussteller hinzugefügt';
  static const publicKeyId = 'Öffentlicher Schlüssel (Kennung)';
  static const validity = 'Gültig von / bis';
  static const subject = 'Inhaber';
  static const issuerField = 'Aussteller';
  static const serialNumber = 'Seriennummer';
  static const ca = 'CA';
  static const yes = 'Ja';
  static const no = 'Nein';
  static const names = 'Namen';
  static const none = 'keine';
  static const key = 'Schlüssel';
  static String publicKeyOf(String name, KeyOrigin keyOrigin) =>
      'öffentlicher Schlüssel von $name (${origin(keyOrigin)})';
  static const digestOfContent = 'Prüfsumme des Inhalts';
  static const digestFromSignature = 'Prüfsumme aus der Signatur';
  static const computeDigest = 'Prüfsumme berechnen';
  static const openSignature = 'Signatur öffnen';
  static const notComputed = 'noch nicht berechnet';
  static const notOpened = 'noch nicht geöffnet';
  static const unreadable = 'kein lesbares Ergebnis';
  static const showAll = 'ganzen Wert zeigen';
  static const showLess = 'Wert kürzen';
  static const compare = 'Vergleich';
  static const compareHint =
      'Oben aus dem Inhalt, darunter aus der Signatur. ^ zeigt einen '
      'Unterschied.';
  static const same = 'gleich';
  static const different = 'verschieden';
  static String compared(String content, String signature) =>
      'Prüfsumme des Inhalts $content, aus der Signatur $signature';
  static const noSteps =
      'Für dieses Signaturverfahren gibt es keine '
      'Einzelschritte.';
  static const notRecorded =
      'Ob das Ergebnis in der Liste steht, siehst du beim Vorgang.';
}

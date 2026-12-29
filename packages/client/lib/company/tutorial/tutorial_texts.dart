import 'package:trustnet_shared/trustnet_shared.dart';

import '../xca_language.dart';

/// The German texts of the tutorial (Tutorial.md). XCA's own names follow the
/// language it runs in (Architektur.md §2).
abstract final class TutorialTexts {
  static const title = 'Tutorial';
  static const open = 'Tutorial und Werkbank';
  static const back = 'Zurück';
  static const intro =
      'Ihr baut in XCA eine eigene Übungskette und reicht die Ergebnisse hier '
      'ein.';

  static String number(TutorialStep step) => '0.${step.index + 1}';

  static String stepTitle(TutorialStep step) => switch (step) {
    TutorialStep.database => 'Neue Datenbank anlegen',
    TutorialStep.keyPair => 'Schlüsselpaar erzeugen',
    TutorialStep.practiceRoot => 'Root-Zertifikat (selbstsigniert)',
    TutorialStep.subCaRequest => 'Antrag (CSR) für die Sub-CA',
    TutorialStep.subCa => 'CSR mit der Root signieren (Kette)',
    TutorialStep.serverCertificate => 'Server-Zertifikat ausstellen',
    TutorialStep.revocation => 'Sperren und CRL veröffentlichen',
    TutorialStep.onboarding => 'Betriebsaufnahme',
  };

  static String state({required bool passed, required bool locked}) => passed
      ? 'bestanden'
      : locked
      ? 'gesperrt'
      : 'offen';

  static String lockedBy(TutorialStep step) =>
      'Zuerst kommt Schritt ${number(step)} „${stepTitle(step)}“.';

  static const showHelp = 'Hilfe anzeigen';
  static const hideHelp = 'Hilfe ausblenden';
  static const extraTask = 'Zusatzaufgabe (freiwillig)';
  static const done = 'Erledigt';
  static const privateKeyWarning =
      'Der private Schlüssel verlässt die Stelle nie. Reiche nur den '
      'öffentlichen Schlüssel ein; private Schlüssel werden abgewiesen.';

  static const replace = 'Neu einreichen';
  static String replaceConsequence(TutorialStep step) =>
      step.index < TutorialStep.revocation.index
      ? 'Wenn du neu einreichst, sind die Schritte danach bis 0.7 wieder offen.'
      : 'Wenn du neu einreichst, gilt die neue Datei.';

  static String passed(TutorialStep step) =>
      'Schritt ${number(step)} ist bestanden.';
  static String proceed(TutorialStep step) =>
      'Weiter zu Schritt ${number(step)}';
  static String proceedToStation(Station station) =>
      'Weiter zu Werkbank-Station ${switch (station) {
        Station.sign => 'A',
        Station.verify => 'B',
      }}';
  static const operational = 'Eure Firma ist betriebsbereit.';
  static const onboardingElsewhere =
      'Die Betriebsaufnahme steht auf der Seite, von der du kommst.';

  static String pasteLabel(TutorialStep step) =>
      'Oder füge den PEM-Text ${switch (step) {
        TutorialStep.keyPair => 'des öffentlichen Schlüssels',
        TutorialStep.subCaRequest => 'des Antrags',
        TutorialStep.revocation => 'der Sperrliste',
        _ => 'des Zertifikats',
      }} ein (Strg+V)';

  static const tooLarge =
      'Die Datei ist größer als 64 KB, so groß ist keine Datei dieses '
      'Schritts. Exportiere in XCA nur das, was der Schritt verlangt.';
  static const privateKey =
      'Diese Datei enthält einen privaten Schlüssel. Der private Schlüssel '
      'verlässt deine Firma nie. Exportiere nur den öffentlichen Teil: den '
      'öffentlichen Schlüssel, das Zertifikat, den Antrag oder die Sperrliste.';

  static String note(TutorialNote note) => switch (note) {
    TutorialNote.commonNameIsNoHostName =>
      'Der CN ist kein Hostname (FQDN). Ein Server-Zertifikat lautet auf den '
          'Namen, unter dem der Server erreicht wird, zum Beispiel '
          'www.kunde-mueller.de.',
    TutorialNote.hasFurtherName =>
      'Zusatzaufgabe erledigt: Das Zertifikat gilt noch für einen zweiten '
          'Namen (Subject Alternative Name).',
  };

  static const stationNote = '+5 Punkte ohne Fehlgriff';
  static const stationDone = 'erledigt';
  static const openStation = 'Station öffnen';
  static String stationTitle(Station station) => switch (station) {
    Station.sign => 'Werkbank-Station A: Signieren von Hand',
    Station.verify => 'Werkbank-Station B: Prüfen von Hand',
  };
  static String openStationOf(Station station) =>
      '${stationTitle(station)} öffnen';

  /// The instructions of a step; the onboarding has its own.
  static List<String> instructions(
    TutorialStep step,
    String company,
    XcaLanguage xca,
  ) {
    final german = xca == XcaLanguage.german;
    String name(String de, String en) => german ? de : en;
    final certificates = name('Zertifikate', 'Certificates');
    final requests = name('Zertifikatsanträge', 'Certificate signing requests');
    final source = name('Herkunft', 'Source');
    final subject = name('Inhaber', 'Subject');
    final internalName = name('Interner Name', 'Internal Name');
    final applyAll = name('Alles übernehmen', 'Apply all');
    final export = name('Export', 'Export');
    final newKey = name('Erstelle einen neuen Schlüssel', 'Generate a new key');
    final create = name('Erstellen', 'Create');
    final extensions = name('Erweiterungen', 'Extensions');
    return switch (step) {
      TutorialStep.database => [
        '1. Menü „${name('Datei', 'File')}“, dann '
            '„${name('Neue Datenbank', 'New DataBase')}“.',
        '2. Dateinamen wählen, zum Beispiel „meine-ca.xdb“, und speichern.',
        '3. Im Dialog „${name('Neues Passwort', 'New Password')}“ ein Passwort '
            'vergeben und mit „OK“ bestätigen.',
      ],
      TutorialStep.keyPair => [
        '1. Reiter „${name('Private Schlüssel', 'Private Keys')}“, dann '
            '„${name('Neuer Schlüssel', 'New Key')}“.',
        '2. $internalName zum Beispiel „Root-Schluessel“, '
            '„${name('Schlüsseltyp', 'Keytype')}“ „RSA“, '
            '„${name('Schlüssellänge', 'Keysize')}“ „2048“, dann „$create“.',
        '3. Rechtsklick auf den Schlüssel, „$export“, dann '
            '„${name('PEM öffentlich', 'PEM public')} (*.pem)“, und hier '
            'einreichen.',
      ],
      TutorialStep.practiceRoot => [
        '1. Reiter „$certificates“, dann '
            '„${name('Neues Zertifikat', 'New Certificate')}“.',
        '2. Reiter „$source“: '
            '„${name('Selbstsigniertes Zertifikat erstellen', 'Create a self signed certificate')}“ '
            'gewählt lassen; Vorlage „[default] CA“, dann „$applyAll“.',
        '3. Reiter „$subject“: $internalName „Uebungs-Root“; CN '
            '„Übungs-Root $company“ (nicht „TrustNet Root“, so heißt die Root '
            'des Spiels); unter '
            '„${name('Privater Schlüssel', 'Private key')}“ den '
            '„Root-Schluessel“ wählen.',
        '4. Reiter „$extensions“: Die Zeitspanne (10 Jahre) passt.',
        '5. „OK“. Das Zertifikat mit Rechtsklick, „$export“ als „PEM (*.crt)“ '
            'speichern und hier einreichen.',
      ],
      TutorialStep.subCaRequest => [
        '1. Reiter „$requests“, dann '
            '„${name('Neuer Zertifikatsantrag', 'New Request')}“.',
        '2. Reiter „$source“: Vorlage „[default] CA“, dann „$applyAll“.',
        '3. Reiter „$subject“: $internalName „Sub-CA“, CN '
            '„Übungs-CA $company“; „$newKey“ (SubCA-Schluessel), dann '
            '„$create“.',
        '4. „OK“. Den Antrag als „PEM (*.csr)“ exportieren und hier '
            'einreichen.',
      ],
      TutorialStep.subCa => [
        '1. Reiter „$requests“: Rechtsklick auf „Sub-CA“, dann '
            '„${name('Unterschreiben', 'Sign')}“.',
        '2. Reiter „$source“: '
            '„${name('Verwende dieses Zertifikat zum Unterschreiben', 'Use this Certificate for signing')}“, '
            'dort „Uebungs-Root“ wählen; Vorlage „[default] CA“, dann '
            '„${name('Erweiterungen übernehmen', 'Apply extensions')}“.',
        '3. „OK“.',
        '4. Im Reiter „$certificates“ die Sub-CA als „PEM (*.crt)“ '
            'exportieren und hier einreichen. Geprüft wird die Kette von der '
            'Sub-CA zur Root.',
      ],
      TutorialStep.serverCertificate => [
        '1. Reiter „$certificates“, dann '
            '„${name('Neues Zertifikat', 'New Certificate')}“.',
        '2. Reiter „$source“: Vorlage „[default] TLS_server“, dann '
            '„$applyAll“; beim Unterschreiben die „Sub-CA“ als Signierer '
            'wählen.',
        '3. Reiter „$subject“: $internalName und CN sind der vollständige '
            'Hostname (FQDN), zum Beispiel „www.kunde-mueller.de“; „$newKey“, '
            'dann „$create“.',
        '4. Reiter „$extensions“: Zeitspanne prüfen, dann „OK“.',
        '5. Das Server-Zertifikat als „PEM (*.crt)“ exportieren und hier '
            'einreichen.',
      ],
      TutorialStep.revocation => [
        '1. Reiter „$certificates“: Rechtsklick auf das Server-Zertifikat, '
            'dann „${name('Sperren', 'Revoke')}“.',
        '2. Rechtsklick auf die signierende „Sub-CA“, „CA“, dann '
            '„${name('CRL erstellen', 'Generate CRL')}“ und „OK“.',
        '3. Reiter „${name('Sperrlisten', 'Revocation lists')}“: Rechtsklick '
            'auf die CRL, „$export“, Format DER oder PEM, dann „OK“.',
        '4. Die CRL hier einreichen.',
      ],
      TutorialStep.onboarding => const [],
    };
  }

  /// The help that can be shown, if the step has one.
  static String? help(TutorialStep step, XcaLanguage xca) {
    final german = xca == XcaLanguage.german;
    String name(String de, String en) => german ? de : en;
    return switch (step) {
      TutorialStep.database =>
        'Ist „${name('Neues Zertifikat', 'New Certificate')}“ ausgegraut, ist '
            'keine Datenbank geöffnet. Öffne sie über '
            '„${name('Datei', 'File')}“, '
            '„${name('Datenbank öffnen', 'Open DataBase')}“.',
      TutorialStep.keyPair =>
        'Wird die Datei abgewiesen, wurde meist der private statt des '
            'öffentlichen Schlüssels exportiert. Wähle beim Export das Format '
            '„${name('PEM öffentlich', 'PEM public')} (*.pem)“.',
      TutorialStep.practiceRoot =>
        'Fehlt „CA:TRUE“, wurde die Vorlage „[default] CA“ nicht mit '
            '„${name('Alles übernehmen', 'Apply all')}“ angewandt.',
      TutorialStep.subCa =>
        'Steht die Sub-CA im Reiter '
            '„${name('Zertifikate', 'Certificates')}“ eingerückt unter der '
            'Root, ist die Kette richtig.',
      TutorialStep.serverCertificate =>
        'Der CN ist der Hostname, unter dem der Server erreicht wird, mit '
            'Domain, zum Beispiel „www.kunde-mueller.de“. Unterschrieben wird '
            'mit der Sub-CA, nicht mit der Root.',
      TutorialStep.revocation =>
        'Die CRL muss von der CA erzeugt werden, die das Zertifikat '
            'ausgestellt hat: von der Sub-CA, nicht von der Root.',
      TutorialStep.subCaRequest || TutorialStep.onboarding => null,
    };
  }

  static String? extra(TutorialStep step, XcaLanguage xca) => switch (step) {
    TutorialStep.serverCertificate =>
      'Ergänze im Reiter „${switch (xca) {
            XcaLanguage.german => 'Erweiterungen',
            XcaLanguage.english => 'Extensions',
          }}“ im Feld „X509v3 Subject Alternative Name“ hinter '
          '„DNS:copycn“ einen zweiten Namen, zum Beispiel '
          '„, DNS:kunde-mueller.de“. Den CN trägt die Vorlage von selbst ein.',
    TutorialStep.revocation =>
      'Stelle ein zweites Server-Zertifikat aus, sperre es nicht und '
          'exportiere beide. Woran erkennt jemand, der nur die Dateien '
          'bekommt, welches gesperrt ist?',
    _ => null,
  };

  /// What is wrong with the file of [step] and how to put it right in XCA.
  /// Like every error message it names XCA's items in both languages
  /// (Bildschirme.md §1).
  static String fault(TutorialStep step, TutorialFault fault) {
    String name(String de, String en) => '„$de“ ($en)';
    final certificates = name('Zertifikate', 'Certificates');
    final requests = name('Zertifikatsanträge', 'Certificate signing requests');
    final keys = name('Private Schlüssel', 'Private Keys');
    final source = name('Herkunft', 'Source');
    final sign = name('Unterschreiben', 'Sign');
    final applyAll = name('Alles übernehmen', 'Apply all');
    final applyExtensions = name(
      'Erweiterungen übernehmen',
      'Apply extensions',
    );
    final generateCrl = name('CRL erstellen', 'Generate CRL');
    final revoke = name('Sperren', 'Revoke');
    final publicPem = '${name('PEM öffentlich', 'PEM public')} (*.pem)';
    final rsa =
        '${name('Schlüsseltyp', 'Keytype')} „RSA“ und '
        '${name('Schlüssellänge', 'Keysize')} „2048“';
    final certificate = switch (step) {
      TutorialStep.practiceRoot => 'das Übungs-Root',
      TutorialStep.subCa => 'das Sub-CA-Zertifikat',
      _ => 'das Server-Zertifikat',
    };
    final apply = step == TutorialStep.subCa ? applyExtensions : applyAll;
    return switch (fault) {
      TutorialFault.notAPublicKey =>
        'Das ist kein lesbarer öffentlicher Schlüssel. Exportiere im Reiter '
            '$keys den Schlüssel mit Rechtsklick, „Export“, als $publicPem.',
      TutorialFault.notACertificate =>
        'Das ist kein lesbares Zertifikat. Exportiere im Reiter '
            '$certificates $certificate mit Rechtsklick, „Export“, als '
            '„PEM (*.crt)“.',
      TutorialFault.notACsr =>
        'Das ist kein lesbarer Antrag. Exportiere im Reiter $requests den '
            'Antrag „Sub-CA“ mit Rechtsklick, „Export“, als „PEM (*.csr)“.',
      TutorialFault.notARevocationList =>
        'Das ist keine lesbare Sperrliste. Exportiere im Reiter '
            '${name('Sperrlisten', 'Revocation lists')} die Liste mit '
            'Rechtsklick, „Export“, als PEM oder DER.',
      TutorialFault.keyNotRsa =>
        'Der Schlüssel ist kein RSA-Schlüssel. ${switch (step) {
          TutorialStep.keyPair => 'Erzeuge im Reiter $keys einen neuen Schlüssel mit $rsa und reiche '
              'seinen öffentlichen Teil ein.',
          TutorialStep.practiceRoot => 'Wiederhole Schritt 0.2 mit $rsa und lege damit das '
              'Root-Zertifikat neu an.',
          TutorialStep.subCaRequest => 'Lege den Antrag neu an und erzeuge dabei einen Schlüssel mit '
              '$rsa.',
          TutorialStep.subCa => 'Wiederhole Schritt 0.4 mit $rsa und unterschreibe den neuen '
              'Antrag.',
          _ => 'Stelle das Zertifikat neu aus und erzeuge dabei einen Schlüssel '
              'mit $rsa.',
        }}',
      TutorialFault.requestSignatureInvalid =>
        'Die Signatur des Antrags passt nicht zu seinem Schlüssel, die Datei '
            'ist wohl verändert worden. Exportiere den Antrag in XCA neu.',
      TutorialFault.notSelfSigned =>
        'Dieses Zertifikat ist nicht selbstsigniert. Lege es neu an und lass '
            'im Reiter $source '
            '${name('Selbstsigniertes Zertifikat erstellen', 'Create a self signed certificate')} '
            'gewählt.',
      TutorialFault.notACa =>
        'Dem Zertifikat fehlt „CA:TRUE“. Lege es neu an und wende im Reiter '
            '$source die Vorlage „[default] CA“ mit $apply an.',
      TutorialFault.certificateSigningMissing =>
        'Dem Zertifikat fehlt die Schlüsselverwendung zum Unterschreiben von '
            'Zertifikaten (Key Usage: Certificate Sign). Stelle es neu aus und '
            'wende die Vorlage „[default] CA“ mit $apply an.',
      TutorialFault.sameAsRoot =>
        'Das ist noch einmal das Übungs-Root. Exportiere im Reiter '
            '$certificates $certificate; es steht eingerückt darunter.',
      TutorialFault.notFromRequest =>
        'Dieses Zertifikat hat einen anderen Schlüssel als dein Antrag aus '
            'Schritt 0.4. Lege kein neues Zertifikat an, sondern klicke im '
            'Reiter $requests mit rechts auf „Sub-CA“ und wähle $sign.',
      TutorialFault.wrongIssuer => switch (step) {
        TutorialStep.revocation =>
          'Diese Sperrliste stammt nicht von deiner Sub-CA. Klicke im Reiter '
              '$certificates mit rechts auf die Sub-CA, wähle „CA“, dann '
              '$generateCrl, und exportiere die neue Liste.',
        TutorialStep.subCa =>
          'Dieses Zertifikat ist nicht mit deinem Übungs-Root aus Schritt 0.3 '
              'unterschrieben. Unterschreibe den Antrag neu und wähle im Reiter '
              '$source bei '
              '${name('Verwende dieses Zertifikat zum Unterschreiben', 'Use this Certificate for signing')} '
              'das „Uebungs-Root“.',
        _ =>
          'Dieses Zertifikat ist nicht mit deiner Sub-CA aus Schritt 0.5 '
              'unterschrieben. Stelle es neu aus und wähle im Reiter '
              '$source die „Sub-CA“ als Signierer.',
      },
      TutorialFault.pathLengthExceeded =>
        'Dein Übungs-Root erlaubt keine CA unter sich (Pfadlänge 0). Lege es '
            'ohne eingetragene Pfadlänge neu an und reiche es in Schritt 0.3 '
            'neu ein. Reiche danach auch den Antrag in Schritt 0.4 noch einmal '
            'ein und unterschreibe ihn neu.',
      TutorialFault.isCa =>
        'Das ist ein CA-Zertifikat. Ein Server-Zertifikat darf keine '
            'Zertifikate ausstellen. Stelle es neu aus, mit der Vorlage '
            '„[default] TLS_server“ und $applyAll.',
      TutorialFault.wrongPurpose =>
        'Das Zertifikat ist nicht für einen TLS-Server bestimmt '
            '(Schlüsselverwendung / Extended Key Usage). Stelle es neu aus, mit '
            'der Vorlage „[default] TLS_server“ und $applyAll.',
      TutorialFault.outsideValidity =>
        step == TutorialStep.revocation
            ? 'Die Sperrliste ist zurzeit nicht gültig. Erzeuge sie mit '
                  '$generateCrl neu und prüfe die Uhr deines Rechners.'
            : 'Das Zertifikat ist zurzeit nicht gültig. Prüfe die Uhr deines '
                  'Rechners und im Reiter '
                  '${name('Erweiterungen', 'Extensions')} die Zeitspanne und '
                  'stelle es neu aus.',
      TutorialFault.serverCertificateNotListed =>
        'Dein Server-Zertifikat aus Schritt 0.6 steht nicht auf der Liste. '
            'Sperre es im Reiter $certificates mit Rechtsklick, $revoke, und '
            'erzeuge die CRL danach neu.',
    };
  }
}

import 'xca_language.dart';

/// The German texts of the onboarding step (Tutorial.md, Schritt 0.8).
///
/// XCA follows the language of the operating system, so its names exist in both.
/// The German ones come from its own translation (Architektur.md §2).
abstract final class OnboardingTexts {
  static const title = 'Betriebsaufnahme';
  static const intro =
      'Eure Firma braucht eine eigene Zertifizierungsstelle, die von der '
      'TrustNet Root signiert ist. So geht es in XCA:';

  static List<String> requestSteps(String company, XcaLanguage xca) => [
    ...switch (xca) {
      XcaLanguage.german => [
        '1. Reiter „Zertifikatsanträge“, dann „Neuer Zertifikatsantrag“.',
        '2. Reiter „Herkunft“: Vorlage „[default] CA“, dann „Alles übernehmen“.',
        '3. Reiter „Inhaber“: Interner Name „Firmen-CA“, CN = „$company CA“, '
            'dann „Erstelle einen neuen Schlüssel“ (Firmen-CA-Schluessel) und '
            '„Erstellen“.',
      ],
      XcaLanguage.english => [
        '1. Reiter „Certificate signing requests“, dann „New Request“.',
        '2. Reiter „Source“: Vorlage „[default] CA“, dann „Apply all“.',
        '3. Reiter „Subject“: Internal Name „Firmen-CA“, CN = „$company CA“, '
            'dann „Generate a new key“ (Firmen-CA-Schluessel) und „Create“.',
      ],
    },
    '4. „OK“. Den Antrag als PEM (*.csr) exportieren und hier einreichen.',
  ];

  static const pasteLabel = 'Oder füge den PEM-Text des Antrags ein (Strg+V)';
  static const fileTooLarge =
      'Die Datei ist größer als 64 KB, ein Antrag ist viel kleiner. '
      'Exportiere in XCA nur den Antrag als PEM (*.csr) und reiche ihn ein.';

  static const signed =
      'Die TrustNet Root hat euren Antrag signiert. Ladet beide Dateien '
      'herunter.';
  static String nameSet(String name) =>
      'Euer Zertifikat lautet auf $name. Das hat die Root so festgelegt.';
  static const root = 'Root-Zertifikat';
  static const ownCa = 'Euer Firmen-CA-Zertifikat';
  static const downloadRoot = 'Root-Zertifikat herunterladen';
  static const downloadCa = 'Euer Firmen-CA-Zertifikat herunterladen';

  static List<String> importSteps(XcaLanguage xca) => [
    '5. In XCA Reiter „${switch (xca) {
          XcaLanguage.german => 'Zertifikate',
          XcaLanguage.english => 'Certificates',
        }}“, dann „Import“: zuerst das Root-Zertifikat, dann das '
        'Firmen-CA-Zertifikat.',
    '6. Eure Firmen-CA steht dann eingerückt unter der TrustNet Root und '
        'trägt das Schlüsselsymbol.',
  ];
  static const importHelp =
      'Steht sie nicht darunter, fehlt der Import des Root-Zertifikats. Fehlt '
      'das Schlüsselsymbol, wurde der Antrag in einer anderen XCA-Datenbank '
      'erzeugt.';
  static const imported = 'Beide Zertifikate sind in XCA importiert';
  static const finish = 'Betriebsaufnahme abschließen';
  static const tickFirst =
      'Setze zuerst den Haken, wenn beide Zertifikate in XCA importiert sind.';
  static const newCertificate =
      'Inzwischen ist ein neues Firmen-CA-Zertifikat angekommen. Ladet beide '
      'Dateien noch einmal herunter, importiert sie und setzt dann den Haken.';
  static const submitAnother = 'Anderen Antrag einreichen';

  static const paused =
      'Die Runde ist pausiert, solange lässt sich nichts einreichen oder '
      'bestätigen.';
  static const notNow = 'Gerade lässt sich nichts einreichen.';

  static const understood = 'Verstanden';
  static const done = 'Ihr seid betriebsbereit';
  static const lesson =
      'Ab jetzt signiert ihr jedes Kundenzertifikat mit der Firmen-CA – nicht '
      'mit dem Übungs-Root. Zertifikaten vom Übungs-Root vertraut im TrustNet '
      'niemand.';
}

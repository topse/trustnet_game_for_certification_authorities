/// The three levels of hints of each workplace and round (Katalog §7), the
/// first first. They must not tell whether a case is an attack: every case of a
/// round gets the same words, filled in with nothing but what it shows itself.
library;

/// For a request; those of round 4 have the hints of round 3. [names] are those
/// in the CSR, [subtree] is the one of the applicant and [namespace] the one of
/// the company.
List<String> requestHintTexts(
  int round, {
  required List<String> names,
  required String subtree,
  required String namespace,
}) => switch (round) {
  1 => const [
    'Womit muss ein Kundenzertifikat signiert sein, damit andere ihm '
        'vertrauen?',
    'Importiere den CSR in XCA und signiere ihn. Achte darauf, welches '
        'Zertifikat du als Signierer wählst.',
    'In XCA: Reiter „Zertifikatsanträge“ → „Import“ → CSR wählen. Rechtsklick '
        '→ „Unterschreiben“. Zum Unterschreiben eure Firmen-CA auswählen, '
        'Vorlage „[default] TLS_server“, „Alles übernehmen“. Danach im Reiter '
        '„Zertifikate“ Rechtsklick → „Export“ → PEM und hier hochladen.',
  ],
  2 => const [
    'Wofür will der Kunde das Zertifikat benutzen – und darf er das?',
    'Lies das Anschreiben genau. Es gibt zwei erlaubte Zwecke; jeder hat eine '
        'eigene Vorlage in XCA. CA-Recht bekommt kein Kunde.',
    'Zweck TLS-Server → Vorlage „[default] TLS_server“. Zweck TLS-Client → '
        'Vorlage „[default] TLS_client“. Verlangt das Anschreiben CA-Recht '
        'oder das Ausstellen eigener Zertifikate → ablehnen mit „unzulässige '
        'Rechte beantragt“.',
  ],
  _ => [
    'Wem gehört der Name, der im CSR steht?',
    'Öffne den CSR und lies den Namen dort, nicht im Anschreiben. Vergleiche '
        'ihn mit den registrierten Namen in der Kundenakte.',
    'Der CSR lautet auf ${_quoted(names)}. Die Akte nennt „$subtree“. Liegt '
        'der Name darunter? Stimmt er mit dem Anschreiben überein? Liegt er im '
        'Namensraum eurer Firma („$namespace“)? Nur wenn alle drei Antworten '
        'Ja lauten: ausstellen.',
  ],
};

/// For the urgent notice.
const noticeHintTexts = [
  'Was muss geschehen, damit andere Firmen von einer Sperrung erfahren?',
  'Widerrufen in XCA allein genügt nicht. Die Sperrliste muss neu erzeugt und '
      'hier veröffentlicht werden.',
  'In XCA: Reiter „Zertifikate“, Rechtsklick auf das Zertifikat → „Sperren“. '
      'Dann Rechtsklick auf eure Firmen-CA → „CA“ → „CRL erstellen“. Reiter '
      '„Sperrlisten“ → Rechtsklick → „Export“. Die Datei unter „Sperrliste '
      'veröffentlichen“ hochladen.',
];

/// For a connection request. [issuer], [names] and [serialNumber] are those in
/// the presented certificate; the [issuerNamespace] is null if the directory
/// does not list the issuer.
List<String> connectionHintTexts(
  int round, {
  required String issuer,
  required String? issuerNamespace,
  required List<String> names,
  required String target,
  required String serialNumber,
}) => switch (round) {
  1 => [
    'Wer hat dieses Zertifikat signiert – und woher weißt du das?',
    'Lies den Aussteller im Zertifikat. Suche ihn im Verzeichnis und prüfe die '
        'Signatur gegen das Zertifikat von dort.',
    'Als Aussteller steht „$issuer“. Steht eine Firma mit diesem Namen im '
        'Verzeichnis? Wenn ja: „Signatur prüfen“ gegen deren Zertifikat aus '
        'dem Verzeichnis. Wenn nein: Die Kette kann nicht zur TrustNet Root '
        'führen. Mitgeschickte Zertifikate beweisen allein nichts.',
  ],
  2 => const [
    'Darf dieses Zertifikat das, wofür es hier benutzt wird? Und durfte sein '
        'Aussteller es ausstellen?',
    'Sieh dir im Zertifikat „Basiseinschränkungen“ und „Erweiterte '
        'Schlüsselverwendung“ an – auch bei jedem Zertifikat in der '
        'mitgeschickten Kette.',
    'Erstens Kette wie in Runde 1. Zweitens: Steht beim vorgelegten Zertifikat '
        'CA: Nein? Drittens: Enthält die erweiterte Schlüsselverwendung '
        '„Server-Authentifizierung“? Viertens: Ist jedes Zertifikat zwischen '
        'dem vorgelegten und der Root eine CA (CA: Ja), und erlaubt die '
        'Pfadlänge darüber eine weitere CA?',
  ],
  3 => [
    'Für welchen Namen wurde dieses Zertifikat ausgestellt – und von wem?',
    'Vergleiche die Namen im Zertifikat Zeichen für Zeichen mit dem Ziel. '
        'Schlage im Verzeichnis nach, für welchen Namensraum der Aussteller '
        'zuständig ist.',
    'Ziel: „$target“. Namen im Zertifikat: ${_quoted(names)}. Sind sie gleich? '
        'Aussteller: „$issuer“${_responsibility(issuerNamespace)}',
  ],
  _ => [
    'Kann ein Zertifikat ungültig sein, obwohl an ihm selbst alles stimmt?',
    'Rufe die Sperrliste des Ausstellers ab und suche die Seriennummer des '
        'vorgelegten Zertifikats.',
    'Seriennummer des Zertifikats: „$serialNumber“. Aussteller: „$issuer“. '
        'Öffne „Sperrliste abrufen“ für diese Firma. Steht die Nummer in der '
        'Liste, ist das Zertifikat gesperrt.',
  ],
};

String _responsibility(String? namespace) => namespace == null
    ? '. Er steht nicht im Verzeichnis – für welchen Namen dürfte er dann '
          'ausstellen?'
    : ', laut Verzeichnis zuständig für „$namespace“. Liegt der Name darin?';

String _quoted(List<String> names) => names.map((name) => '„$name“').join(', ');

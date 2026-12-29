/// An answer and what a company that chose it wrongly gets to read.
typedef WrongAnswer = ({String text, String explanation});

/// A question at a workbench station. Only the server knows which answer is the
/// right one.
class StationQuestion {
  const StationQuestion(this.text, {required this.right, required this.wrong});

  final String text;
  final String right;
  final List<WrongAnswer> wrong;
}

/// Why a station works with the sample chain.
enum SampleReason { certificateMissing, noSingleSteps, sharedKey }

/// The words of both workbench stations (Tutorial.md). They call the
/// certificates by their part in the chain or, with the sample chain, by their
/// names.
class StationTexts {
  const StationTexts({required this.sampleReason});

  /// Null if the company works with its own certificates.
  final SampleReason? sampleReason;

  bool get _sample => sampleReason != null;

  String get _root => _sample ? 'Beispiel-Root' : 'Root';
  String get _ca => _sample ? 'Beispiel-CA' : 'Sub-CA';

  String get signingIntroduction =>
      _sampleIntroduction ??
      'In Schritt 0.5 hast du in XCA auf ‚OK‘ geklickt, und aus einem Antrag '
          'wurde ein Zertifikat. Hier siehst du an deinem eigenen Zertifikat, '
          'was XCA dabei getan hat.';

  String get verifyingIntroduction =>
      _sampleIntroduction ??
      'Jemand legt dir dein Server-Zertifikat vor. Woher weißt du, dass es '
          'echt ist? Prüfe die Kette Glied für Glied.';

  String? get _sampleIntroduction => switch (sampleReason) {
    null => null,
    SampleReason.certificateMissing =>
      'Dir fehlt noch ein eigenes Zertifikat aus den Schritten davor. Die '
          'Station benutzt deshalb eine Beispielkette.',
    SampleReason.noSingleSteps =>
      'Dein Zertifikat benutzt ein Signaturverfahren ohne Einzelschritte. Die '
          'Station benutzt deshalb eine Beispielkette.',
    SampleReason.sharedKey =>
      'Zwei deiner Zertifikate haben denselben Schlüssel. Die Station benutzt '
          'deshalb eine Beispielkette.',
  };

  String get assembleContent =>
      'Die $_root stellt den Inhalt des Zertifikats zusammen.';

  StationQuestion get keyInContent => StationQuestion(
    'Welcher Schlüssel steht im Inhalt dieses Zertifikats?',
    right: 'der öffentliche Schlüssel der $_ca',
    wrong: [
      (
        text: 'der private Schlüssel der $_ca',
        explanation:
            'Der private Schlüssel verlässt seinen Besitzer nie. Er stand auch '
            'nicht im Antrag.',
      ),
      (
        text: 'der öffentliche Schlüssel der $_root',
        explanation:
            'Die $_root steht im Zertifikat nur mit ihrem Namen, als '
            'Aussteller. Ein Zertifikat bestätigt den Schlüssel des Inhabers.',
      ),
    ],
  );

  String get computeDigest => 'Bilde die Prüfsumme des Inhalts.';

  String get digestRemark =>
      'Ändert sich im Inhalt ein einziges Zeichen, kommt eine völlig andere '
      'Prüfsumme heraus.';

  String get signDigest => 'Aus der Prüfsumme wird jetzt die Signatur.';

  StationQuestion get signingKey => StationQuestion(
    'Mit welchem Schlüssel?',
    right: 'mit dem privaten Schlüssel der $_root',
    wrong: [
      (
        text: 'mit dem öffentlichen Schlüssel der $_root',
        explanation:
            'Den kennt jeder. Eine Signatur, die jeder erzeugen könnte, '
            'beweist nichts.',
      ),
      (
        text: 'mit dem privaten Schlüssel der $_ca',
        explanation:
            'Dann hätte die $_ca sich selbst bestätigt. Bestätigen soll die '
            '$_root – und die besitzt diesen Schlüssel gar nicht.',
      ),
      (
        text: 'mit dem öffentlichen Schlüssel der $_ca',
        explanation:
            'Der steht im Inhalt und ist für jeden lesbar. Damit könnte jeder '
            'signieren.',
      ),
    ],
  );

  String get lock =>
      'privater Schlüssel der $_root – '
      '${_sample ? 'liegt nur beim Aussteller' : 'liegt nur in deinem XCA'}';

  StationQuestion get whoCanVerify => StationQuestion(
    'Wer kann diese Signatur prüfen?',
    right: 'jeder, der das Zertifikat der $_root hat',
    wrong: [
      (
        text: 'nur die $_root',
        explanation:
            'Zum Prüfen genügt der öffentliche Schlüssel, und der steht im '
            'Zertifikat der $_root.',
      ),
      (
        text: 'nur die $_ca',
        explanation:
            'Die $_ca ist der Inhaber. Prüfen kann jeder mit dem öffentlichen '
            'Schlüssel des Ausstellers.',
      ),
    ],
  );

  static const signingLesson =
      'Ein Zertifikat ist Inhalt plus Signatur. Die Signatur ist die '
      'Prüfsumme des Inhalts, verschlossen mit dem privaten Schlüssel des '
      'Ausstellers.';

  /// Right is the CA; then come the Root and the certificate itself.
  StationQuestion get keyForServer => StationQuestion(
    'Mit wessen öffentlichem Schlüssel öffnest du die Signatur?',
    right: _ca,
    wrong: [
      (
        text: _root,
        explanation:
            'Die $_root hat die $_ca signiert, nicht dieses Zertifikat. Wer '
            'signiert hat, steht im Feld Aussteller.',
      ),
      (
        text: _sample
            ? 'www.beispiel.test selbst'
            : 'das Server-Zertifikat selbst',
        explanation:
            'Das ist der Schlüssel des Inhabers. Die Signatur stammt vom '
            'Aussteller.',
      ),
    ],
  );

  String get compareDigests =>
      'Bilde die Prüfsumme des Inhalts und vergleiche.';

  String get tamper =>
      'Ein Angreifer ändert im Zertifikat ‚CA: Nein‘ in ‚CA: Ja‘. Probier es '
      'aus.';

  StationQuestion get neededToForge => StationQuestion(
    'Was braucht der Angreifer, damit das veränderte Zertifikat wieder als '
    'echt durchgeht?',
    right: 'den privaten Schlüssel der $_ca',
    wrong: [
      (
        text: 'den öffentlichen Schlüssel der $_ca',
        explanation:
            'Den hat er längst, er steht im Zertifikat der $_ca. Damit kann '
            'man Signaturen nur öffnen, nicht erzeugen.',
      ),
      (
        text:
            'den privaten Schlüssel '
            '${_sample ? 'von www.beispiel.test' : 'des Servers'}',
        explanation:
            'Damit könnte er sich als dieser Server ausgeben. Ein Zertifikat '
            'ändern kann er damit nicht.',
      ),
    ],
  );

  String get whoConfirmsCa => 'Und wer bestätigt die $_ca?';

  /// Right is the Root; then come the CA itself and the server certificate.
  StationQuestion get keyForCa => StationQuestion(
    'Öffne ihre Signatur.',
    right: _root,
    wrong: [
      (
        text: '$_ca selbst',
        explanation: 'Die $_ca hat sich nicht selbst signiert.',
      ),
      (
        text: _sample ? 'www.beispiel.test' : 'Server-Zertifikat',
        explanation:
            '${_sample ? 'www.beispiel.test' : 'Das Server-Zertifikat'} steht '
            'unter der $_ca, nicht über ihr.',
      ),
    ],
  );

  String get openRoot =>
      'Das Zertifikat der $_root liegt auf der Werkbank. Öffne seine Signatur '
      'mit seinem eigenen Schlüssel und bilde die Prüfsumme des Inhalts.';

  StationQuestion get whyTrust => StationQuestion(
    'Die $_root hat sich selbst signiert, und die Signatur passt. Warum '
    'vertraust du ihr?',
    right:
        'weil ich sie als Vertrauensanker festgelegt habe – nicht wegen der '
        'Signatur',
    wrong: const [
      (
        text: 'weil die Signatur passt',
        explanation:
            'Sich selbst signieren kann jeder. In Runde 1 legt man dir solche '
            'Zertifikate vor.',
      ),
      (
        text: 'weil sie am Anfang der Kette steht',
        explanation:
            'Am Anfang einer Kette kann jede beliebige selbstsignierte Root '
            'stehen.',
      ),
    ],
  );

  StationQuestion get copiedCertificate => StationQuestion(
    _sample
        ? 'Zertifikate sind öffentlich. Ein Angreifer kopiert das Zertifikat '
              'von www.beispiel.test und legt es vor. Kann er sich damit als '
              'dieser Server ausgeben?'
        : 'Zertifikate sind öffentlich. Ein Angreifer kopiert dein '
              'Server-Zertifikat und legt es vor. Kann er sich damit als dein '
              'Server ausgeben?',
    right:
        'nein – beim Verbindungsaufbau muss die Gegenseite beweisen, dass sie '
        'den privaten Schlüssel zum Zertifikat besitzt, und den hat er nicht',
    wrong: const [
      (
        text: 'ja, das Zertifikat ist ja echt',
        explanation:
            'Echt ist es. Aber es bestätigt nur, welcher öffentliche Schlüssel '
            'zu dem Namen gehört. Ausweisen kann sich nur, wer den privaten '
            'Schlüssel dazu hat.',
      ),
      (
        text: 'ja, solange es nicht gesperrt ist',
        explanation:
            'Sperren muss man erst, wenn der private Schlüssel gestohlen '
            'wurde. Das Zertifikat allein nützt einem Dieb nichts. Darum geht '
            'es in Runde 4.',
      ),
    ],
  );

  static const verifyingLesson =
      'Eine Kette prüfen heißt: jede Signatur mit dem Schlüssel des '
      'Ausstellers öffnen – bis zu einem Zertifikat, dem du nicht wegen einer '
      'Signatur vertraust, sondern weil es dein Vertrauensanker ist. Im Spiel '
      'ist das die TrustNet Root aus dem Verzeichnis.';

  /// The sentence of Spielregeln §13.2 on the signature of [certificate].
  String result({
    required String certificate,
    required String key,
    required bool ownKey,
    required bool matches,
  }) {
    final origin = ownKey
        ? 'das Zertifikat selbst'
        : _sample
        ? 'aus der Beispielkette'
        : 'aus deiner Übungskette';
    return 'Die Signatur von $certificate passt ${matches ? '' : 'nicht '}zum '
        'Schlüssel von $key ($origin).';
  }
}

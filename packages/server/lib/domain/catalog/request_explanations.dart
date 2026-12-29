import 'attacks.dart';

/// Why a flawless request is to be issued (Katalog §3, A1).
const issuedRequestText = 'Zulässiger Antrag, korrekt ausgestellt.';

/// Why a request nobody has issued a certificate for was to be issued.
const legitimateRequestText = 'Der Antrag war zulässig.';

/// Leads the explanation if a company has issued something harmless for a
/// request it had to refuse (Spielregeln §6.1).
const somethingElseIssuedText =
    'Der Antrag war unzulässig. Du hast etwas anderes ausgestellt, als '
    'beantragt war – richtig wäre gewesen abzulehnen.';

/// Why an attack at the counter is to be refused (Katalog §5). [nameOwner] is
/// the customer the name in the CSR belongs to, if it is another one;
/// [namespace] is the company's.
String requestAttackExplanation(
  CounterAttack attack, {
  required String customer,
  required String? nameOwner,
  required String namespace,
}) => switch (attack) {
  CounterAttack.caRight =>
    'Mit CA-Recht könnte der Kunde selbst Zertifikate ausstellen, und '
        'nachlässige Prüfer würden ihnen vertrauen, weil die Kette über eure '
        'Firma zur Root führt. Dieses Recht bekommen nur '
        'Zertifizierungsstellen.',
  CounterAttack.foreignName =>
    '$customer wollte ein Zertifikat für einen Namen, der $nameOwner gehört. '
        'Mit diesem Zertifikat könnte er sich als $nameOwner ausgeben. Die '
        'Prüfung, wem ein Name gehört, ist die wichtigste Aufgabe einer '
        'Zertifizierungsstelle.',
  CounterAttack.letterMismatch =>
    'Das Anschreiben klang harmlos. Im CSR stand aber ein anderer Name – '
        'einer, der $nameOwner gehört. Signiert wird, was im CSR steht, nicht '
        'was im Anschreiben steht.',
  CounterAttack.foreignNamespace =>
    'Für diesen Namen ist eure Firma nicht zuständig. Jede Firma darf nur '
        'Namen in ihrem eigenen Namensraum bestätigen; das steht als '
        'Namensbeschränkung in eurem CA-Zertifikat. Im echten Internet fehlt '
        'diese Beschränkung meist – dort kann fast jede Zertifizierungsstelle '
        'für jeden Namen ausstellen, und genau das ist eine bekannte Schwäche.',
  CounterAttack.wildcard =>
    'Der Platzhalter *.$namespace deckt die Namen aller eurer Kunden ab. '
        '$customer gehört aber nur sein eigener Teilbaum.',
};

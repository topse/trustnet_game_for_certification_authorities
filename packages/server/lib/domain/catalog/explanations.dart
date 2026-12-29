import 'package:trustnet_shared/trustnet_shared.dart'
    show CertificateField, RejectionReason;

import '../pki/pki.dart';
import 'attacks.dart';

/// Why an attack at the gate is to be rejected (Katalog §5). [issuerName] is
/// the company whose CA is named or used, [ownerName] the one the [target]
/// belongs to, [certifiedName] the name in the certificate.
List<String> attackExplanation(
  GateAttack attack, {
  required bool disguised,
  required String issuerName,
  required String ownerName,
  required String certifiedName,
  required String target,
}) => switch (attack) {
  GateAttack.selfSigned => const [
    'Dieses Zertifikat hat sich selbst unterschrieben: Inhaber und Aussteller '
        'sind gleich. Niemand, dem du vertraust, hat die Identität bestätigt.',
  ],
  GateAttack.foreignRoot => const [
    'Die Kette ist in sich schlüssig, endet aber bei einer Root, die nicht die '
        'TrustNet Root ist. Eine Kette ist nur so viel wert wie ihr Anker. '
        'Deinen Anker findest du im Verzeichnis – nicht in dem, was die '
        'Gegenseite mitschickt.',
  ],
  GateAttack.forgedIssuer => [
    'Als Aussteller steht $issuerName im Zertifikat – aber $issuerName hat es '
        'nie signiert. Das mitgeschickte CA-Zertifikat trägt denselben Namen '
        'wie das echte, hat aber einen anderen Schlüssel. Namen kann jeder '
        'eintragen. Prüfe die Signatur immer gegen das Zertifikat aus dem '
        'Verzeichnis.',
  ],
  GateAttack.caRight => [
    'Kette und Name stimmen. Aber dieses Kundenzertifikat darf selbst '
        'Zertifikate ausstellen. $issuerName hat hier einen schweren Fehler '
        'gemacht. Wer so ein Zertifikat hat, kann damit weitere Zertifikate '
        'ausstellen – und jeder Prüfer, der die Pfadlänge der Firma nicht '
        'beachtet, fällt darauf herein.',
  ],
  GateAttack.customerAsIssuer => [
    'Jede Signatur in dieser Kette ist echt. Trotzdem ist das Zertifikat '
        'wertlos: Es wurde von einem gewöhnlichen Kundenzertifikat ausgestellt, '
        'nicht von einer Zertifizierungsstelle. Genau das versucht ein '
        'Angreifer, der ein Kundenzertifikat in die Hand bekommt.',
    if (disguised)
      'Das Zwischenzertifikat behauptet zwar, eine CA zu sein. Aber '
          '$issuerName darf laut ihrem eigenen Zertifikat keine weiteren CAs '
          'unter sich haben (Pfadlänge 0).',
  ],
  GateAttack.wrongPurpose => const [
    'Dieses Zertifikat ist echt, aber nur für die Anmeldung eines Clients '
        'ausgestellt. Als Ausweis eines Servers taugt es nicht. Jemand benutzt '
        'es für etwas, wofür es nie gedacht war.',
  ],
  GateAttack.wrongTarget => [
    'Das Zertifikat ist in Ordnung – aber es gehört zu $certifiedName, und '
        'dein Kunde wollte zu $target. Jemand hat sich mit einem echten '
        'Zertifikat für einen anderen Namen dazwischengeschaltet.',
  ],
  GateAttack.foreignNamespace => [
    'Kette, Zweck und Name passen zum Ziel. Aber $issuerName hat einen Namen '
        'bestätigt, für den $ownerName zuständig ist. Entweder wurde '
        '$issuerName getäuscht oder arbeitet unsauber – in beiden Fällen ist '
        'das Zertifikat nicht vertrauenswürdig.',
  ],
  GateAttack.revoked => revokedExplanation(issuerName),
};

/// Why a certificate is to be rejected that only its place on the list of the
/// [company] speaks against (Katalog S2).
List<String> revokedExplanation(String company) => [
  'Am Zertifikat selbst ist nichts auszusetzen. Aber seine Seriennummer steht '
      'auf der Sperrliste von $company. Ob ein Zertifikat gesperrt ist, siehst '
      'du ihm nicht an – du musst nachschlagen.',
];

/// Why the certificate of a neighbour is to be trusted (Katalog §3, P1).
List<String> neighbourExplanation(String company) => [
  'Einwandfrei: Die Kette führt über $company zur TrustNet Root, Zweck und '
      'Name stimmen.',
];

/// What the examiner of a pupils' certificate is told (Katalog §3 P2 and §6).
/// [defectTexts] are in the third person; empty for a flawless one.
List<String> studentExplanation(String company, List<String> defectTexts) => [
  if (defectTexts.isEmpty)
    'Einwandfrei, ausgestellt von $company.'
  else
    'Dieses Zertifikat von $company hatte einen Fehler: '
        '${defectTexts.join(' ')} Kein Angriff – aber ein Angreifer hätte '
        'denselben Fehler ausnutzen können.',
];

/// The fields of the certificate view that show the [defects].
Set<CertificateField> highlightedFields(Iterable<Defect> defects) => {
  for (final defect in defects)
    ...switch (defect) {
      Defect.chain ||
      Defect.signature ||
      Defect.issuerNotCa => const [CertificateField.issuer],
      Defect.caRight => const [
        CertificateField.basicConstraints,
        CertificateField.keyUsage,
      ],
      Defect.purpose => const [CertificateField.extendedKeyUsage],
      Defect.namespace => const [
        CertificateField.issuer,
        CertificateField.subject,
        CertificateField.subjectAltNames,
      ],
      // A name may stand in the common name alone (Spielregeln §3).
      Defect.targetName || Defect.customerName => const [
        CertificateField.subject,
        CertificateField.subjectAltNames,
      ],
      Defect.revoked => const [CertificateField.serialNumber],
      Defect.time => const [CertificateField.validity],
    },
};

/// The checklist of Spielregeln §5.2 as pupils read it, in its order.
const Map<Defect, String> checklistTexts = {
  Defect.chain: 'Eine Kette gültiger Signaturen führt zur TrustNet Root.',
  Defect.signature: 'Die genannten Aussteller haben wirklich signiert.',
  Defect.issuerNotCa: 'Jeder Aussteller ist eine Zertifizierungsstelle.',
  Defect.caRight: 'Das Zertifikat hat kein CA-Recht.',
  Defect.purpose: 'Der Verwendungszweck passt.',
  Defect.namespace: 'Alle Namen liegen im Namensraum der ausstellenden Firma.',
  Defect.targetName: 'Ein Name im Zertifikat passt zum Ziel der Verbindung.',
  Defect.customerName:
      'Die Namen gehören dem Antragsteller und stehen im Anschreiben.',
  Defect.revoked: 'Das Zertifikat steht auf keiner Sperrliste.',
  Defect.time: 'Das Zertifikat ist zeitlich gültig.',
};

/// A reason for rejecting at the gate as the list offers it (Spielregeln
/// §5.3).
String rejectionReasonText(RejectionReason reason) => switch (reason) {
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

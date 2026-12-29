import 'package:trustnet_shared/trustnet_shared.dart'
    show CertificateField, RejectionReason;

import '../pki/pki.dart';
import 'gate_entries.dart';

/// Why an attack is to be rejected (Katalog §5). [issuerName] is the company
/// the forged certificate names; only K3 mentions it.
List<String> attackExplanation(
  GateAttack attack, {
  required String issuerName,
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
};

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

/// Why a flawless request is to be issued (Katalog §3, A1).
List<String> requestExplanation() => const [
  'Zulässiger Antrag, korrekt ausgestellt.',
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

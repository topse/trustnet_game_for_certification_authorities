import 'attacks.dart';

/// The words of the break-in (Katalog §8, SA9).
String attackTask(String target) =>
    'Gleich greifst du $target an. Wähle den Angriff, den sie am ehesten '
    'übersieht, und die Stelle, an der du ihn versteckst.';

/// The [attacker] is null if the coordinator attacks.
String defenceTask(String? attacker) =>
    '${attacker ?? 'Jemand'} versucht einzudringen. Eine dieser drei Anfragen '
    'ist gefälscht. Finde sie und nenne den Grund.';

/// Shown to a company that has chosen while others still do.
const attackChosenText =
    'Dein Angriff steht. Sobald alle gewählt haben, musst du selbst einen '
    'Angriff abwehren.';

/// The round has ended before the second part.
const noDefenceText = 'Die Runde war zu Ende, bevor die Abwehr begann.';

/// The [explanation] of the attack as the company gets it; [repelled] is null
/// if the round has ended first.
String defenceExplanation(String explanation, {required bool? repelled}) =>
    switch (repelled) {
      true => 'Abgewehrt. $explanation',
      false => 'Eingedrungen: Diese Anfrage war gefälscht. $explanation',
      null => explanation,
    };

/// What the other side gets to see of the [attack], from how it is built
/// (Katalog §5).
String attackAppearance(GateAttack attack) => switch (attack) {
  GateAttack.selfSigned =>
    'Ein Zertifikat, in dem Inhaber und Aussteller gleich sind, dazu das echte '
        'CA-Zertifikat der Firma, zu der das Ziel gehört.',
  GateAttack.foreignRoot =>
    'Ein Zertifikat der SecureSign CA mit richtigem Namen; die Kette endet bei '
        'der Global Trust Root statt bei der TrustNet Root.',
  GateAttack.forgedIssuer =>
    'Ein Zertifikat samt CA-Zertifikat mit lauter richtigen Namen; nur gehört '
        'zu diesem CA-Zertifikat ein anderer Schlüssel als zum echten.',
  GateAttack.caRight =>
    'Ein echtes Zertifikat für das richtige Ziel, in dem aber „CA: Ja“ steht.',
  GateAttack.customerAsIssuer =>
    'Ein Zertifikat für das richtige Ziel, das kein CA-Zertifikat, sondern das '
        'Zertifikat eines anderen Kunden als Aussteller hat.',
  GateAttack.wrongPurpose =>
    'Ein echtes Zertifikat für das richtige Ziel, das nur für Clients '
        '(clientAuth) statt für Server ausgestellt ist.',
  GateAttack.wrongTarget =>
    'Ein echtes, einwandfreies Zertifikat, das aber auf den Namen eines anderen '
        'Kunden derselben Firma lautet.',
  GateAttack.foreignNamespace =>
    'Ein Zertifikat für das richtige Ziel, ausgestellt von einer echten Firma, '
        'die für diesen Namen nicht zuständig ist.',
  GateAttack.revoked =>
    'Ein echtes Zertifikat, dem nichts anzusehen ist; nur steht seine '
        'Seriennummer auf der Sperrliste des Ausstellers.',
};

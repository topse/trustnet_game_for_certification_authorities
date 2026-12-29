import 'package:trustnet_shared/trustnet_shared.dart';

/// The German texts of the side tasks (Bildschirme.md §2.18). Names and tasks
/// come from the server.
abstract final class SideTaskTexts {
  static const sideTask = 'Sonderauftrag';
  static String heading(String title) => '$sideTask: $title';
  static String card(String title, int reward) =>
      '$sideTask: $title · +$reward Punkte';
  static String newTask(String title) => 'Neuer $sideTask: $title';
  static String result(SideTaskState state, int points) => switch (state) {
    SideTaskState.solved => 'Gelöst – +$points Punkte',
    SideTaskState.notSolved => 'Nicht gelöst',
    SideTaskState.notWorked => 'Nicht bearbeitet',
    SideTaskState.open => 'Offen',
  };
  static String doneLine(String title, SideTaskState state, int points) =>
      '$sideTask „$title“: ${result(state, points)}';
  static String launchedLine(String title) => '$sideTask „$title“: $launched';
  static String settlementLine(String title, SideTaskState state, int points) {
    final outcome = switch (state) {
      SideTaskState.solved => 'gelöst',
      SideTaskState.notSolved => 'nicht gelöst',
      SideTaskState.notWorked => 'nicht bearbeitet',
      SideTaskState.open => 'offen',
    };
    return '$sideTask „$title“: $outcome · Punkte: $points';
  }

  static const board = 'Arbeitsfläche';
  static const solution = 'Lösung';
  static const submit = 'Abgeben';
  static const onlyOnce = 'Es gibt nur eine Abgabe.';
  static const incomplete =
      'Erst wenn alles ausgefüllt ist, könnt ihr abgeben.';
  static const blocked = 'Abgeben könnt ihr erst wieder, wenn es weitergeht.';
  static const pleaseChoose = 'Bitte wählen';
  static const dismiss = 'Liegen lassen';
  static const dismissConsequence =
      'Der Sonderauftrag verschwindet für eure ganze Firma, ohne Punkte. Er '
      'lässt sich nicht zurückholen.';
  static const close = 'Schließen';
  static const changedMeanwhile =
      'Nicht abgegeben: Der Stand hat sich geändert. Seht ihn euch an und '
      'gebt noch einmal ab.';
  static const goneTimeUp = 'Die Zeit für den Sonderauftrag ist abgelaufen.';
  static const goneLeft = 'Euer Team hat den Sonderauftrag liegen lassen.';
  static const goneRoundOver =
      'Die Runde ist vorbei, der geöffnete Sonderauftrag ist zu.';

  static String opponents(List<String> names) => names.join(' und ');
  static String duelAgainst(List<String> names) =>
      'Duell gegen ${opponents(names)}';
  static String opponentState(
    String name, {
    required bool finished,
    required bool choosing,
  }) =>
      '$name ${switch ((choosing, finished)) {
        // Handed in, left alone or out of time.
        (_, true) => 'ist fertig',
        (true, false) => 'wählt noch',
        (false, false) => 'arbeitet noch',
      }}';
  static String duelResult(DuelOutcome outcome, int bonus, String? winner) =>
      switch (outcome) {
        DuelOutcome.won => 'Duell gewonnen: +$bonus Punkte für den Sieg',
        DuelOutcome.lost => '${winner ?? 'Die Gegenseite'} war schneller',
        DuelOutcome.undecided => 'Das Duell ist noch offen',
        DuelOutcome.noWinner => 'Niemand hat richtig abgegeben: kein Sieger',
      };

  static const signatureTitle = 'Signatur';
  static const openSignature = 'Signatur öffnen';
  static String keyOf(String issuer) =>
      'Schlüssel: öffentlicher Schlüssel von $issuer';
  static const fromSignature = 'Prüfsumme aus der Signatur';
  static const computeChecksum = 'Prüfsumme berechnen';
  static const computing = 'Wird berechnet …';
  static const checksum = 'Prüfsumme';
  static String content(int index) =>
      'Inhalt ${String.fromCharCode('A'.codeUnitAt(0) + index)}';
  static const signedContent = 'Dieser Inhalt wurde signiert';

  static const trusted = 'Noch vertrauen';
  static const distrusted = 'Nicht mehr vertrauen';
  static const trustStates = [trusted, distrusted];
  static const incident = 'Vorfall';

  static String attackTarget(String name) => 'Dein Ziel: $name';
  static const attacks = 'Angriff';
  static const hideWhere = 'Wo versteckst du ihn?';
  static String position(int index) => '${index + 1}. Anfrage';
  static const launch = 'Angriff starten';
  static const launchOnce = 'Ihr könnt nur einmal starten.';
  static const launchIncomplete = 'Wählt zuerst einen Angriff und eine Stelle.';
  static const launchBlocked =
      'Starten könnt ihr erst wieder, wenn es weitergeht.';
  static const endedFirst = 'Die Runde endete vorher.';
  static const choiceOver =
      'Die Wahl ist vorbei. Gleich wird abgewehrt, dieses Fenster geht von '
      'selbst weiter.';
  static const defendNow = 'Jetzt abwehren!';
  static const defendNowNotice =
      'Der Angriff auf euch läuft: Jetzt abwehren! Öffnet den Sonderauftrag.';
  static const launched = 'Angriff gewählt';
  static const launchedWaiting =
      'Angriff gewählt. Gleich geht es mit dem Abwehren weiter.';
  static const dismissAttackConsequence =
      'Dann wählt der Zufall für eure Firma einen Angriff. Selbst wählen könnt '
      'ihr danach nicht mehr.';

  static const defenceStarts =
      'Jetzt wird abgewehrt: Findet die gefälschte Anfrage.';
  static String attacker(String? name) => name == null
      ? 'Diesmal greift euch keine Firma aus der Klasse an.'
      : 'Angreifer: $name';
  static String connection(int index) => 'Anfrage ${index + 1}';
  static String connectionTab(int index, {required bool chosen}) =>
      '${connection(index)}${chosen ? ' · gefälscht' : ''}';
  static String connectionOf(int index, String target) =>
      '${connection(index)} ($target)';
  static const forged = 'Diese Anfrage ist gefälscht';
  static const noneForged = 'Noch keine Anfrage als gefälscht markiert.';
  static String forgedChoice(String connection) => 'Gefälscht: $connection';
  static const rejectionReason = 'Abweisungsgrund';
  static const defenceIncomplete =
      'Wählt zuerst die gefälschte Anfrage und den Abweisungsgrund.';
  static const originalIncomplete = 'Wählt zuerst den signierten Inhalt.';
  static const dismissDefenceConsequence =
      'Dann gilt der Angriff als eingedrungen, ohne Punkte. Er lässt sich '
      'nicht zurückholen.';
  static const goneNow = 'Dieser Sonderauftrag ist nicht mehr offen.';

  static const ownAttack = 'Dein Angriff';
  static const ownDefence = 'Deine Abwehr';
  static const onlyDefended = 'Ihr habt nur abgewehrt.';
  static String against(String target) => 'Ziel: $target';
  static String attackName(String name) => 'Angriff: $name';
  static const gotThrough = 'durchgekommen';
  static const fendedOff = 'abgewehrt';
  static const stillRunning = 'läuft noch';
  static const repelledStamp = 'Abgewehrt';
  static const breachedStamp = 'Eingedrungen';

  static const right = 'Richtig';
  static const wrong = 'Falsch';
  static String rightChoice(String choice) => 'Richtig ist: $choice';
  static String ownAnswer(String? choice) =>
      'Eure Antwort: ${choice ?? 'keine'}';

  static const on = 'an';
  static const off = 'aus';
  static const yes = 'Ja';
  static const no = 'Nein';
  static String switched(String label, {required bool ca, required bool on}) =>
      '$label: ${ca ? (on ? yes : no) : (on ? SideTaskTexts.on : off)}';
  static const order = 'Auftrag';
  static String group(TemplateGroup group) => switch (group) {
    TemplateGroup.ca => 'CA',
    TemplateGroup.keyUsage => 'Schlüsselverwendung',
    TemplateGroup.extendedKeyUsage => 'Erweiterte Schlüsselverwendung',
  };

  static const fits = 'passt';
  static const fitsNot = 'passt nicht';
  static const nameChoices = [fits, fitsNot];
  static String certificateName(String name) => 'Name im Zertifikat: $name';
  static String target(String name) => 'Ziel: $name';

  static const timeline = 'Zeitstrahl';
  static String attempt(int number) => 'Verbindungsversuch $number';
  static String time(Duration time) {
    String two(int number) => '$number'.padLeft(2, '0');
    return '${two(time.inHours % 24)}:${two(time.inMinutes % 60)} Uhr';
  }

  static String attemptAt(int number, Duration at) =>
      '${attempt(number)} (${time(at)})';

  static const unassigned = 'Noch nicht zugeordnet';
  static const putBack = 'Zurück zu den Kärtchen';
  static String putInto(String compartment) => 'Hierher: $compartment';
  static const chooseCardFirst =
      'Zieht ein Kärtchen in ein Fach, oder klickt erst das Kärtchen und dann '
      'das Fach an.';
  static const nothingHere = 'leer';

  static const customerCertificate = 'Kundenzertifikat';
  static const cards = 'Karten';
  static const slots = ['ausgestellt von', 'Vertrauensanker'];
  static const putCard = 'Karte hier ablegen';
  static const takeCard = 'Karte herausnehmen';
  static const pickCard = 'Wählen';
  static String holder(String name) => 'Inhaber: $name';
  static String issuer(String name) => 'Aussteller: $name';
  static String fingerprint(String start) => 'Fingerabdruck: $start';
  static String cardName(String name, String start) => '$name ($start)';
  static const chooseKey = 'Gegen welche Karte prüfen?';
  static const results = 'Prüfergebnisse auf diesem Gerät';
  static String checked(
    String certificate,
    String key, {
    required bool matches,
  }) =>
      'Die Signatur von $certificate passt ${matches ? '' : 'nicht '}zum '
      'Schlüssel von $key.';
}

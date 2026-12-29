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

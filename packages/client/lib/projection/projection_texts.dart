import 'package:trustnet_shared/trustnet_shared.dart';

/// The German texts of the projection.
abstract final class ProjectionTexts {
  static String revocationList(String? issuer) =>
      issuer == null ? 'Sperrliste' : 'Sperrliste von $issuer';

  static const title = 'TrustNet';
  static const loading = 'Wird geladen …';
  static String qrCode(String address) => 'QR-Code für $address';
  static const companies = 'Firmen';
  static const noCompanies = 'Noch keine Firma.';
  static String round(int number) => 'Runde $number';
  static String nextRound(int number, String topic) => 'Runde $number: $topic';
  static const pause = 'Pause';

  static const tutorialTitle = 'Tutorial';
  static const settlementTitle = 'Abrechnung';
  static const settlementText = 'Die Runde ist vorbei.';
  static const endedTitle = 'Endstand';
  static const endedText = 'Das Spiel ist zu Ende.';

  static String handled(int cases) => 'Bearbeitete Vorgänge: $cases';
  static String sideTask(ProjectedSideTask task) {
    final solved = switch (task.solved) {
      0 => 'noch von keiner Firma',
      1 => 'von einer Firma',
      final count => 'von $count Firmen',
    };
    return 'Sonderauftrag „${task.title}“: $solved gelöst';
  }

  static const damage = 'Schaden';
  static const noIncidents = 'In dieser Runde gab es keine Angriffe.';
  static String incident(Incident incident) {
    if (incident.deceived == 0) return '${incident.name}: alle abgewehrt';
    final did = incident.desk == Desk.gate ? 'vertraut' : 'signiert';
    final have = incident.deceived == 1 ? 'hat' : 'haben';
    return '${incident.name}: ${incident.deceived} von '
        '${incident.companyCount} Firmen $have $did';
  }

  static const outage = 'Netzausfall';
  static const outageText =
      'Niemand vertraut mehr im Netz. Die Spielleitung entscheidet, wie es '
      'weitergeht.';
  static const attackOfRound = 'Angriff der Runde';
  static String attack(String name) => '$attackOfRound: $name';
  static String briefing(int round, String topic) =>
      'Dienstanweisung Nr. $round: $topic';
  static const noAttack = 'In dieser Runde gab es keinen Angriff.';
  static const ranking = 'Rangliste';
  static const outlook = 'Ausblick';
}

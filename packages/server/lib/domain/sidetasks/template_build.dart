import 'package:trustnet_shared/trustnet_shared.dart'
    show SideTaskKind, TemplateBoard, TemplateGroup, TemplateSwitch;

import 'side_task_type.dart';

/// Katalog §8, SA3.
class TemplateBuild implements SideTaskType {
  const TemplateBuild();

  static const _switches = [
    TemplateSwitch(group: TemplateGroup.ca, label: 'CA'),
    TemplateSwitch(group: TemplateGroup.keyUsage, label: 'Digitale Signatur'),
    TemplateSwitch(
      group: TemplateGroup.keyUsage,
      label: 'Schlüsselverschlüsselung',
    ),
    TemplateSwitch(
      group: TemplateGroup.keyUsage,
      label: 'Zertifikate signieren (keyCertSign)',
    ),
    TemplateSwitch(
      group: TemplateGroup.keyUsage,
      label: 'Sperrlisten signieren (cRLSign)',
    ),
    TemplateSwitch(
      group: TemplateGroup.extendedKeyUsage,
      label: 'Server-Authentifizierung',
    ),
    TemplateSwitch(
      group: TemplateGroup.extendedKeyUsage,
      label: 'Client-Authentifizierung',
    ),
  ];

  /// The solutions follow the order of the [_switches]; null is free.
  static const _orders = [
    (
      order: 'Zertifikat für einen Webserver',
      solution: [0, null, null, 0, 0, 1, null],
      explanation:
          'Entscheidend sind drei Dinge: kein CA-Recht, kein Recht, '
          'Zertifikate oder Sperrlisten zu signieren, und der Zweck '
          'Server-Authentifizierung. Mit CA-Recht könnte der Kunde selbst '
          'Zertifikate ausstellen.',
    ),
    (
      order: 'Zertifikat, mit dem sich ein Gerät an einem Server anmeldet',
      solution: [0, null, null, 0, 0, null, 1],
      explanation:
          'Entscheidend sind drei Dinge: kein CA-Recht, kein Recht, '
          'Zertifikate oder Sperrlisten zu signieren, und der Zweck '
          'Client-Authentifizierung. Mit CA-Recht könnte der Kunde selbst '
          'Zertifikate ausstellen.',
    ),
    (
      order: 'Zertifikat für eine Zertifizierungsstelle unter eurer Root',
      solution: [1, null, null, 1, null, null, null],
      explanation:
          'Entscheidend sind zwei Dinge: das CA-Recht und das Recht, '
          'Zertifikate zu signieren (keyCertSign). Ohne beides kann eine '
          'Zertifizierungsstelle keine Zertifikate ausstellen.',
    ),
  ];

  @override
  SideTaskKind get kind => SideTaskKind.templateBuild;

  @override
  int get minRound => 2;

  @override
  String get title => 'Vorlage bauen';

  @override
  SideTaskInstance build(SideTaskContext context) {
    final drawn = _orders[context.random.nextInt(_orders.length)];
    return SideTaskInstance(
      task:
          'Stelle die Vorlage so ein, dass ein Zertifikat für diesen Zweck '
          'einwandfrei ist.',
      board: PlainBoard(TemplateBoard(order: drawn.order, switches: _switches)),
      choices: List.filled(_switches.length, 2),
      start: List.filled(_switches.length, 0),
      solution: drawn.solution,
      notes: List.filled(_switches.length, null),
      explanation: drawn.explanation,
    );
  }
}

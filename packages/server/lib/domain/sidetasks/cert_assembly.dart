import 'package:trustnet_shared/trustnet_shared.dart'
    show ChoiceBoard, SideTaskKind;

import 'side_task_type.dart';

/// Katalog §8, SA7.
class CertAssembly implements SideTaskType {
  const CertAssembly();

  static const _options = [
    'kommt aus dem Antrag',
    'legt der Aussteller fest',
    'steht nicht im Zertifikat',
  ];

  /// Each item with the index of its option.
  static const _items = [
    ('Name des Inhabers', 0),
    ('öffentlicher Schlüssel des Inhabers', 0),
    ('Name des Ausstellers', 1),
    ('Seriennummer', 1),
    ('Gültigkeit', 1),
    ('CA: Ja/Nein', 1),
    ('privater Schlüssel des Inhabers', 2),
    ('privater Schlüssel des Ausstellers', 2),
  ];

  @override
  SideTaskKind get kind => SideTaskKind.certAssembly;

  @override
  int get minRound => 1;

  @override
  String get title => 'Zertifikat zusammensetzen';

  @override
  SideTaskInstance build(SideTaskContext context) {
    final items = [..._items]..shuffle(context.random);
    return SideTaskInstance(
      task:
          'Ein Kunde hat einen Antrag geschickt, und du stellst das Zertifikat '
          'aus. Woher kommt jede Angabe?',
      board: PlainBoard(
        ChoiceBoard(
          rows: [for (final (text, _) in items) text],
          options: _options,
        ),
      ),
      choices: List.filled(items.length, _options.length),
      start: List.filled(items.length, null),
      solution: [for (final (_, option) in items) option],
      notes: List.filled(items.length, null),
      explanation:
          'Der Antrag liefert Namen und öffentlichen Schlüssel. Alles andere '
          'bestimmt der Aussteller – auch, ob das Zertifikat CA-Recht trägt, '
          'egal was im Antrag gewünscht war. Private Schlüssel stehen nie in '
          'einem Zertifikat.',
    );
  }
}

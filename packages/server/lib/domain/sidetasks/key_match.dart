import 'package:trustnet_shared/trustnet_shared.dart'
    show ChoiceBoard, SideTaskKind;

import '../game/authorities.dart';
import 'side_task_type.dart';

/// Katalog §8, SA2.
class KeyMatch implements SideTaskType {
  const KeyMatch();

  static const _rowCount = 5;

  @override
  SideTaskKind get kind => SideTaskKind.keyMatch;

  @override
  int get minRound => 1;

  @override
  String get title => 'Schlüsselwahl';

  @override
  SideTaskInstance build(SideTaskContext context) {
    final SideTaskContext(:company, :random) = context;
    final customers = company.counter.customers;
    final customer = customers[random.nextInt(customers.length)].name;
    final ca = companyCaName(company.name);
    final options = [
      'privater Schlüssel der $ca',
      'öffentlicher Schlüssel der $ca',
      'privater Schlüssel von $customer',
      'öffentlicher Schlüssel von $customer',
      'öffentlicher Schlüssel der TrustNet Root',
    ];
    // Each activity with the index of its option.
    final activities = [
      ('ein Zertifikat für $customer signieren', 0),
      ('die Signatur des Zertifikats für $customer prüfen', 1),
      ('die Sperrliste von ${company.name} signieren', 0),
      ('einen Antrag (CSR) von $customer signieren', 2),
      ('die Signatur eines Antrags von $customer prüfen', 3),
      ('steht im Zertifikat für $customer', 3),
      ('steht im Zertifikat der $ca', 1),
      ('die Signatur des Zertifikats der $ca prüfen', 4),
    ]..shuffle(random);
    final asked = activities.sublist(0, _rowCount);
    return SideTaskInstance(
      task:
          'Welcher Schlüssel wird gebraucht? Ordne jeder Zeile einen '
          'Schlüssel zu.',
      board: PlainBoard(
        ChoiceBoard(
          rows: [for (final (text, _) in asked) text],
          options: options,
        ),
      ),
      choices: List.filled(_rowCount, options.length),
      start: List.filled(_rowCount, null),
      solution: [for (final (_, option) in asked) option],
      notes: List.filled(_rowCount, null),
      explanation:
          'Signiert wird immer mit dem eigenen privaten Schlüssel. Geprüft '
          'wird mit dem öffentlichen Schlüssel dessen, der signiert hat. In '
          'einem Zertifikat steht der öffentliche Schlüssel des Inhabers.',
    );
  }
}

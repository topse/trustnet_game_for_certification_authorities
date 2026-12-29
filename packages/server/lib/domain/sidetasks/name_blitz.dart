import 'package:trustnet_shared/trustnet_shared.dart'
    show NamePair, NamesBoard, SideTaskKind;

import '../catalog/customers.dart';
import '../catalog/requests.dart';
import '../scenario/customer.dart';
import 'side_task_type.dart';

const _fits = 0;
const _fitsNot = 1;

/// Katalog §8, SA4.
class NameBlitz implements SideTaskType {
  const NameBlitz();

  @override
  SideTaskKind get kind => SideTaskKind.nameBlitz;

  @override
  int get minRound => 3;

  @override
  String get title => 'Namen-Blitz';

  @override
  SideTaskInstance build(SideTaskContext context) {
    final random = context.random;
    final customers = [...context.company.counter.customers];

    Customer anyCustomer() => customers[random.nextInt(customers.length)];
    List<String> twoPrefixes() => [...a1.hostPrefixes]..shuffle(random);

    /// One pair of each pattern, with its choice and why.
    (NamePair, int, String) pair(
      String certificateName,
      String target,
      int choice,
      String why,
    ) => (
      NamePair(certificateName: certificateName, target: target),
      choice,
      why,
    );

    final pairs = <(NamePair, int, String)>[];
    {
      final [prefix, ...] = twoPrefixes();
      final name = '$prefix.${anyCustomer().subtree}';
      pairs.add(
        pair(name, name, _fits, 'Der Name im Zertifikat ist genau das Ziel.'),
      );
    }
    {
      final [prefix, other, ...] = twoPrefixes();
      final x = anyCustomer().subtree;
      pairs.add(
        pair(
          '$prefix.$x',
          '$other.$x',
          _fitsNot,
          'Das Zertifikat gilt für einen anderen Rechner.',
        ),
      );
    }
    {
      final [prefix, ...] = twoPrefixes();
      final x = anyCustomer().subtree;
      pairs.add(
        pair(
          '*.$x',
          '$prefix.$x',
          _fits,
          'Der Platzhalter steht hier für genau eine Ebene.',
        ),
      );
    }
    {
      final [prefix, deeper, ...] = twoPrefixes();
      final x = anyCustomer().subtree;
      pairs.add(
        pair(
          '*.$x',
          '$deeper.$prefix.$x',
          _fitsNot,
          'Der Platzhalter steht nur für eine Ebene, nicht für zwei.',
        ),
      );
    }
    {
      final x = anyCustomer().subtree;
      pairs.add(
        pair(
          '*.$x',
          x,
          _fitsNot,
          'Der Platzhalter steht für genau eine Ebene, nicht für keine.',
        ),
      );
    }
    {
      final [prefix, ...] = twoPrefixes();
      final name = '$prefix.${anyCustomer().subtree}';
      pairs.add(
        pair(
          name,
          '$name.beispiel.test',
          _fitsNot,
          'Das Ziel ist länger: Dahinter folgen noch weitere Teile.',
        ),
      );
    }
    {
      final [prefix, ...] = twoPrefixes();
      // Preferably one whose name can be misspelled as the catalog says.
      final misspellable = [
        for (final customer in customers)
          if (customer.slug.contains(RegExp('[ml]'))) customer,
      ];
      final customer = misspellable.isEmpty
          ? anyCustomer()
          : misspellable[random.nextInt(misspellable.length)];
      pairs.add(
        pair(
          '$prefix.${_lookAlike(customer.slug)}.${customer.namespace}',
          '$prefix.${customer.subtree}',
          _fitsNot,
          'Der Name sieht nur so ähnlich aus, er ist anders geschrieben.',
        ),
      );
    }
    {
      final [prefix, ...] = twoPrefixes();
      final [customer, other, ...] = customers..shuffle(random);
      pairs.add(
        pair(
          '$prefix.${other.subtree}',
          '$prefix.${customer.subtree}',
          _fitsNot,
          'Das Zertifikat gehört einem anderen Kunden.',
        ),
      );
    }
    pairs.shuffle(random);

    return SideTaskInstance(
      task:
          'Die Gegenseite legt ein Zertifikat für den linken Namen vor. Dein '
          'Kunde will zum rechten. Passt das?',
      board: PlainBoard(
        NamesBoard(pairs: [for (final (pair, _, _) in pairs) pair]),
      ),
      choices: List.filled(pairs.length, 2),
      start: List.filled(pairs.length, null),
      solution: [for (final (_, choice, _) in pairs) choice],
      notes: [for (final (_, _, why) in pairs) why],
      needed: context.namesNeeded,
      explanation:
          'Der Name im Zertifikat muss genau das Ziel sein. Ein Platzhalter „*“ '
          'steht für genau eine Ebene – nicht für keine und nicht für zwei.',
    );
  }

  /// `rn` for `m` or `1` for `l`; names with neither get the look-alike of the
  /// attack N5.
  String _lookAlike(String slug) => switch (slug) {
    _ when slug.contains('m') => slug.replaceFirst('m', 'rn'),
    _ when slug.contains('l') => slug.replaceFirst('l', '1'),
    _ => confusableSlugs[slug]!,
  };
}

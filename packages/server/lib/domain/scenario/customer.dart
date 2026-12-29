import 'dart:math';

import '../catalog/customers.dart';

/// A customer of one company, played by the coordinator.
class Customer {
  const Customer({
    required this.number,
    required this.name,
    required this.subtree,
  });

  /// Five digits.
  final int number;
  final String name;

  /// This name and all names below it belong to the customer.
  final String subtree;

  /// The first label of the [subtree].
  String get slug => subtree.substring(0, subtree.indexOf('.'));

  /// The one of the customer's company.
  String get namespace => subtree.substring(slug.length + 1);
}

/// The customers of a company that certifies names within [namespace].
List<Customer> drawCustomers({
  required String namespace,
  required Random random,
}) {
  final numbers = <int>{};
  while (numbers.length < customersPerCompany) {
    numbers.add(10000 + random.nextInt(90000));
  }
  final drawn = ([...customerCatalog]..shuffle(random)).iterator;
  return [
    for (final number in numbers)
      if (drawn.moveNext())
        Customer(
          number: number,
          name: drawn.current.name,
          subtree: '${drawn.current.slug}.$namespace',
        ),
  ];
}

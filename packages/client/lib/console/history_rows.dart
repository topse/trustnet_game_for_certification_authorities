import 'package:trustnet_shared/trustnet_shared.dart';

/// The rounds of a company, each with which time its number was played.
List<(CompanyRound round, int time)> numberedRounds(CompanyHistory company) {
  final times = <int, int>{};
  return [
    for (final round in company.rounds)
      (round, times.update(round.round, (n) => n + 1, ifAbsent: () => 1)),
  ];
}

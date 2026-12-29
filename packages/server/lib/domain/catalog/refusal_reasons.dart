import 'package:trustnet_shared/trustnet_shared.dart' show RefusalReason;

/// The round from which on each reason is offered (Spielregeln §5.3).
const _offeredFromRound = {
  RefusalReason.rights: 2,
  RefusalReason.notOwner: 3,
  RefusalReason.letterMismatch: 3,
  RefusalReason.namespace: 3,
};

/// What a company can refuse a request for in the [round]; nothing in the
/// first.
List<RefusalReason> refusalReasonsOfRound(int round) => [
  for (final reason in RefusalReason.values)
    if (_offeredFromRound[reason]! <= round) reason,
];

/// As the list at the counter offers it.
String refusalReasonText(RefusalReason reason) => switch (reason) {
  RefusalReason.rights => 'unzulässige Rechte beantragt',
  RefusalReason.notOwner => 'Antragsteller besitzt den Namen nicht',
  RefusalReason.letterMismatch => 'Anschreiben und CSR stimmen nicht überein',
  RefusalReason.namespace => 'Name liegt außerhalb unseres Namensraums',
};

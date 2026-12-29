import 'package:trustnet_shared/trustnet_shared.dart';

/// Something on the desk that can be opened: a request or a complaint at the
/// counter, a connection request at the gate, or a judged briefing case at
/// either.
sealed class DeskCase {
  const DeskCase();

  String get id;

  /// Whom or what it is about, as notices name it.
  String get subject;

  /// Time left as the server said it; null for what has no deadline.
  Duration? get remaining;
}

final class DeskRequest extends DeskCase {
  const DeskRequest(this.data);

  final RequestCase data;

  @override
  String get id => data.id;

  @override
  String get subject => data.request.customer.name;

  @override
  Duration? get remaining => data.remaining;
}

final class DeskComplaint extends DeskCase {
  const DeskComplaint(this.data);

  final ComplaintCase data;

  @override
  String get id => data.id;

  @override
  String get subject => data.request.customer.name;

  @override
  Duration? get remaining => null;
}

final class DeskConnection extends DeskCase {
  const DeskConnection(this.data);

  final ConnectionCase data;

  @override
  String get id => data.id;

  @override
  String get subject => data.target;

  @override
  Duration? get remaining => data.remaining;
}

/// An urgent notice; there is no verdict on it and no deadline.
final class DeskNotice extends DeskCase {
  const DeskNotice(this.data);

  final UrgentNotice data;

  @override
  String get id => data.id;

  @override
  String get subject => data.customerName;

  @override
  Duration? get remaining => null;
}

/// A briefing case that shows its resolution until it is closed.
final class DeskJudged extends DeskCase {
  const DeskJudged(this.data, {required this.atGate});

  final JudgedBriefing data;
  final bool atGate;

  @override
  String get id => data.id;

  @override
  String get subject => data.subject;

  @override
  Duration? get remaining => null;
}

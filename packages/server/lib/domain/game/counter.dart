import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show CaseOutcome, ClosedCase, ComplaintState;

import '../catalog/requests.dart';
import '../pki/pki.dart';
import '../scenario/customer.dart';
import '../scenario/request.dart';
import 'directory.dart';
import 'game_config.dart';
import 'key_source.dart';
import 'places.dart';

/// A request standing at the counter.
class CounterCase implements TimedCase {
  const CounterCase({
    required this.id,
    required this.round,
    required this.deadline,
    required this.request,
  });

  @override
  final String id;

  final int round;

  @override
  final Duration deadline;

  final ScenarioRequest request;
}

/// A certificate a company has uploaded, what the silent check found and what
/// has become of it since.
class IssuedCertificate {
  IssuedCertificate({
    required this.round,
    required this.answered,
    required this.certificate,
    required this.defects,
    required this.signer,
  });

  /// The round it was uploaded in.
  final int round;

  /// The case the certificate was issued for.
  final CounterCase answered;

  final Certificate certificate;

  /// All of them, whichever round they count from.
  final List<Defect> defects;

  /// The company whose CA signed, as the directory listed it then, or null if
  /// none of them did.
  final DirectoryListing? signer;

  /// The slugs of the companies it has been presented to at the gate.
  final Set<String> presentedTo = {};

  /// Null if no company has rightly rejected it.
  ComplaintState? complaint;

  /// A certificate complained about is not presented any more.
  bool get inCirculation => complaint == null;
}

/// Another company has rightly rejected a certificate of this one (Spielregeln
/// §6.3).
class Complaint {
  Complaint({
    required this.id,
    required this.rejectedBy,
    required this.rejected,
    required this.defects,
  });

  /// Random; nothing can be read from it.
  final String id;

  /// The name of the company that rejected.
  final String rejectedBy;

  final IssuedCertificate rejected;

  /// The effective ones only.
  final List<Defect> defects;

  /// The replacement handed in last with what is effective of its defects;
  /// null before the first one.
  ({IssuedCertificate attempt, List<Defect> defects})? retry;
}

typedef Slot = Place<CounterCase, ClosedCase>;

/// The counter of one company: its customers, the open cases and what became of
/// the others. All times are game time.
class Counter {
  Counter({
    required this.customers,
    required this.config,
    required this.random,
    required this.keys,
  }) : places = Places(
         count: config.slotsPerDesk,
         refillDelay: config.refillDelay,
         expiredCase: (open) => _closed(open, CaseOutcome.expired),
       );

  final List<Customer> customers;
  final GameConfig config;
  final Random random;
  final KeySource keys;

  final Places<CounterCase, ClosedCase> places;

  List<Slot> get slots => places.all;

  final List<IssuedCertificate> _issued = [];

  /// In the order of their uploading.
  List<IssuedCertificate> get issued => List.unmodifiable(_issued);

  final List<Complaint> _complaints = [];

  /// The open ones, the oldest first.
  List<Complaint> get complaints => List.unmodifiable(_complaints);

  /// The host names used since all of them have been used once.
  final Set<String> _usedHosts = {};

  /// Puts new cases into the free places whose waiting time is over, as far as
  /// there are keys; says whether there is a new one.
  bool fill(Duration now, {required int round}) => places.fill(now, (_) {
    final key = keys.take();
    // The arrival of a key brings the caller back.
    if (key == null) return null;
    return CounterCase(
      id: newCaseId(random),
      round: round,
      deadline: now + config.requestDeadline,
      request: _newRequest(key),
    );
  });

  /// The open case with this [id].
  CounterCase openCase(String id) => places.of(id).open!;

  /// The verdict "issue" on an open case.
  void issue(IssuedCertificate certificate, {required Duration now}) {
    places.close(
      places.of(certificate.answered.id),
      _closed(certificate.answered, CaseOutcome.issued),
      at: now,
    );
    _issued.add(certificate);
  }

  void complain(Complaint complaint) {
    complaint.rejected.complaint = ComplaintState.open;
    _complaints.add(complaint);
  }

  Complaint? complaintWithId(String id) =>
      _complaints.where((complaint) => complaint.id == id).firstOrNull;

  /// The flawless [replacement] closes the [complaint].
  void resolve(Complaint complaint, IssuedCertificate replacement) {
    complaint.rejected.complaint = ComplaintState.resolved;
    _complaints.remove(complaint);
    _issued.add(replacement);
  }

  /// The round is over: open cases and complaints are discarded.
  void clear() {
    places.clear();
    for (final complaint in _complaints) {
      complaint.rejected.complaint = ComplaintState.discarded;
    }
    _complaints.clear();
  }

  static ClosedCase _closed(CounterCase closing, CaseOutcome outcome) =>
      ClosedCase(
        id: closing.id,
        customerName: closing.request.customer.name,
        outcome: outcome,
      );

  ScenarioRequest _newRequest(PrivateKey key) {
    const entry = a1;
    final open = {for (final request in places.open) request.request.hostName};
    final all = hostsFor(
      entry,
      customers,
    ).where((host) => !open.contains(host.hostName)).toList();
    var unused = all
        .where((host) => !_usedHosts.contains(host.hostName))
        .toList();
    if (unused.isEmpty) {
      _usedHosts.clear();
      unused = all;
    }
    // Two cases of one customer would look alike on the desk.
    final served = {for (final open in places.open) open.request.customer};
    final others = unused
        .where((host) => !served.contains(host.customer))
        .toList();
    final choice = others.isEmpty ? unused : others;
    final (:customer, :hostName) = choice[random.nextInt(choice.length)];
    _usedHosts.add(hostName);
    return buildRequest(
      entry: entry,
      customer: customer,
      hostName: hostName,
      key: key,
    );
  }
}

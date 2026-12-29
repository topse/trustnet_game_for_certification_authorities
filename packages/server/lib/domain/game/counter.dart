import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show CaseOutcome, ClosedCase, ComplaintState;

import '../catalog/briefing_cases.dart';
import '../catalog/requests.dart';
import '../pki/pki.dart';
import '../scenario/customer.dart';
import '../scenario/request.dart';
import 'complaint.dart';
import 'directory.dart';
import 'game_config.dart';
import 'key_source.dart';
import 'places.dart';

/// A request standing at the counter.
class CounterCase implements PlacedCase {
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
  final Duration? deadline;

  @override
  bool get briefing => deadline == null;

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

  /// The slugs of the companies that know a certificate this one replaces.
  /// That its host name comes back would tell them during the round how they
  /// have judged (Spielregeln §4.4).
  final Set<String> knownTo = {};

  /// Whether a settlement has explained it, after a verdict or a passed
  /// deadline at a gate.
  bool explained = false;

  /// Null if no company has rightly rejected it.
  ComplaintState? complaint;

  /// A certificate complained about or explained is not presented any more.
  bool get inCirculation => complaint == null && !explained;
}

typedef Slot = Place<CounterCase, ClosedCase, IssuedCertificate>;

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

  final Places<CounterCase, ClosedCase, IssuedCertificate> places;

  List<Slot> get slots => places.all;

  final List<IssuedCertificate> _issued = [];

  /// In the order of their uploading.
  List<IssuedCertificate> get issued => List.unmodifiable(_issued);

  final List<Complaint> _complaints = [];

  /// The open ones, the oldest first.
  List<Complaint> get complaints => List.unmodifiable(_complaints);

  /// The host names used since all of them have been used once.
  final Set<String> _usedHosts = {};

  /// The rounds whose briefing case has been judged.
  final Set<int> _briefedIn = {};

  /// Puts new cases into the free places whose waiting time is over, as far as
  /// there are keys; says whether there is a new one.
  bool fill(Duration now, {required int round}) {
    final briefing = _briefedIn.contains(round)
        ? null
        : counterBriefingCases[round];
    return places.fill(now, single: briefing != null, (_) {
      final key = keys.take();
      // The arrival of a key brings the caller back.
      if (key == null) return null;
      return CounterCase(
        id: newCaseId(random),
        round: round,
        deadline: briefing == null ? now + config.requestDeadline : null,
        request: _newRequest(briefing ?? a1, key),
      );
    });
  }

  /// The open case with this [id].
  CounterCase openCase(String id) => places.of(id).open!;

  /// The verdict "issue" on an open case.
  void issue(IssuedCertificate certificate, {required Duration now}) {
    final answered = certificate.answered;
    final place = places.of(answered.id);
    if (answered.briefing) {
      places.judgeBriefing(place, certificate);
      _briefedIn.add(answered.round);
    } else {
      places.close(place, _closed(answered, CaseOutcome.issued), at: now);
    }
    _issued.add(certificate);
  }

  /// See [Places.closeBriefing].
  bool closeBriefing(String caseId) =>
      places.closeBriefing((judged) => judged.answered.id == caseId);

  void complain(Complaint complaint) {
    complaint.rejected.complaint = ComplaintState.open;
    _complaints.add(complaint);
  }

  Complaint? complaintWithId(String id) =>
      _complaints.where((complaint) => complaint.id == id).firstOrNull;

  /// The flawless [replacement] closes the [complaint].
  void resolve(Complaint complaint, IssuedCertificate replacement) {
    final rejected = complaint.rejected..complaint = ComplaintState.resolved;
    replacement.knownTo
      ..addAll(rejected.presentedTo)
      ..addAll(rejected.knownTo);
    _complaints.remove(complaint);
    _issued.add(replacement);
  }

  /// The rules of the [round] now apply to the open complaints too.
  void enterRound(int round) {
    for (final complaint in _complaints) {
      complaint.round = round;
    }
  }

  /// The game is over.
  void discardComplaints() {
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

  ScenarioRequest _newRequest(RequestEntry entry, PrivateKey key) {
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

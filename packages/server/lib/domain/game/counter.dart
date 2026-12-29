import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show CaseOutcome, ClosedCase, ComplaintState, Difficulty;

import '../catalog/attacks.dart';
import '../catalog/briefing_cases.dart';
import '../catalog/requests.dart';
import '../pki/pki.dart';
import '../scenario/customer.dart';
import '../scenario/request.dart';
import 'attack_rotation.dart';
import 'complaint.dart';
import 'counter_verdict.dart';
import 'game_config.dart';
import 'key_source.dart';
import 'places.dart';
import 'request_supply.dart';

export 'counter_verdict.dart';

typedef Slot = Place<CounterCase, ClosedCase, CounterVerdict>;

/// The counter of one company: its customers, the open cases and what became of
/// the others. All times are game time.
class Counter {
  Counter({
    required List<Customer> customers,
    required this.config,
    required this.random,
    required this.keys,
  }) : _supply = RequestSupply(customers: customers, random: random),
       _attacks = AttackRotation(
         random: random,
         currentRoundWeight: config.currentRoundWeight,
       ),
       places = Places(
         count: config.slotsPerDesk,
         refillDelay: config.refillDelay,
         expiredCase: (open) => _closed(open, CaseOutcome.expired),
       );

  final GameConfig config;
  final Random random;
  final KeySource keys;
  final RequestSupply _supply;
  final AttackRotation<CounterAttack> _attacks;

  List<Customer> get customers => _supply.customers;

  final Places<CounterCase, ClosedCase, CounterVerdict> places;

  List<Slot> get slots => places.all;

  final List<IssuedCertificate> _issued = [];

  /// In the order of their uploading.
  List<IssuedCertificate> get issued => List.unmodifiable(_issued);

  final List<RefusedRequest> _refused = [];

  /// In the order in which they were refused.
  List<RefusedRequest> get refused => List.unmodifiable(_refused);

  final List<Complaint> _complaints = [];

  /// The open ones, the oldest first.
  List<Complaint> get complaints => List.unmodifiable(_complaints);

  /// The rounds whose briefing case has been judged.
  final Set<int> _briefedIn = {};

  /// Puts new cases into the free places whose waiting time is over, as far as
  /// there are keys; says whether there is a new one. [otherNamespaces] gives
  /// those of the other companies.
  bool fill(
    Duration now, {
    required int round,
    required Difficulty difficulty,
    required List<String> Function() otherNamespaces,
  }) {
    final briefing =
        counterBriefingCases.containsKey(round) && !_briefedIn.contains(round);
    return places.fill(now, single: briefing, (_) {
      final key = keys.take();
      // The arrival of a key brings the caller back.
      if (key == null) return null;
      return CounterCase(
        id: newCaseId(random),
        round: round,
        deadline: briefing ? null : now + config.requestDeadline,
        request: briefing
            ? _briefingRequest(round, key, otherNamespaces())
            : _newRequest(round, difficulty, key, otherNamespaces()),
      );
    });
  }

  ScenarioRequest _briefingRequest(
    int round,
    PrivateKey key,
    List<String> otherNamespaces,
  ) {
    final attack = counterBriefingCases[round];
    if (attack == null) return _supply.legitimate(a1, key);
    _attacks.saw(attack);
    return _supply.attack(
      attack,
      a1,
      key,
      disguised: false,
      otherNamespaces: otherNamespaces,
    );
  }

  /// Spielregeln §4.4.
  ScenarioRequest _newRequest(
    int round,
    Difficulty difficulty,
    PrivateKey key,
    List<String> otherNamespaces,
  ) {
    final open = [for (final open in places.open) open.request];
    RequestEntry entry({required bool forClients}) =>
        forClients &&
            round >= clientRequestsFromRound &&
            random.nextInt(clientRequestOneIn) == 0
        ? a2
        : a1;

    if (CounterAttack.values.every((attack) => attack.round > round) ||
        random.nextInt(100) >= config.shares.of(difficulty).counterAttack) {
      return _supply.legitimate(entry(forClients: true), key, open: open);
    }
    final attack = _attacks.draw(CounterAttack.values, round: round);
    final disguised = attack.hasDisguise && difficulty == Difficulty.hard;
    return _supply.attack(
      attack,
      entry(forClients: attack.forClients(disguised: disguised)),
      key,
      disguised: disguised,
      otherNamespaces: otherNamespaces,
      open: open,
    );
  }

  /// The open case with this [id].
  CounterCase openCase(String id) => places.of(id).open!;

  /// The verdict "issue" on an open case.
  void issue(IssuedCertificate certificate, {required Duration now}) {
    _judge(certificate, CaseOutcome.issued, now: now);
    _issued.add(certificate);
  }

  /// The verdict "refuse" on an open case.
  void refuse(RefusedRequest refused, {required Duration now}) {
    _judge(refused, CaseOutcome.refused, now: now);
    _refused.add(refused);
  }

  void _judge(
    CounterVerdict verdict,
    CaseOutcome outcome, {
    required Duration now,
  }) {
    final answered = verdict.answered;
    final place = places.of(answered.id);
    if (answered.briefing) {
      places.judgeBriefing(place, verdict);
      _briefedIn.add(answered.round);
    } else {
      places.close(place, _closed(answered, outcome), at: now);
    }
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
    complaint.rejected.complaint = ComplaintState.resolved;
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
}

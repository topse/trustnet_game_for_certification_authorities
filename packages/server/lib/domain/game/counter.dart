import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show ApiErrorCode, CaseOutcome, ClosedCase;

import '../catalog/requests.dart';
import '../pki/pki.dart';
import '../scenario/customer.dart';
import '../scenario/request.dart';
import 'directory.dart';
import 'game_config.dart';
import 'hex.dart';
import 'key_source.dart';
import 'refusal.dart';

/// A request standing at the counter.
class CounterCase {
  const CounterCase({
    required this.id,
    required this.round,
    required this.deadline,
    required this.request,
  });

  /// Random; nothing can be read from it.
  final String id;

  final int round;

  /// In game time. From this moment on the case has expired.
  final Duration deadline;

  final ScenarioRequest request;
}

/// A certificate a company has uploaded, and what the silent check found.
class IssuedCertificate {
  const IssuedCertificate({
    required this.answered,
    required this.certificate,
    required this.defects,
    required this.signer,
  });

  /// The case the certificate was issued for.
  final CounterCase answered;

  final Certificate certificate;

  /// All of them, whichever round they count from.
  final List<Defect> defects;

  /// The company whose CA signed, as the directory listed it then, or null if
  /// none of them did.
  final DirectoryListing? signer;
}

/// One place for an open case.
class Slot {
  CounterCase? open;

  /// What stood here until just now; null as soon as the next case is there.
  ClosedCase? lastClosed;

  /// In game time; null while there is nothing to wait for.
  Duration? refillAt;
}

/// The counter of one company: its customers, the open cases and what became of
/// the others. All times are game time.
class Counter {
  Counter({
    required this.customers,
    required this.config,
    required this.random,
    required this.keys,
  }) : _slots = List.generate(config.slotsPerDesk, (_) => Slot());

  final List<Customer> customers;
  final GameConfig config;
  final Random random;
  final KeySource keys;

  List<Slot> _slots;
  List<Slot> get slots => List.unmodifiable(_slots);

  int _expired = 0;

  /// How many cases have passed their deadline.
  int get expired => _expired;

  final List<IssuedCertificate> _issued = [];

  /// In the order of their uploading.
  List<IssuedCertificate> get issued => List.unmodifiable(_issued);

  /// The host names used since all of them have been used once.
  final Set<String> _usedHosts = {};

  /// When the next case expires or the next place is refilled.
  Iterable<Duration> get events => [
    for (final slot in _slots) ?slot.open?.deadline ?? slot.refillAt,
  ];

  /// Closes the cases whose deadline has passed; says whether there were any.
  bool expire(Duration now) {
    var any = false;
    for (final slot in _slots) {
      final open = slot.open;
      if (open == null || now < open.deadline) continue;
      _close(slot, CaseOutcome.expired, at: open.deadline);
      _expired++;
      any = true;
    }
    return any;
  }

  /// Puts new cases into the free places whose waiting time is over, as far as
  /// there are keys; says whether there is a new one.
  bool fill(Duration now, {required int round}) {
    var any = false;
    for (final slot in _slots) {
      final waiting = slot.refillAt;
      if (slot.open != null || (waiting != null && now < waiting)) continue;
      slot.refillAt = null;
      final key = keys.take();
      // The arrival of a key brings the caller back.
      if (key == null) continue;
      slot
        ..open = CounterCase(
          id: _newCaseId(),
          round: round,
          deadline: now + config.requestDeadline,
          request: _newRequest(key),
        )
        ..lastClosed = null;
      any = true;
    }
    return any;
  }

  /// The open case with this [id].
  CounterCase openCase(String id) => _slotOf(id).open!;

  /// The verdict "issue" on an open case.
  void issue(IssuedCertificate certificate, {required Duration now}) {
    _close(_slotOf(certificate.answered.id), CaseOutcome.issued, at: now);
    _issued.add(certificate);
  }

  /// The round is over: open cases are discarded without any consequence.
  void clear() => _slots = List.generate(config.slotsPerDesk, (_) => Slot());

  Slot _slotOf(String caseId) => _slots.firstWhere(
    (slot) => slot.open?.id == caseId,
    orElse: () => throw const Refusal(ApiErrorCode.caseClosed),
  );

  void _close(Slot slot, CaseOutcome outcome, {required Duration at}) {
    final closing = slot.open!;
    slot
      ..lastClosed = ClosedCase(
        id: closing.id,
        customerName: closing.request.customer.name,
        outcome: outcome,
      )
      ..open = null
      ..refillAt = at + config.refillDelay;
  }

  ScenarioRequest _newRequest(PrivateKey key) {
    const entry = a1;
    final open = {for (final slot in _slots) slot.open?.request.hostName};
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
    final served = {for (final slot in _slots) slot.open?.request.customer};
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

  String _newCaseId() =>
      hexWithColons(List.generate(16, (_) => random.nextInt(256)));
}

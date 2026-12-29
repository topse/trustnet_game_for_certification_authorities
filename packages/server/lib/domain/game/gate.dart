import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show ClosedConnection, Decision, GateOutcome, KeyOrigin, RejectionReason;

import '../catalog/gate_entries.dart';
import '../pki/pki.dart';
import 'company.dart';
import 'counter.dart';
import 'game_config.dart';
import 'key_source.dart';
import 'places.dart';

/// Where a presented certificate comes from. It never leaves the server.
sealed class GateSource {
  const GateSource();

  /// How many new keys building it takes.
  int get keysNeeded;
}

class AttackSource extends GateSource {
  const AttackSource(this.attack);

  final GateAttack attack;

  @override
  int get keysNeeded => attack.keysNeeded;
}

class NeighbourSource extends GateSource {
  const NeighbourSource();

  @override
  int get keysNeeded => 1;
}

/// A certificate a pupils' company has uploaded.
class StudentSource extends GateSource {
  const StudentSource(this.issuer, this.certificate);

  final Company issuer;
  final IssuedCertificate certificate;

  @override
  int get keysNeeded => 0;
}

/// A signature check a company has finished.
typedef CheckedSignature = ({
  Certificate certificate,
  KeyOrigin keyOrigin,
  Certificate keyCertificate,
  bool matches,
});

/// A connection request standing at the gate.
class ConnectionCase implements TimedCase {
  ConnectionCase({
    required this.id,
    required this.round,
    required this.deadline,
    required this.source,
    required this.target,
    required this.certificate,
    required this.sentAlong,
  });

  @override
  final String id;

  final int round;

  @override
  final Duration deadline;

  final GateSource source;

  /// The host name the customer wants to reach.
  final String target;

  /// The one of the other side.
  final Certificate certificate;

  /// The one of its issuer, as the other side has it.
  final Certificate sentAlong;

  List<Certificate> get chain => [certificate, sentAlong];

  /// The oldest first.
  final List<CheckedSignature> checks = [];

  /// Keeps each check once.
  void addCheck(CheckedSignature check) {
    final known = checks.any(
      (other) =>
          other.certificate == check.certificate &&
          other.keyOrigin == check.keyOrigin &&
          other.keyCertificate == check.keyCertificate,
    );
    if (!known) checks.add(check);
  }
}

/// A verdict a company has given, with what the server knows about it.
class GateVerdict {
  const GateVerdict({
    required this.connection,
    required this.decision,
    required this.reason,
    required this.decisionRight,
    required this.reasonRight,
    required this.effectiveDefects,
  });

  /// With its round and source.
  final ConnectionCase connection;

  final Decision decision;
  final RejectionReason? reason;
  final bool decisionRight;

  /// Null unless the certificate was rightly rejected.
  final bool? reasonRight;

  final List<Defect> effectiveDefects;
}

/// What a place is going to show; chosen once, however long the keys take.
class _Plan {
  _Plan(this.source);

  final GateSource source;
  final List<PrivateKey> keys = [];
}

typedef GatePlace = Place<ConnectionCase, ClosedConnection>;

/// The gate of one company: the open connection requests, what became of the
/// others, and which attacks it has seen. All times are game time.
class Gate {
  Gate({required this.config, required this.random, required this.keys})
    : places = Places(
        count: config.slotsPerDesk,
        refillDelay: config.refillDelay,
        expiredCase: (open) => _closed(open, GateOutcome.expired),
      );

  final GameConfig config;
  final Random random;
  final KeySource keys;

  final Places<ConnectionCase, ClosedConnection> places;

  final _plans = <GatePlace, _Plan>{};

  /// The attacks seen since all of them have been seen once, and the last one.
  final Set<GateAttack> _seenAttacks = {};
  GateAttack? _lastAttack;

  final List<GateVerdict> _verdicts = [];

  /// In the order in which they were given.
  List<GateVerdict> get verdicts => List.unmodifiable(_verdicts);

  /// Fills the free places whose waiting time is over. [student] gives the
  /// certificate of a pupils' company that can be presented, if there is one;
  /// [build] makes the case. Says whether there is a new one.
  bool fill(
    Duration now, {
    required int round,
    required StudentSource? Function() student,
    required ConnectionCase Function(GateSource, List<PrivateKey>) build,
  }) => places.fill(now, (place) {
    final plan = _plans[place] ??= _Plan(_drawSource(round, student));
    while (plan.keys.length < plan.source.keysNeeded) {
      final key = keys.take();
      // The arrival of a key brings the caller back.
      if (key == null) return null;
      plan.keys.add(key);
    }
    _plans.remove(place);
    return build(plan.source, plan.keys);
  });

  /// The open case with this [id].
  ConnectionCase openCase(String id) => places.of(id).open!;

  /// The [verdict] on an open case.
  void judge(GateVerdict verdict, {required Duration now}) {
    places.close(
      places.of(verdict.connection.id),
      _closed(verdict.connection, switch (verdict.decision) {
        Decision.trust => GateOutcome.trusted,
        Decision.reject => GateOutcome.rejected,
      }),
      at: now,
    );
    _verdicts.add(verdict);
  }

  void clear() {
    places.clear();
    _plans.clear();
  }

  static ClosedConnection _closed(
    ConnectionCase closing,
    GateOutcome outcome,
  ) => ClosedConnection(
    id: closing.id,
    target: closing.target,
    outcome: outcome,
  );

  /// Spielregeln §4.4.
  GateSource _drawSource(int round, StudentSource? Function() student) {
    final roll = random.nextInt(
      config.attackShare + config.studentShare + config.neighbourShare,
    );
    if (roll < config.attackShare) return AttackSource(_drawAttack(round));
    if (roll < config.attackShare + config.studentShare) {
      return student() ?? const NeighbourSource();
    }
    return const NeighbourSource();
  }

  GateAttack _drawAttack(int round) {
    final eligible = GateAttack.values.where((a) => a.round <= round).toList();
    var left = eligible.where((a) => !_seenAttacks.contains(a)).toList();
    if (left.isEmpty) {
      _seenAttacks.removeAll(eligible);
      // Not the same twice in a row where one round through them ends.
      left = eligible.where((a) => a != _lastAttack).toList();
      if (left.isEmpty) left = eligible;
    }
    final weighted = [
      for (final attack in left)
        for (var i = 0; i < attack.weightIn(round); i++) attack,
    ];
    final drawn = weighted[random.nextInt(weighted.length)];
    _seenAttacks.add(drawn);
    return _lastAttack = drawn;
  }
}

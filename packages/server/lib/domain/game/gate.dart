import 'dart:collection';
import 'dart:math';

import 'package:trustnet_shared/trustnet_shared.dart'
    show
        ClosedConnection,
        Decision,
        Difficulty,
        GateOutcome,
        KeyOrigin,
        RejectionReason;

import '../catalog/attacks.dart';
import '../catalog/briefing_cases.dart';
import '../pki/pki.dart';
import 'attack_rotation.dart';
import 'company.dart';
import 'connection_names.dart';
import 'counter.dart';
import 'game_config.dart';
import 'gate_judgement.dart';
import 'key_source.dart';
import 'notices.dart';
import 'places.dart';

/// Where a presented certificate comes from. It never leaves the server.
sealed class GateSource {
  const GateSource();
}

class AttackSource extends GateSource {
  /// An [attack] without a disguise is always the plain one.
  AttackSource(this.attack, {required bool disguised})
    : disguised = disguised && attack.disguise != null;

  final GateAttack attack;
  final bool disguised;

  /// What the checklist reports, in its order.
  List<Defect> get defects =>
      disguised ? attack.disguise!.defects : attack.defects;

  Set<RejectionReason> get rightReasons =>
      disguised ? attack.disguise!.rightReasons : attack.rightReasons;
}

class NeighbourSource extends GateSource {
  const NeighbourSource();
}

/// A certificate a pupils' company has uploaded.
class StudentSource extends GateSource {
  const StudentSource(this.issuer, this.certificate);

  final Company issuer;
  final IssuedCertificate certificate;
}

/// One that an urgent notice is about (Katalog S3).
class StolenSource extends StudentSource {
  StolenSource(this.notice) : super(notice.issuer, notice.certificate);

  final Notice notice;
}

/// A signature check a company has finished.
typedef CheckedSignature = ({
  Certificate certificate,
  KeyOrigin keyOrigin,
  Certificate keyCertificate,
  bool matches,
});

/// A connection request standing at the gate.
class ConnectionCase implements PlacedCase {
  ConnectionCase({
    required this.id,
    required this.round,
    required this.deadline,
    required this.source,
    required this.target,
    required this.owner,
    required this.issuer,
    required this.certificate,
    required this.sentAlong,
  });

  @override
  final String id;

  final int round;

  @override
  final Duration? deadline;

  @override
  bool get briefing => deadline == null;

  final GateSource source;

  /// The host name the customer wants to reach.
  final String target;

  /// The company the [target] belongs to.
  final NamedCompany owner;

  /// The one whose CA has signed or is said to have; the [owner] if there is
  /// none.
  final NamedCompany issuer;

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

/// As many keys as the case that needs the most: a forged CA or a customer that
/// acts as one, and the certificate below it.
const _keysPerCase = 2;

/// The gate of one company: the open connection requests, what became of the
/// others, and which attacks it has seen. All times are by
/// the company's clock.
class Gate {
  Gate({required this.config, required this.random, required this.keys})
    : _attacks = AttackRotation(
        random: random,
        currentRoundWeight: config.currentRoundWeight,
      ),
      places = Places(
        count: config.slotsPerDesk,
        refillDelay: config.refillDelay,
        expiredCase: (open) => _closed(open, GateOutcome.expired),
      );

  final GameConfig config;
  final Random random;
  final KeySource keys;

  final Places<ConnectionCase, ClosedConnection, GateVerdict> places;

  /// Those taken for the next case. Every case takes the same number, needed or
  /// not, and is chosen only then: otherwise a prompt one would tell where it
  /// comes from while keys are short.
  final _nextKeys = <PrivateKey>[];

  final Set<String> _shownTargets = {};

  /// The host names of all connections of this game.
  Set<String> get shownTargets => UnmodifiableSetView(_shownTargets);

  final AttackRotation<GateAttack> _attacks;

  final List<GateVerdict> _verdicts = [];

  /// In the order in which they were given.
  List<GateVerdict> get verdicts => List.unmodifiable(_verdicts);

  /// The rounds whose briefing case has been judged.
  final Set<int> _briefedIn = {};

  /// Fills the free places whose waiting time is over. [student] gives the
  /// certificate of a pupils' company that can be presented, if there is one,
  /// and [stolen] a stolen one, which goes before what is drawn;
  /// [build] makes the case, a briefing case or not. Says whether there is a
  /// new one.
  bool fill(
    Duration now, {
    required int round,
    required Difficulty difficulty,
    required StudentSource? Function() student,
    required StolenSource? Function() stolen,
    required ConnectionCase Function(
      GateSource,
      List<PrivateKey>, {
      required bool briefing,
    })
    build,
  }) {
    final briefing = _briefedIn.contains(round)
        ? null
        : gateBriefingCases[round];
    return places.fill(now, single: briefing != null, (_) {
      while (_nextKeys.length < _keysPerCase) {
        final key = keys.take();
        // The arrival of a key brings the caller back.
        if (key == null) return null;
        _nextKeys.add(key);
      }
      final opened = build(
        briefing == null
            ? stolen() ?? _drawSource(round, difficulty, student)
            : _briefingSource(briefing),
        [..._nextKeys],
        briefing: briefing != null,
      );
      _nextKeys.clear();
      _shownTargets.add(opened.target);
      return opened;
    });
  }

  /// The open case with this [id].
  ConnectionCase openCase(String id) => places.of(id).open!;

  /// The [verdict] on an open case.
  void judge(GateVerdict verdict, {required Duration now}) {
    final connection = verdict.connection;
    final place = places.of(connection.id);
    if (connection.briefing) {
      places.judgeBriefing(place, verdict);
      _briefedIn.add(connection.round);
    } else {
      final outcome = switch (verdict.decision) {
        Decision.trust => GateOutcome.trusted,
        Decision.reject => GateOutcome.rejected,
      };
      places.close(place, _closed(connection, outcome), at: now);
    }
    _verdicts.add(verdict);
  }

  /// See [Places.closeBriefing].
  bool closeBriefing(String caseId) =>
      places.closeBriefing((judged) => judged.connection.id == caseId);

  void clear() => places.clear();

  static ClosedConnection _closed(
    ConnectionCase closing,
    GateOutcome outcome,
  ) => ClosedConnection(
    id: closing.id,
    target: closing.target,
    outcome: outcome,
  );

  GateSource _briefingSource(GateAttack attack) {
    _attacks.saw(attack);
    return AttackSource(attack, disguised: false);
  }

  /// Spielregeln §4.4.
  GateSource _drawSource(
    int round,
    Difficulty difficulty,
    StudentSource? Function() student,
  ) {
    final shares = config.shares.of(difficulty);
    final roll = random.nextInt(
      shares.gateAttack + shares.gateStudent + shares.gateNeighbour,
    );
    if (roll < shares.gateAttack) {
      return AttackSource(
        _attacks.draw(GateAttack.values, round: round),
        disguised: difficulty == Difficulty.hard,
      );
    }
    if (roll < shares.gateAttack + shares.gateStudent) {
      return student() ?? const NeighbourSource();
    }
    return const NeighbourSource();
  }
}

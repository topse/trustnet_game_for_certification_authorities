import 'dart:math';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart' show Difficulty;

import '../catalog/attacks.dart';
import '../pki/pki.dart';
import '../scenario/connection.dart';
import 'attack_connections.dart';
import 'authorities.dart';
import 'company.dart';
import 'connection_names.dart';
import 'counter.dart';
import 'game_config.dart';
import 'gate.dart';
import 'neighbour_lists.dart';
import 'notices.dart';
import 'places.dart';

/// Chooses and builds the connection requests of the gates of one game
/// (Spielregeln §4.4).
class ConnectionSupply {
  ConnectionSupply({
    required this.clock,
    required this.random,
    required this.authorities,
    required this.config,
    required this.names,
    required this.neighbourLists,
    required this.notices,
  }) : _attacks = AttackConnections(
         clock: clock,
         random: random,
         authorities: authorities,
         names: names,
       );

  final Clock clock;
  final Random random;
  final Authorities authorities;
  final GameConfig config;
  final ConnectionNames names;
  final NeighbourLists neighbourLists;
  final Notices notices;
  final AttackConnections _attacks;

  /// Every uploaded certificate with its company, the oldest first.
  final List<(Company, IssuedCertificate)> _uploads = [];

  /// The [company] has put this certificate into circulation.
  void uploaded(Company company, IssuedCertificate certificate) =>
      _uploads.add((company, certificate));

  /// Fills the free places at the gate of the [company] at that [gameTime]; says
  /// whether there is a new connection.
  bool fill(
    Company company,
    Duration gameTime, {
    required int round,
    required Difficulty difficulty,
  }) => company.gate.fill(
    company.clock.at(gameTime),
    round: round,
    difficulty: difficulty,
    student: () => _presentable(company),
    stolen: () => switch (notices.toPresentTo(company, now: gameTime)) {
      null => null,
      final notice => StolenSource(notice),
    },
    build: (source, keys, {required briefing}) {
      final built = _present(
        company,
        source,
        keys,
        config.shares.of(difficulty),
      );
      _publishListFor(source, built);
      return _case(
        source,
        built,
        round: round,
        deadline: briefing
            ? null
            : company.clock.at(gameTime) + config.connectionDeadline,
      );
    },
  );

  /// See [NeighbourLists.publish].
  void _publishListFor(GateSource source, BuiltConnection built) {
    for (final neighbour in names.neighbours()) {
      if (neighbour.namespace != built.issuer.namespace) continue;
      neighbourLists.publish(
        neighbour.slug,
        revoking: switch (source) {
          AttackSource(attack: GateAttack.revoked) =>
            built.presentation.certificate,
          _ => null,
        },
      );
    }
  }

  /// The [attack] as the projection explains it. It is built for a customer of
  /// a neighbour, as those of the round may name a pupils' company.
  ConnectionCase example(GateAttack attack, {required bool disguised}) => _case(
    AttackSource(attack, disguised: disguised),
    _attacks.build(
      attack,
      names.pick(names.neighbours()),
      disguised: disguised,
      // Nobody ever connects to it, so any keys at hand will do.
      keys: [authorities.foreignCa.key, authorities.foreignRoot.key],
    ),
    round: attack.round,
    deadline: null,
  );

  ConnectionCase _case(
    GateSource source,
    BuiltConnection built, {
    required int round,
    required Duration? deadline,
  }) => ConnectionCase(
    id: newCaseId(random),
    round: round,
    deadline: deadline,
    source: source,
    target: built.target,
    owner: built.owner,
    issuer: built.issuer,
    certificate: built.presentation.certificate,
    sentAlong: built.presentation.sentAlong,
  );

  Set<String> _targetsOf(Company company) => {
    for (final connection in company.gate.places.open) connection.target,
  };

  /// The oldest certificate of another company that may still be presented to
  /// this one. Its host name must not have been here, neither with a genuine
  /// certificate nor with an attack: one that comes back would be a sure attack
  /// or tell how the company has judged.
  StudentSource? _presentable(Company company) {
    for (final (issuer, issued) in _uploads) {
      if (issuer != company &&
          issued.answered.request.purpose == Purpose.tlsServer &&
          issued.inCirculation &&
          issued.presentedTo.length < config.maxPresentations &&
          !company.gate.shownTargets.contains(
            issued.answered.request.hostName,
          )) {
        return StudentSource(issuer, issued);
      }
    }
    return null;
  }

  BuiltConnection _present(
    Company company,
    GateSource source,
    List<PrivateKey> newKeys,
    CaseShares shares,
  ) {
    switch (source) {
      case StudentSource(:final issuer, :final certificate):
        certificate.presentedTo.add(company.slug);
        if (source is StolenSource) source.notice.presentations++;
        final named = (name: issuer.name, namespace: issuer.namespace);
        return (
          target: certificate.answered.request.hostName,
          owner: named,
          issuer: named,
          presentation: (
            certificate: certificate.certificate,
            sentAlong: issuer.caCertificate!,
          ),
        );
      case NeighbourSource():
        final (:listing, :customer, :hostName) = names.pick(
          names.neighbours(),
          taken: _targetsOf(company),
        );
        final named = namedCompany(listing);
        return (
          target: hostName,
          owner: named,
          issuer: named,
          presentation: certifiedBy(
            authorities.neighbours[listing.slug]!,
            hostName: hostName,
            customer: customer,
            key: newKeys.last,
            now: clock.now(),
            random: random,
          ),
        );
      case AttackSource(:final attack, :final disguised):
        return _attacks.build(
          attack,
          (attack.byNeighbour ? null : _pupilsName(company, shares)) ??
              names.pick(names.neighbours(), taken: _targetsOf(company)),
          disguised: disguised,
          keys: newKeys,
        );
    }
  }

  /// The name of a pupils' company for an attack, or null if it is to use one of
  /// a neighbour. The kind of company is drawn as for a legitimate request, so
  /// that the namespace says nothing: a pupils' company only while one of its
  /// certificates could be presented, and then the one whose turn it is. So
  /// there is always a name left that has not been at this gate.
  HostPick? _pupilsName(Company company, CaseShares shares) {
    final next = _presentable(company);
    final total = shares.gateStudent + shares.gateNeighbour;
    if (next == null ||
        total == 0 ||
        random.nextInt(total) >= shares.gateStudent) {
      return null;
    }
    return names.pick([
      for (final listing in names.directory())
        if (listing.slug == next.issuer.slug) listing,
    ], taken: company.gate.shownTargets);
  }
}

import 'dart:math';

import 'package:clock/clock.dart';

import '../pki/pki.dart';
import 'authorities.dart';
import 'namespace.dart';
import 'revocation_list.dart';

const _validity = Duration(days: 30);

/// The revocation lists of the neighbour companies (Spielregeln §8.1).
class NeighbourLists {
  NeighbourLists({
    required this.clock,
    required this.random,
    required this.authorities,
  });

  final Clock clock;
  final Random random;
  final Authorities authorities;

  /// By slug; empty before the round that introduces them.
  final _lists = <String, PublishedList>{};

  PublishedList? of(String slug) => _lists[slug];

  /// Publishes the first lists, unless they are there. They hold a few numbers
  /// nobody ever sees: on an empty list the first one would give S2 away.
  void open() {
    if (_lists.isNotEmpty) return;
    for (final slug in authorities.neighbours.keys) {
      _lists[slug] = _list(slug, {
        for (var i = 3 + random.nextInt(4); i > 0; i--)
          xcaSerialNumber(random): clock.now(),
      });
    }
  }

  /// The company publishes its list anew, with the certificate it is [revoking]
  /// if there is one. That happens with every case that names it: were it only
  /// for a revoked certificate, the time of the list would give that away.
  void publish(String slug, {Certificate? revoking}) {
    if (_lists.isEmpty) return;
    _lists[slug] = listWith(slug, revoking);
  }

  /// Does so for the neighbour with this [namespace], if there is one.
  void publishFor(String namespace, {Certificate? revoking}) {
    for (final slug in authorities.neighbours.keys) {
      if (namespaceOf(slug) == namespace) publish(slug, revoking: revoking);
    }
  }

  /// The list of the company with the [revoked] certificate on it, not
  /// published.
  PublishedList listWith(String slug, Certificate? revoked) => _list(slug, {
    ...?_lists[slug]?.crl.revoked,
    if (revoked != null) revoked.serialNumber: clock.now(),
  });

  PublishedList _list(String slug, Map<BigInt, DateTime> revoked) {
    final (:certificate, :key) = authorities.neighbours[slug]!;
    final now = clock.now();
    return PublishedList(
      buildCrl(
        issuer: certificate.subject,
        signingKey: key,
        revoked: revoked,
        thisUpdate: now,
        nextUpdate: now.add(_validity),
      ),
      at: now,
    );
  }
}

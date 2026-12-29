import 'package:trustnet_shared/trustnet_shared.dart' show Hints;

import '../domain/catalog/hints.dart';
import '../domain/game/game.dart';
import '../domain/pki/pki.dart';
import 'certificate_details.dart';

/// The hints on a request; null for a briefing case, which explains itself.
Hints? requestHints(Game game, Company company, CounterCase open) {
  if (open.briefing) return null;
  final csr = open.request.csr;
  return _bought(
    game,
    open.id,
    requestHintTexts(
      open.round,
      names: _namesIn(csr.subject, csr.extensions.dnsNames),
      subtree: open.request.customer.subtree,
      namespace: company.namespace,
    ),
  );
}

/// The same for a connection request.
Hints? connectionHints(Game game, ConnectionCase open) {
  if (open.briefing) return null;
  final certificate = open.certificate;
  final issuer = game.directory
      .where((listing) => listing.certificate.subject == certificate.issuer)
      .firstOrNull;
  return _bought(
    game,
    open.id,
    connectionHintTexts(
      open.round,
      issuer: certificate.issuer.commonName ?? '${certificate.issuer}',
      issuerNamespace: issuer?.namespace,
      names: _namesIn(certificate.subject, certificate.extensions.dnsNames),
      target: open.target,
      serialNumber: serialNumberOf(certificate),
    ),
  );
}

/// Null once the notice is done.
Hints? noticeHints(Game game, Notice notice) =>
    notice.open ? _bought(game, notice.id, noticeHintTexts) : null;

Hints _bought(Game game, String caseId, List<String> texts) {
  final (:bought, :next) = game.hintsOn(caseId);
  return Hints(
    texts: texts.sublist(0, bought),
    nextPrice: next == null ? null : -next,
  );
}

/// Each once, though most stand in two places.
List<String> _namesIn(DistinguishedName subject, List<String> dnsNames) =>
    hostNames(subject, dnsNames).toSet().toList();

import 'certificate.dart';
import 'checklist.dart';
import 'directory.dart';
import 'signed.dart';

/// Where a certificate of a traced chain was taken from.
enum LinkOrigin { presented, sentAlong, directory }

/// One certificate of a traced chain.
class ChainLink {
  const ChainLink({
    required this.cert,
    required this.origin,
    required this.issuerFound,
    required this.signatureMatches,
    required this.defects,
  });

  final Certificate cert;
  final LinkOrigin origin;

  /// False only where the way ends short of the anchor: the named issuer is
  /// not available, or the certificate has signed itself. The Root misses
  /// nothing, so it is true there.
  final bool issuerFound;

  /// Whether the signature matches the key of the next link; null for the last.
  final bool? signatureMatches;

  /// The defects that concern this certificate.
  final List<Defect> defects;
}

/// The way from [cert] towards the trust anchor, for drawing it (Spielregeln
/// §13.5). An issuer is looked up by its name, first in the directory and then
/// among the certificates sent along, whether or not its signature matches.
///
/// Finds no defects of its own: it only puts each of the given [defects] to the
/// links it concerns (§5.2).
List<ChainLink> traceChain(
  Certificate cert,
  List<Certificate> presentedChain,
  DirectorySnapshot directory,
  List<Defect> defects,
) {
  final directoryCas = [
    directory.root,
    for (final company in directory.companies) company.caCertificate,
  ];
  final chain = [cert];
  final origins = [LinkOrigin.presented];
  final matches = <bool>[];
  // No certificate is taken twice, which ends self-signed ones and loops.
  while (chain.last != directory.root && chain.length < maxChainLength) {
    final (candidates, origin) = _issuerCandidates(chain, [
      (directoryCas, LinkOrigin.directory),
      (presentedChain.take(maxPresented), LinkOrigin.sentAlong),
    ]);
    if (candidates.isEmpty) break;
    final signer = candidates
        .where((c) => verifySignature(chain.last, c.publicKey))
        .firstOrNull;
    matches.add(signer != null);
    chain.add(signer ?? candidates.first);
    origins.add(origin);
  }

  final atLink = List.generate(chain.length, (_) => <Defect>[]);
  for (final defect in defects) {
    for (final index in _concerned(defect, chain, matches)) {
      atLink[index].add(defect);
    }
  }

  final reachesRoot = chain.last == directory.root;
  return [
    for (final (index, certificate) in chain.indexed)
      ChainLink(
        cert: certificate,
        origin: origins[index],
        issuerFound: index < matches.length || reachesRoot,
        signatureMatches: index < matches.length ? matches[index] : null,
        defects: atLink[index],
      ),
  ];
}

/// The certificates of the first of the [sources] that bear the name of the
/// issuer the end of the [chain] names and are not yet part of it.
(List<Certificate>, LinkOrigin) _issuerCandidates(
  List<Certificate> chain,
  List<(Iterable<Certificate>, LinkOrigin)> sources,
) {
  for (final (certificates, origin) in sources) {
    final named = [
      for (final candidate in certificates)
        if (candidate.subject == chain.last.issuer &&
            !chain.contains(candidate))
          candidate,
    ];
    if (named.isNotEmpty) return (named, origin);
  }
  return (const [], LinkOrigin.sentAlong);
}

/// The links of the [chain] a [defect] is shown at; never none.
Iterable<int> _concerned(
  Defect defect,
  List<Certificate> chain,
  List<bool> matches,
) {
  final mismatches = [
    for (final (index, match) in matches.indexed)
      if (!match) index,
  ];
  switch (defect) {
    case Defect.chain:
      // Where the way breaks: at the first false signature, else where it ends.
      if (mismatches.isNotEmpty) return [mismatches.first];
      return [chain.length - 1];
    case Defect.signature:
      return mismatches.isEmpty ? const [0] : mismatches;
    case Defect.issuerNotCa:
      return [firstUnfitIssuer(chain) ?? 0];
    case Defect.caRight ||
        Defect.purpose ||
        Defect.namespace ||
        Defect.targetName ||
        Defect.customerName ||
        Defect.revoked ||
        Defect.time:
      return const [0];
  }
}

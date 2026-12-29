import 'certificate.dart';
import 'directory.dart';
import 'extensions.dart';
import 'namespace.dart';
import 'signed.dart';

/// Far longer than any chain of the game; bounds the search through the
/// certificates a counterpart sends along.
const maxChainLength = 8;

/// A counterpart sends a chain, not a collection. Together with the length this
/// bounds the number of ways through them.
const maxPresented = 8;

/// XCA takes the start of the validity from the pupil's computer, whose clock
/// may be ahead of the server's.
const _clockTolerance = Duration(days: 1);

/// Whether something made in XCA is valid [now]. Without [until] it has no end.
bool withinValidity(
  DateTime now, {
  required DateTime from,
  required DateTime? until,
}) =>
    !now.add(_clockTolerance).isBefore(from) &&
    !(until != null && now.isAfter(until));

/// The company of the directory whose CA the certificate names as its issuer
/// and has really been signed by.
DirectoryCompany? issuingCompany(
  Certificate certificate,
  DirectorySnapshot directory,
) => directory.companies
    .where(
      (company) =>
          company.caCertificate.subject == certificate.issuer &&
          verifySignature(certificate, company.caCertificate.publicKey),
    )
    .firstOrNull;

/// Checks a customer certificate against all ten points of Spielregeln.md §5.2
/// and returns the defects in the order of that list. Which of them count in
/// the running round is up to the caller.
///
/// [targetHost] is given at the gate, [request] at the counter.
List<Defect> checkCertificate({
  required Certificate cert,
  required List<Certificate> presentedChain,
  required DirectorySnapshot directory,
  required Purpose purpose,
  required DateTime now,
  String? targetHost,
  RequestContext? request,
}) {
  final directoryCas = [
    directory.root,
    for (final company in directory.companies) company.caCertificate,
  ];

  // Every signature is checked once, however many ways lead over it.
  final checked = <(Certificate, Certificate), bool>{};
  bool signed(Certificate issuer, Certificate certificate) =>
      checked[(issuer, certificate)] ??= verifySignature(
        certificate,
        issuer.publicKey,
      );
  final presented = presentedChain.take(maxPresented).toList();

  var hasChain = false;
  var hasSoundChain = false;
  final pool = {...presented, ...directoryCas}.toList();
  for (final chain in _chains([cert], pool, directory.root, signed)) {
    hasChain = true;
    if (firstUnfitIssuer(chain) == null) {
      hasSoundChain = true;
      break;
    }
  }

  final falseIssuer = [cert, ...presented].any((certificate) {
    final named = directoryCas.where((ca) => ca.subject == certificate.issuer);
    return named.isNotEmpty && !named.any((ca) => signed(ca, certificate));
  });

  final extensions = cert.extensions;
  final caRight =
      (extensions.basicConstraints?.isCa ?? false) ||
      (extensions.keyUsage?.any(
            (usage) =>
                usage == KeyUsage.keyCertSign || usage == KeyUsage.crlSign,
          ) ??
          false);
  final requiredUsage = switch (purpose) {
    Purpose.tlsServer => ExtendedKeyUsage.serverAuth,
    Purpose.tlsClient => ExtendedKeyUsage.clientAuth,
  };

  final issuer = issuingCompany(cert, directory);
  final names = hostNames(cert.subject, extensions.dnsNames);

  return [
    if (!hasChain) Defect.chain,
    if (falseIssuer) Defect.signature,
    if (hasChain && !hasSoundChain) Defect.issuerNotCa,
    if (caRight) Defect.caRight,
    if (!(extensions.extendedKeyUsage?.contains(requiredUsage) ?? false))
      Defect.purpose,
    if (issuer != null && !namesLieWithin(names, issuer.namespace))
      Defect.namespace,
    if (targetHost != null &&
        !names.any((name) => nameCovers(name, targetHost)))
      Defect.targetName,
    if (request != null && !_belongsToApplicant(names, request))
      Defect.customerName,
    if (issuer?.revocationList?.isRevoked(cert.serialNumber) ?? false)
      Defect.revoked,
    if (!withinValidity(now, from: cert.notBefore, until: cert.notAfter))
      Defect.time,
  ];
}

/// All ways from the end of [path] to [anchor] through [pool]. Matching name
/// and a valid signature make a link, nothing else.
Iterable<List<Certificate>> _chains(
  List<Certificate> path,
  List<Certificate> pool,
  Certificate anchor,
  bool Function(Certificate issuer, Certificate certificate) signed,
) sync* {
  if (path.last == anchor) {
    yield path;
    return;
  }
  if (path.length >= maxChainLength) return;
  for (final issuer in pool) {
    if (issuer.subject == path.last.issuer &&
        !path.contains(issuer) &&
        signed(issuer, path.last)) {
      yield* _chains([...path, issuer], pool, anchor, signed);
    }
  }
}

/// Whether the [certificate] is one of a CA.
bool mayIssue(Certificate certificate) =>
    (certificate.extensions.basicConstraints?.isCa ?? false) &&
    (certificate.extensions.keyUsage?.contains(KeyUsage.keyCertSign) ?? false);

/// The index in the [chain] of the first certificate above the customer's that
/// may not act as it does; null if all may. It is not one of a CA or has more
/// CAs below it than its path length allows.
int? firstUnfitIssuer(List<Certificate> chain) {
  // CA certificates below the current one; self-issued ones do not count
  // against a path length (RFC 5280).
  var casBelow = 0;
  for (var i = 1; i < chain.length; i++) {
    final certificate = chain[i];
    final pathLength = certificate.extensions.basicConstraints?.pathLength;
    if (!mayIssue(certificate) || casBelow > (pathLength ?? maxChainLength)) {
      return i;
    }
    if (certificate.subject != certificate.issuer) casBelow++;
  }
  return null;
}

bool _belongsToApplicant(List<String> names, RequestContext request) {
  final inCertificate = {for (final name in names) normalizedName(name)};
  final inLetter = {
    for (final name in request.coverLetterNames) normalizedName(name),
  };
  return namesLieWithin(names, request.subtree) &&
      inCertificate.length == inLetter.length &&
      inCertificate.containsAll(inLetter);
}

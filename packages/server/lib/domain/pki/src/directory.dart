import 'certificate.dart';
import 'crl.dart';

/// A violated point of the checklist (Spielregeln.md §5.2), declared in the
/// order of that list.
enum Defect {
  /// `KETTE`
  chain,

  /// `SIGNATUR`
  signature,

  /// `AUSSTELLER_KEINE_CA`
  issuerNotCa,

  /// `CA_RECHT`
  caRight,

  /// `ZWECK`
  purpose,

  /// `NAMENSRAUM`
  namespace,

  /// `NAME_ZIEL`
  targetName,

  /// `NAME_KUNDE`
  customerName,

  /// `GESPERRT`
  revoked,

  /// `ZEIT`
  time,
}

enum Purpose { tlsServer, tlsClient }

/// A company as the directory lists it.
class DirectoryCompany {
  const DirectoryCompany({
    required this.caCertificate,
    required this.namespace,
    this.revocationList,
  });

  final Certificate caCertificate;
  final String namespace;
  final Crl? revocationList;
}

/// The directory at the time of a check.
class DirectorySnapshot {
  const DirectorySnapshot({required this.root, this.companies = const []});

  /// The only trust anchor.
  final Certificate root;
  final List<DirectoryCompany> companies;

  /// Those of all CAs, the Root first.
  List<Certificate> get certificates => [
    root,
    for (final company in companies) company.caCertificate,
  ];
}

/// What the counter knows about a request.
class RequestContext {
  const RequestContext({required this.subtree, required this.coverLetterNames});

  /// The subtree of the applying customer.
  final String subtree;

  /// The names the cover letter asks for.
  final List<String> coverLetterNames;
}

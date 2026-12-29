import '../pki/pki.dart';

/// A catalog entry for a request at the counter (Katalog §3).
class RequestEntry {
  const RequestEntry({
    required this.id,
    required this.purpose,
    required this.hostPrefixes,
    required this.coverLetter,
  });

  /// Never leaves the server.
  final String id;

  final Purpose purpose;

  /// What a host name of this entry starts with (Katalog §2.2).
  final List<String> hostPrefixes;

  /// What the customer writes.
  final String Function(String customerName, String hostName) coverLetter;
}

/// A request for the certificate of a TLS server; flawless.
const a1 = RequestEntry(
  id: 'A1',
  purpose: Purpose.tlsServer,
  hostPrefixes: ['www', 'shop', 'mail', 'portal', 'api', 'intern'],
  coverLetter: _serverCoverLetter,
);

String _serverCoverLetter(String customerName, String hostName) =>
    '$customerName beantragt ein Zertifikat für den Server $hostName. '
    'Zweck: TLS-Server.';

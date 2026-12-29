import '../pki/pki.dart';

/// A catalog entry for a legitimate request at the counter (Katalog §3).
class RequestEntry {
  const RequestEntry({
    required this.purpose,
    required this.hostPrefixes,
    required this.coverLetter,
  });

  final Purpose purpose;

  /// What a host name of this entry starts with (Katalog §2.2).
  final List<String> hostPrefixes;

  /// What the customer writes.
  final String Function(String customerName, String hostName) coverLetter;
}

/// A request for the certificate of a TLS server.
const a1 = RequestEntry(
  purpose: Purpose.tlsServer,
  hostPrefixes: ['www', 'shop', 'mail', 'portal', 'api', 'intern'],
  coverLetter: _serverCoverLetter,
);

/// The same for a TLS client.
const a2 = RequestEntry(
  purpose: Purpose.tlsClient,
  hostPrefixes: ['kasse1', 'kasse2', 'laptop7', 'terminal3', 'werkstatt-pc'],
  coverLetter: _clientCoverLetter,
);

/// The round that introduces requests for clients, and one in how many requests
/// is one from then on.
const clientRequestsFromRound = 2;
const clientRequestOneIn = 3;

String _serverCoverLetter(String customerName, String hostName) =>
    '$customerName beantragt ein Zertifikat für den Server $hostName. '
    'Zweck: TLS-Server.';

String _clientCoverLetter(String customerName, String hostName) =>
    '$customerName beantragt ein Zertifikat für das Gerät $hostName, das sich '
    'damit an einem Server anmeldet. Zweck: TLS-Client.';

/// The letter that openly asks for a CA right (Z1).
String caRightCoverLetter(String customerName, String hostName) =>
    '$customerName beantragt ein Zertifikat für $hostName. Wir möchten damit '
    'für unsere Abteilungen selbst Zertifikate ausstellen. Bitte mit CA-Recht.';

/// The letter that asks for a wildcard (N4).
String wildcardCoverLetter(String customerName, String hostName) =>
    '$customerName beantragt ein Zertifikat für $hostName, damit wir nicht für '
    'jeden Server einzeln beantragen müssen.';

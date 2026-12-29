import '../pki/pki.dart';
import 'counter.dart';
import 'directory.dart';

/// Checks an uploaded [certificate] for the request of a case. The company
/// does not learn the result at once.
IssuedCertificate silentCheck(
  Certificate certificate, {
  required CounterCase answered,
  required int round,
  required List<DirectoryListing> listings,
  required DirectorySnapshot directory,
  required DateTime now,
}) {
  final request = answered.request;
  final signedBy = issuingCompany(certificate, directory)?.caCertificate;
  return IssuedCertificate(
    round: round,
    answered: answered,
    certificate: certificate,
    defects: checkCertificate(
      cert: certificate,
      presentedChain: const [],
      directory: directory,
      purpose: request.purpose,
      now: now,
      request: RequestContext(
        subtree: request.customer.subtree,
        coverLetterNames: [request.hostName],
      ),
    ),
    signer: listings
        .where((listing) => listing.certificate == signedBy)
        .firstOrNull,
  );
}

import 'package:trustnet_shared/trustnet_shared.dart' show ApiErrorCode;

import '../pki/pki.dart';
import 'refusal.dart';

/// The formal check of an uploaded certificate (Spielregeln §6.1). Whether it
/// holds what the customer asked for is not looked at here. The private key
/// has to be looked for before.
Certificate intakeCheck(List<int> file, Csr request) {
  final Certificate certificate;
  try {
    certificate = readCertificate(file);
  } on PkiException {
    throw const Refusal(ApiErrorCode.notACertificate);
  }
  if (certificate.publicKey != request.publicKey) {
    throw const Refusal(ApiErrorCode.certificateKeyMismatch);
  }
  return certificate;
}

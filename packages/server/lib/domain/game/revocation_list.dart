import 'package:trustnet_shared/trustnet_shared.dart' show ApiErrorCode;

import '../pki/pki.dart';
import 'effective_defects.dart';
import 'refusal.dart';

/// The round that introduces revocation (Spielregeln §8).
final int revocationRound = effectiveFromRound(Defect.revoked);

/// A revocation list in the directory.
class PublishedList {
  const PublishedList(this.crl, {required this.at});

  final Crl crl;

  /// When it was published.
  final DateTime at;

  bool contains(Certificate certificate) =>
      crl.isRevoked(certificate.serialNumber);
}

/// The formal check of an uploaded list of the company with this [ca]
/// (Spielregeln §8.1). Whether it holds what it should is not looked at.
Crl listIntakeCheck(List<int> file, Certificate ca) {
  final Crl list;
  try {
    list = readCrl(file);
  } on PkiException {
    throw const Refusal(ApiErrorCode.notARevocationList);
  }
  if (!verifySignature(list, ca.publicKey)) {
    throw const Refusal(ApiErrorCode.revocationListSignatureInvalid);
  }
  return list;
}

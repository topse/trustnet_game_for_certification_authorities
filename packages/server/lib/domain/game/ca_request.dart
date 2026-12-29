import 'package:trustnet_shared/trustnet_shared.dart' show ApiErrorCode;

import '../pki/pki.dart';
import 'refusal.dart';

const _minKeyBits = 2048;
const _maxKeyBits = 8192;

/// The formal checks of a request for a company CA (Spielregeln §2).
Csr readCaRequest(List<int> file) {
  final Csr request;
  try {
    request = readCsr(file);
  } on PkiException {
    throw const Refusal(ApiErrorCode.notACsr);
  }
  final key = request.publicKey;
  final exponent = key.exponent;
  if (!key.isRsa ||
      key.bitLength! < _minKeyBits ||
      key.bitLength! > _maxKeyBits ||
      exponent! < BigInt.from(3) ||
      exponent.isEven ||
      exponent.bitLength > 32) {
    throw const Refusal(ApiErrorCode.csrKeyUnsuitable);
  }
  if (!verifySignature(request, key)) {
    throw const Refusal(ApiErrorCode.csrSignatureInvalid);
  }
  return request;
}

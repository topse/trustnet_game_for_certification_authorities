import 'package:dart_mappable/dart_mappable.dart';

part 'api_error.mapper.dart';

/// Why the server refused a request. The client holds the texts.
@MappableEnum()
enum ApiErrorCode {
  /// The body is missing or not readable.
  invalidRequest,

  /// Token missing or unknown, e.g. after a restart of the server.
  unauthorized,

  /// The company name has fewer than 2 or more than 24 characters.
  companyNameLength,

  /// The company name starts with "TrustNet".
  companyNameReserved,

  /// The slug made from the name would have fewer than 2 characters.
  companyNameUnusable,

  /// Another company already has this slug.
  companyNameTaken,

  /// No company has this join code.
  unknownJoinCode,

  wrongPassword,

  /// The game state doesn't allow this action (any more).
  actionNotPossible,

  /// The file isn't exactly one readable CSR.
  notACsr,

  /// The CSR's signature doesn't match its content and key.
  csrSignatureInvalid,

  /// The CSR's key isn't RSA with at least 2048 bits.
  csrKeyUnsuitable,

  /// The file holds a private key. The server keeps nothing of it.
  containsPrivateKey,

  /// A CA certificate can't be replaced during a round.
  notDuringRound,

  /// The case is not open (any more): decided, expired or of another company.
  caseClosed,

  /// The file isn't exactly one readable certificate.
  notACertificate,

  /// The certificate's public key isn't the one of the CSR.
  certificateKeyMismatch,

  /// The file isn't exactly one readable revocation list.
  notARevocationList,

  /// The revocation list's signature doesn't match the company's CA.
  revocationListSignatureInvalid,

  /// No company has this slug (any more).
  unknownCompany,

  /// The server isn't reachable under this address.
  unknownAddress,
}

/// Body of every refused request.
@MappableClass()
class ApiError with ApiErrorMappable {
  const ApiError(this.code);

  final ApiErrorCode code;
}

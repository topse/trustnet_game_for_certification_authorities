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

  /// The server isn't reachable under this address.
  unknownAddress,
}

/// Body of every refused request.
@MappableClass()
class ApiError with ApiErrorMappable {
  const ApiError(this.code);

  final ApiErrorCode code;
}

import 'package:trustnet_shared/trustnet_shared.dart';

/// A request the rules don't allow.
class Refusal implements Exception {
  const Refusal(this.code);

  final ApiErrorCode code;

  @override
  String toString() => 'Refusal(${code.name})';
}

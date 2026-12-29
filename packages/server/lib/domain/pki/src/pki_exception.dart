/// The only exception of this module for input it cannot use.
class PkiException implements Exception {
  const PkiException(this.message);

  final String message;

  @override
  String toString() => 'PkiException: $message';
}

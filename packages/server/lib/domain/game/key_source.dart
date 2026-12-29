import '../pki/pki.dart';

/// Where the keys of the customers come from. Generating one takes too long to
/// do it while somebody waits.
abstract interface class KeySource {
  /// A new key that nobody else gets, or null if none is ready.
  PrivateKey? take();

  /// Says that a key is ready after there may have been none.
  Stream<void> get arrivals;
}

/// Bytes as XCA shows them, e.g. `0A:FF`. Fingerprints are exchanged with the
/// client in this form.
String hexWithColons(List<int> bytes) => bytes
    .map((byte) => byte.toRadixString(16).padLeft(2, '0').toUpperCase())
    .join(':');

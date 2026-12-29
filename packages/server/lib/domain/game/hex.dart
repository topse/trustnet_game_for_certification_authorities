/// Bytes as hexadecimal digits, two per byte.
String hex(List<int> bytes, {String separator = ''}) => bytes
    .map((byte) => byte.toRadixString(16).padLeft(2, '0').toUpperCase())
    .join(separator);

/// Bytes as XCA shows them, e.g. `0A:FF`. Fingerprints are exchanged with the
/// client in this form.
String hexWithColons(List<int> bytes) => hex(bytes, separator: ':');

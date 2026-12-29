import '../pki/pki.dart';

/// A company as the public directory lists it.
class DirectoryListing {
  const DirectoryListing({
    required this.name,
    required this.slug,
    required this.namespace,
    required this.certificate,
  });

  final String name;
  final String slug;
  final String namespace;
  final Certificate certificate;
}

const _sortedAs = {'ä': 'a', 'ö': 'o', 'ü': 'u', 'ß': 'ss'};

/// By name without regard to case, umlauts like their base letters
/// (DIN 5007-1).
int compareByName(DirectoryListing a, DirectoryListing b) {
  String key(String name) => name.toLowerCase().replaceAllMapped(
    RegExp('[äöüß]'),
    (m) => _sortedAs[m[0]]!,
  );
  final order = key(a.name).compareTo(key(b.name));
  return order != 0 ? order : a.name.compareTo(b.name);
}

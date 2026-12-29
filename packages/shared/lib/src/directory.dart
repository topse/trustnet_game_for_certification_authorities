import 'package:dart_mappable/dart_mappable.dart';

import 'certificate.dart';

part 'directory.mapper.dart';

/// The public directory (Bildschirme §2.12).
@MappableClass()
class DirectoryView with DirectoryViewMappable {
  const DirectoryView({
    required this.root,
    required this.companies,
    required this.showsRevocationLists,
  });

  final CertificateDetails root;

  /// Sorted by name. The coordinator's own companies are among them and can't be
  /// told apart from the pupils'.
  final List<DirectoryEntry> companies;

  /// From round 4 on; before it no entry has a list.
  final bool showsRevocationLists;
}

/// What a company has published (Spielregeln §8.1). Facts only.
@MappableClass()
class PublishedRevocationList with PublishedRevocationListMappable {
  const PublishedRevocationList({
    required this.publishedAt,
    required this.serialNumbers,
  });

  final DateTime publishedAt;

  /// Written as in [CertificateDetails.serialNumber], sorted.
  final List<String> serialNumbers;
}

@MappableClass()
class DirectoryEntry with DirectoryEntryMappable {
  const DirectoryEntry({
    required this.name,
    required this.namespace,
    required this.certificate,
    required this.own,
    required this.revocationList,
  });

  final String name;
  final String namespace;
  final CertificateDetails certificate;

  /// Whether this is the company that asked.
  final bool own;

  /// Null if the company has published none.
  final PublishedRevocationList? revocationList;
}

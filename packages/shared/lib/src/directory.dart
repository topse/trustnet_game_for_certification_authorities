import 'package:dart_mappable/dart_mappable.dart';

import 'certificate.dart';

part 'directory.mapper.dart';

/// The public directory (Bildschirme §2.12).
@MappableClass()
class DirectoryView with DirectoryViewMappable {
  const DirectoryView({required this.root, required this.companies});

  final CertificateDetails root;

  /// Sorted by name. The coordinator's own companies are among them and can't be
  /// told apart from the pupils'.
  final List<DirectoryEntry> companies;
}

@MappableClass()
class DirectoryEntry with DirectoryEntryMappable {
  const DirectoryEntry({
    required this.name,
    required this.namespace,
    required this.certificate,
    required this.own,
  });

  final String name;
  final String namespace;
  final CertificateDetails certificate;

  /// Whether this is the company that asked.
  final bool own;
}

/// The naming rules of Spielregeln.md §3.
library;

import 'names.dart';

/// The names a certificate or request speaks for: the DNS names of the
/// alternative name and every common name that looks like a hostname.
List<String> hostNames(DistinguishedName subject, List<String> dnsNames) => [
  ...dnsNames,
  for (final name in subject.commonNames)
    if (name.contains('.') && !name.contains(RegExp(r'\s'))) name,
];

/// Case and a trailing dot make no difference between names.
String normalizedName(String name) {
  final lower = name.toLowerCase();
  return lower.endsWith('.') ? lower.substring(0, lower.length - 1) : lower;
}

/// Whether there is at least one name and every name is [base] or below it.
bool namesLieWithin(List<String> names, String base) {
  final normalizedBase = normalizedName(base);
  return names.isNotEmpty &&
      names.every((name) {
        var plain = normalizedName(name);
        if (plain.startsWith('*.')) plain = plain.substring(2);
        return plain == normalizedBase || plain.endsWith('.$normalizedBase');
      });
}

/// Whether [host] is covered by [name]; `*.x` covers exactly one level below x.
bool nameCovers(String name, String host) {
  final pattern = normalizedName(name);
  final target = normalizedName(host);
  if (!pattern.startsWith('*.')) return pattern == target;
  final dot = target.indexOf('.');
  return dot > 0 && target.substring(dot) == pattern.substring(1);
}

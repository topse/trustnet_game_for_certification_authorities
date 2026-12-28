import 'package:trustnet_shared/trustnet_shared.dart';

import 'refusal.dart';

/// The companies the coordinator runs have their slugs from the start
/// (Spielregeln §2).
const _neighbourSlugs = ['alpentrust', 'hansesign', 'rheincert'];

const _transcriptions = {'ä': 'ae', 'ö': 'oe', 'ü': 'ue', 'ß': 'ss'};

/// Checks what a team entered as its company name (Spielregeln §3) and returns
/// the name as it is used together with its slug.
({String name, String slug}) checkCompanyName(
  String entered, {
  required Iterable<String> takenSlugs,
}) {
  final name = entered.trim();
  if (name.runes.length < 2 || name.runes.length > 24) {
    throw const Refusal(ApiErrorCode.companyNameLength);
  }
  if (name.toLowerCase().startsWith('trustnet')) {
    throw const Refusal(ApiErrorCode.companyNameReserved);
  }
  final slug = name
      .toLowerCase()
      .replaceAllMapped(RegExp('[äöüß]'), (m) => _transcriptions[m[0]]!)
      .replaceAll(RegExp('[^a-z0-9]'), '');
  if (slug.length < 2) throw const Refusal(ApiErrorCode.companyNameUnusable);
  if (_neighbourSlugs.contains(slug) || takenSlugs.contains(slug)) {
    throw const Refusal(ApiErrorCode.companyNameTaken);
  }
  return (name: name, slug: slug);
}

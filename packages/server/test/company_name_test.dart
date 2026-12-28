import 'package:test/test.dart';
import 'package:trustnet_server/domain/game/company_name.dart';
import 'package:trustnet_server/domain/game/refusal.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

void main() {
  // Entered name, accepted name, slug.
  const accepted = [
    ('NordCert', 'NordCert', 'nordcert'),
    ('  Nord Cert  ', 'Nord Cert', 'nordcert'),
    ('Über Öl Ärger', 'Über Öl Ärger', 'ueberoelaerger'),
    ('Maß & Söhne GmbH!', 'Maß & Söhne GmbH!', 'masssoehnegmbh'),
    ('A-1', 'A-1', 'a1'),
    ('Zé Cert', 'Zé Cert', 'zcert'),
    ('Ab', 'Ab', 'ab'),
    ('Ä', null, null),
    ('abcdefghijklmnopqrstuvwx', 'abcdefghijklmnopqrstuvwx', null),
    ('My TrustNet', 'My TrustNet', 'mytrustnet'),
  ];

  for (final (entered, name, slug) in accepted) {
    if (name == null) continue;
    test('"$entered" is accepted', () {
      final result = checkCompanyName(entered, takenSlugs: const []);

      expect(result.name, name);
      expect(result.slug, slug ?? name);
    });
  }

  const refused = {
    '': ApiErrorCode.companyNameLength,
    ' a ': ApiErrorCode.companyNameLength,
    'Ä': ApiErrorCode.companyNameLength,
    'abcdefghijklmnopqrstuvwxy': ApiErrorCode.companyNameLength,
    'TrustNet': ApiErrorCode.companyNameReserved,
    '  trustNET Fake': ApiErrorCode.companyNameReserved,
    '!!': ApiErrorCode.companyNameUnusable,
    'x ?': ApiErrorCode.companyNameUnusable,
    'Alpen Trust': ApiErrorCode.companyNameTaken,
    'HanseSign': ApiErrorCode.companyNameTaken,
    'rhein-cert': ApiErrorCode.companyNameTaken,
    'Nord-Cert': ApiErrorCode.companyNameTaken,
  };

  for (final MapEntry(key: entered, value: code) in refused.entries) {
    test('"$entered" is refused with ${code.name}', () {
      expect(
        () => checkCompanyName(entered, takenSlugs: const ['nordcert']),
        throwsA(isA<Refusal>().having((r) => r.code, 'code', code)),
      );
    });
  }
}

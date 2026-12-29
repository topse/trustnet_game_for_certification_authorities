import 'package:flutter_test/flutter_test.dart';
import 'package:trustnet_client/certificate/certificate_names.dart';

import '../support/fake_server.dart';

void main() {
  test('the common name ends where the next attribute begins', () {
    const names = {
      'CN=NordCert CA, O=NordCert': 'NordCert CA',
      'CN=Meier, Sohn CA': 'Meier, Sohn CA',
      'CN=Max, emailAddress=max@example.org': 'Max',
      'CN=Max, 2.5.4.5=42, O=NordCert': 'Max',
      'O=NordCert, CN=Max': 'Max',
      'O=NordCert': 'O=NordCert',
    };
    for (final MapEntry(key: name, value: common) in names.entries) {
      expect(commonName(name), common, reason: name);
    }
  });

  test('a file name keeps umlauts readable', () {
    expect(
      certificateFileName(certificate('Ärzte Öl Süß CA')),
      'Aerzte-Oel-Suess-CA.crt',
    );
  });
}

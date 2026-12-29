import 'package:test/test.dart';
import 'package:trustnet_server/domain/pki/pki.dart';

import 'support.dart';

/// A certificate made by hand in XCA 2.9.0 with the template TLS_server, signed
/// by a company CA that TrustNet had issued.
void main() {
  final root = readCertificate(fixture('xca_root.crt'));
  final ca = readCertificate(fixture('xca_company_ca.crt'));
  final leaf = readCertificate(fixture('xca_tls_server.crt'));
  const host = 'firmato.trustnet.game';

  List<Defect> check({required Purpose purpose, String targetHost = host}) =>
      checkCertificate(
        cert: leaf,
        presentedChain: [ca],
        directory: DirectorySnapshot(
          root: root,
          companies: [DirectoryCompany(caCertificate: ca, namespace: host)],
        ),
        purpose: purpose,
        now: now,
        targetHost: targetHost,
      );

  test('is read with what the template set', () {
    expect('${leaf.issuer}', 'CN=Firma To CA, O=Firma To');
    expect(leaf.extensions.basicConstraints!.isCa, isFalse);
    expect(leaf.extensions.extendedKeyUsage, {ExtendedKeyUsage.serverAuth});
    // The template copies the CN into the SAN.
    expect(leaf.extensions.dnsNames, [host]);
  });

  test('passes the checklist for its purpose and name only', () {
    expect(check(purpose: Purpose.tlsServer), isEmpty);
    expect(check(purpose: Purpose.tlsClient), [Defect.purpose]);
    expect(
      check(purpose: Purpose.tlsServer, targetHost: 'nordcert.trustnet.game'),
      [Defect.targetName],
    );
  });
}

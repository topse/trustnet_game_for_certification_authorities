import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:trustnet_server/domain/pki/pki.dart';
import 'package:trustnet_server/domain/pki/src/signed.dart' show signDer;

import 'support.dart';

const _caUsage = {KeyUsage.keyCertSign, KeyUsage.crlSign};
final _rootName = DistinguishedName.of(commonName: 'Übungs-Root NordCert');
final _caName = DistinguishedName.of(commonName: 'Übungs-CA NordCert');

/// The files a team makes in XCA for the steps 0.2 to 0.7. The parameters are
/// what it can get wrong.
class PracticeChain {
  PracticeChain(this.now);

  final DateTime now;

  DateTime get _yesterday => now.subtract(const Duration(days: 1));

  PublicKey publicKey([String key = 'root']) => fixtureKey(key).publicKey;

  Certificate root({
    String key = 'root',
    String? signingKey,
    bool isCa = true,
    int? pathLength,
    Set<KeyUsage>? keyUsage = _caUsage,
    DateTime? notAfter,
    int serialSeed = 1,
  }) => buildCertificate(
    subject: _rootName,
    publicKey: fixtureKey(key).publicKey,
    issuer: _rootName,
    signingKey: fixtureKey(signingKey ?? key),
    notBefore: _yesterday,
    notAfter: notAfter ?? now.add(const Duration(days: 3650)),
    random: Random(serialSeed),
    extensions: CertificateExtensions(
      basicConstraints: BasicConstraints(isCa: isCa, pathLength: pathLength),
      keyUsage: keyUsage,
    ),
  );

  Csr request({String key = 'ca'}) =>
      buildCsr(subject: _caName, key: fixtureKey(key));

  Certificate subCa({
    String key = 'ca',
    PublicKey? publicKey,
    String signingKey = 'root',
    bool isCa = true,
    Set<KeyUsage>? keyUsage = _caUsage,
    DateTime? notAfter,
    int serialSeed = 2,
  }) => buildCertificate(
    subject: _caName,
    publicKey: publicKey ?? fixtureKey(key).publicKey,
    issuer: _rootName,
    signingKey: fixtureKey(signingKey),
    notBefore: _yesterday,
    notAfter: notAfter ?? now.add(const Duration(days: 730)),
    random: Random(serialSeed),
    extensions: CertificateExtensions(
      basicConstraints: BasicConstraints(isCa: isCa),
      keyUsage: keyUsage,
    ),
  );

  Certificate server({
    String name = 'www.kunde-mueller.de',
    List<String> dnsNames = const [],
    String key = 'customer',
    PublicKey? publicKey,
    String signingKey = 'ca',
    DistinguishedName? issuer,
    bool isCa = false,
    Set<KeyUsage>? keyUsage = const {
      KeyUsage.digitalSignature,
      KeyUsage.keyEncipherment,
    },
    ExtendedKeyUsage usage = ExtendedKeyUsage.serverAuth,
    DateTime? notAfter,
    int serialSeed = 3,
  }) => buildCertificate(
    subject: DistinguishedName.of(commonName: name),
    publicKey: publicKey ?? fixtureKey(key).publicKey,
    issuer: issuer ?? _caName,
    signingKey: fixtureKey(signingKey),
    notBefore: _yesterday,
    notAfter: notAfter ?? now.add(const Duration(days: 365)),
    random: Random(serialSeed),
    extensions: CertificateExtensions(
      dnsNames: dnsNames,
      basicConstraints: BasicConstraints(isCa: isCa),
      keyUsage: keyUsage,
      extendedKeyUsage: {usage},
    ),
  );

  /// One for a name with an umlaut that XCA has copied into the alternative
  /// name, in UTF-8.
  Certificate serverWithUmlaut() {
    const placeholder = 'www.mXXller.de';
    final content = Uint8List.fromList(
      server(name: 'www.müller.de', dnsNames: [placeholder]).signedBytes,
    );
    final name = ascii.encode(placeholder);
    final at = Iterable<int>.generate(
      content.length - name.length,
    ).firstWhere((i) => sameBytes(content.sublist(i, i + name.length), name));
    content.setAll(at, utf8.encode('www.müller.de'));
    return readCertificate(signDer(content, fixtureKey('ca')));
  }

  /// Signed by the Root itself, not by the sub-CA.
  Certificate serverOfRoot() => server(signingKey: 'root', issuer: _rootName);

  Crl list(
    Iterable<Certificate> revoked, {
    String signingKey = 'ca',
    DateTime? nextUpdate,
  }) => buildCrl(
    issuer: _caName,
    signingKey: fixtureKey(signingKey),
    revoked: {for (final c in revoked) c.serialNumber: now},
    thisUpdate: now,
    nextUpdate: nextUpdate ?? now.add(const Duration(days: 30)),
  );
}

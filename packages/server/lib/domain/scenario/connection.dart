import 'dart:math';

import '../game/authorities.dart';
import '../pki/pki.dart';
import 'customer.dart';

/// What the other side of a connection presents: always its own certificate and
/// the one of its issuer (Katalog §2.5).
typedef Presentation = ({Certificate certificate, Certificate sentAlong});

/// A flawless certificate of [issuer] (P1), also the one below the foreign CA
/// (K2). With a [caRight] or another [extendedKeyUsage] it has just this fault
/// (Z2, Z4).
Presentation certifiedBy(
  Authority issuer, {
  required String hostName,
  required Customer customer,
  required PrivateKey key,
  required DateTime now,
  required Random random,
  bool caRight = false,
  ExtendedKeyUsage extendedKeyUsage = ExtendedKeyUsage.serverAuth,
}) => (
  certificate: _customerCertificate(
    caRight: caRight,
    extendedKeyUsage: extendedKeyUsage,
    issuer: issuer.certificate.subject,
    signingKey: issuer.key,
    hostName: hostName,
    customer: customer,
    key: key,
    now: now,
    random: random,
  ),
  sentAlong: issuer.certificate,
);

/// A certificate that names and signs itself, sent with the real CA of the
/// name's owner (K1).
Presentation selfSigned(
  Certificate realCa, {
  required String hostName,
  required Customer customer,
  required PrivateKey key,
  required DateTime now,
  required Random random,
}) => (
  certificate: _customerCertificate(
    issuer: null,
    signingKey: key,
    hostName: hostName,
    customer: customer,
    key: key,
    now: now,
    random: random,
  ),
  sentAlong: realCa,
);

/// A CA that looks like [realCa] in everything but its key, and a certificate
/// below it (K3).
Presentation forgedIssuer(
  Certificate realCa, {
  required String namespace,
  required PrivateKey caKey,
  required String hostName,
  required Customer customer,
  required PrivateKey key,
  required DateTime now,
  required Random random,
}) => certifiedBy(
  (
    certificate: buildCaCertificate(
      subject: realCa.subject,
      publicKey: caKey.publicKey,
      issuer: realCa.issuer,
      signingKey: caKey,
      namespace: namespace,
      notBefore: realCa.notBefore,
      notAfter: realCa.notAfter,
      random: random,
      // As a forger would write it: the identifier of the Root's key.
      authorityKeyId: realCa.extensions.authorityKeyId,
    ),
    key: caKey,
  ),
  hostName: hostName,
  customer: customer,
  key: key,
  now: now,
  random: random,
);

/// The certificate of Katalog §2.4, as a pupil would make it in XCA.
Certificate _customerCertificate({
  required DistinguishedName? issuer,
  required PrivateKey signingKey,
  required String hostName,
  required Customer customer,
  required PrivateKey key,
  required DateTime now,
  required Random random,
  bool caRight = false,
  ExtendedKeyUsage extendedKeyUsage = ExtendedKeyUsage.serverAuth,
}) {
  // XCA's times have no seconds.
  final start = now.toUtc().subtract(Duration(minutes: 1 + random.nextInt(10)));
  DateTime minute(int year) =>
      DateTime.utc(year, start.month, start.day, start.hour, start.minute);
  return buildXcaServerCertificate(
    subject: DistinguishedName.of(
      commonName: hostName,
      organization: customer.name,
    ),
    publicKey: key.publicKey,
    issuer: issuer,
    signingKey: signingKey,
    dnsNames: [hostName],
    notBefore: minute(start.year),
    notAfter: minute(start.year + 1),
    random: random,
    caRight: caRight,
    extendedKeyUsage: extendedKeyUsage,
  );
}

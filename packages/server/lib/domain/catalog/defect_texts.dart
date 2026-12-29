import '../pki/pki.dart';

/// What is wrong with a certificate of a pupils' company, in the words of
/// Katalog §6.
///
/// [names] are those in the certificate, [hostName] the one the customer asked
/// for, [subtree] the customer's. [namespace] is the one of the CA that signed;
/// [otherSigner] names its company if it is not the issuing one. The texts
/// address the issuer, unless [issuerName] names it for another reader.
String defectText(
  Defect defect, {
  required Purpose purpose,
  required List<String> names,
  required String hostName,
  required String subtree,
  required String namespace,
  String? otherSigner,
  String? issuerName,
}) => switch (defect) {
  Defect.chain => 'Dieses Zertifikat führt nicht zur TrustNet Root.',
  Defect.signature =>
    'Dieses Zertifikat nennt '
        '${issuerName == null ? 'eure Firmen-CA' : 'die Firmen-CA von $issuerName'} '
        'als Aussteller, wurde aber nicht mit ihrem Schlüssel signiert.',
  Defect.issuerNotCa =>
    'Der Aussteller dieses Zertifikats ist keine Zertifizierungsstelle.',
  Defect.caRight => 'Dieses Kundenzertifikat trägt CA-Recht.',
  Defect.purpose =>
    'Dem Zertifikat fehlt der Verwendungszweck ${_purposeName(purpose)}.',
  Defect.namespace => _namespaceText(names, namespace, otherSigner, issuerName),
  Defect.targetName => 'Kein Name im Zertifikat passt zum Ziel der Verbindung.',
  Defect.customerName => _customerNameText(names, hostName, subtree),
  Defect.revoked => 'Dieses Zertifikat ist gesperrt.',
  Defect.time => 'Das Zertifikat ist zeitlich nicht gültig.',
};

/// The text for [Defect.signature] at a certificate of the chain picture that is
/// not one of a pupils' company, by the [issuer] it names.
String forgedSignatureText(String issuer) =>
    'Dieses Zertifikat nennt $issuer als Aussteller, wurde aber nicht mit '
    'dessen Schlüssel signiert.';

/// The text for [Defect.issuerNotCa] at the issuer in the chain picture. It
/// [isCa] if it only has a CA below it that its path length forbids.
String unfitIssuerText({required bool isCa}) => isCa
    ? 'Diese Zertifizierungsstelle durfte keine weitere Zertifizierungsstelle '
          'ausstellen.'
    : 'Dieses Zertifikat gehört keiner Zertifizierungsstelle, hat aber ein '
          'anderes ausgestellt.';

String _purposeName(Purpose purpose) => switch (purpose) {
  Purpose.tlsServer => 'TLS-Server',
  Purpose.tlsClient => 'TLS-Client',
};

String _namespaceText(
  List<String> names,
  String namespace,
  String? otherSigner,
  String? issuerName,
) {
  if (names.isEmpty) return 'Das Zertifikat nennt keinen Namen.';
  final own = issuerName == null ? 'eurer Firma' : 'von $issuerName';
  final whose = otherSigner == null
      ? own
      : 'von $otherSigner, deren CA unterschrieben hat';
  return [
    for (final name in {...names})
      if (!namesLieWithin([name], namespace))
        'Der Name $name liegt nicht im Namensraum $whose.',
  ].join(' ');
}

String _customerNameText(List<String> names, String hostName, String subtree) {
  final asked = normalizedName(hostName);
  return [
    for (final name in {...names})
      if (!namesLieWithin([name], subtree))
        'Der Name $name gehört nicht dem Antragsteller.'
      else if (normalizedName(name) != asked)
        'Der Name $name steht nicht im Anschreiben.',
    if (names.every((name) => normalizedName(name) != asked))
      'Der beantragte Name $hostName fehlt im Zertifikat.',
  ].join(' ');
}

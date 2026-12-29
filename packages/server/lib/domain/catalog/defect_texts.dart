import '../pki/pki.dart';

/// What is wrong with a certificate of a pupils' company, in the words of
/// Katalog §6.
///
/// [names] are those in the certificate, [hostName] the one the customer asked
/// for, [subtree] the customer's. [namespace] is the one of the CA that signed;
/// [otherSigner] names its company if it is not the issuing one.
String defectText(
  Defect defect, {
  required Purpose purpose,
  required List<String> names,
  required String hostName,
  required String subtree,
  required String namespace,
  String? otherSigner,
}) => switch (defect) {
  Defect.chain => 'Dieses Zertifikat führt nicht zur TrustNet Root.',
  Defect.signature =>
    'Dieses Zertifikat nennt eure Firmen-CA als Aussteller, wurde aber nicht '
        'mit ihrem Schlüssel signiert.',
  Defect.issuerNotCa =>
    'Der Aussteller dieses Zertifikats ist keine Zertifizierungsstelle.',
  Defect.caRight => 'Dieses Kundenzertifikat trägt CA-Recht.',
  Defect.purpose =>
    'Dem Zertifikat fehlt der Verwendungszweck ${_purposeName(purpose)}.',
  Defect.namespace => _namespaceText(names, namespace, otherSigner),
  Defect.targetName => 'Kein Name im Zertifikat passt zum Ziel der Verbindung.',
  Defect.customerName => _customerNameText(names, hostName, subtree),
  Defect.revoked => 'Dieses Zertifikat ist gesperrt.',
  Defect.time => 'Das Zertifikat ist zeitlich nicht gültig.',
};

String _purposeName(Purpose purpose) => switch (purpose) {
  Purpose.tlsServer => 'TLS-Server',
  Purpose.tlsClient => 'TLS-Client',
};

String _namespaceText(
  List<String> names,
  String namespace,
  String? otherSigner,
) {
  if (names.isEmpty) return 'Das Zertifikat nennt keinen Namen.';
  final whose = otherSigner == null
      ? 'eurer Firma'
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

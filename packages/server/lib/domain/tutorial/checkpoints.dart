import 'package:trustnet_shared/trustnet_shared.dart'
    show TutorialFault, TutorialNote;

import '../pki/pki.dart';

/// The checks of the files the steps of the tutorial ask for (Tutorial.md). They
/// all throw a [CheckpointFault] with everything that is wrong.
class CheckpointFault implements Exception {
  const CheckpointFault(this.faults);

  final List<TutorialFault> faults;
}

/// P1.
PublicKey checkPublicKey(List<int> file) {
  final key = _read(file, readPublicKey, TutorialFault.notAPublicKey);
  _require([if (!key.canVerify) TutorialFault.keyNotRsa]);
  return key;
}

/// P2.
Certificate checkPracticeRoot(List<int> file, {required DateTime now}) {
  final root = _read(file, readCertificate, TutorialFault.notACertificate);
  _require([
    if (!root.publicKey.canVerify)
      TutorialFault.keyNotRsa
    else if (!_isSignedBy(root, root))
      TutorialFault.notSelfSigned,
    ..._faultsOfCa(root, now),
  ]);
  return root;
}

/// P3.
Csr checkSubCaRequest(List<int> file) {
  final request = _read(file, readCsr, TutorialFault.notACsr);
  _require([
    if (!request.publicKey.canVerify)
      TutorialFault.keyNotRsa
    else if (!verifySignature(request, request.publicKey))
      TutorialFault.requestSignatureInvalid,
  ]);
  return request;
}

/// P4, made from the [request] of the company and below its [root].
Certificate checkSubCa(
  List<int> file, {
  required Certificate root,
  required Csr request,
  required DateTime now,
}) {
  final ca = _read(file, readCertificate, TutorialFault.notACertificate);
  if (ca.subject == root.subject && ca.publicKey == root.publicKey) {
    throw const CheckpointFault([TutorialFault.sameAsRoot]);
  }
  final signedByRoot = _isSignedBy(ca, root);
  _require([
    if (!ca.publicKey.canVerify)
      TutorialFault.keyNotRsa
    else if (ca.publicKey != request.publicKey)
      TutorialFault.notFromRequest,
    if (!signedByRoot) TutorialFault.wrongIssuer,
    if (signedByRoot && root.extensions.basicConstraints?.pathLength == 0)
      TutorialFault.pathLengthExceeded,
    ..._faultsOfCa(ca, now),
  ]);
  return ca;
}

/// P5, below the [ca] of the company. The host name is the team's choice, so
/// no name space is asked for.
({Certificate certificate, List<TutorialNote> notes}) checkServerCertificate(
  List<int> file, {
  required Certificate root,
  required Certificate ca,
  required DateTime now,
}) {
  final certificate = _read(
    file,
    readCertificate,
    TutorialFault.notACertificate,
  );
  final defects = checkCertificate(
    cert: certificate,
    presentedChain: [ca],
    directory: DirectorySnapshot(root: root, companies: const []),
    purpose: Purpose.tlsServer,
    now: now,
  );
  final keyUsage = certificate.extensions.keyUsage;
  final usageFits =
      keyUsage == null ||
      keyUsage.contains(KeyUsage.digitalSignature) ||
      keyUsage.contains(KeyUsage.keyEncipherment);
  _require([
    if (!certificate.publicKey.canVerify) TutorialFault.keyNotRsa,
    // The checklist would also accept one signed by the Root itself.
    if (!_isSignedBy(certificate, ca)) TutorialFault.wrongIssuer,
    if (defects.contains(Defect.caRight)) TutorialFault.isCa,
    if (defects.contains(Defect.purpose) || !usageFits)
      TutorialFault.wrongPurpose,
    if (defects.contains(Defect.time)) TutorialFault.outsideValidity,
  ]);
  return (certificate: certificate, notes: _notesOn(certificate));
}

/// P6: a list of the [ca] with the [serverCertificate] on it.
Crl checkRevocationList(
  List<int> file, {
  required Certificate ca,
  required Certificate serverCertificate,
  required DateTime now,
}) {
  final list = _read(file, readCrl, TutorialFault.notARevocationList);
  _require([
    if (list.issuer != ca.subject || !verifySignature(list, ca.publicKey))
      TutorialFault.wrongIssuer,
    if (!list.isRevoked(serverCertificate.serialNumber))
      TutorialFault.serverCertificateNotListed,
    if (!withinValidity(now, from: list.thisUpdate, until: list.nextUpdate))
      TutorialFault.outsideValidity,
  ]);
  return list;
}

T _read<T>(
  List<int> file,
  T Function(List<int>) read,
  TutorialFault otherwise,
) {
  try {
    return read(file);
  } on PkiException {
    throw CheckpointFault([otherwise]);
  }
}

void _require(List<TutorialFault> faults) {
  if (faults.isNotEmpty) throw CheckpointFault(faults);
}

bool _isSignedBy(Certificate certificate, Certificate issuer) =>
    certificate.issuer == issuer.subject &&
    verifySignature(certificate, issuer.publicKey);

List<TutorialFault> _faultsOfCa(Certificate certificate, DateTime now) {
  final extensions = certificate.extensions;
  return [
    if (!(extensions.basicConstraints?.isCa ?? false)) TutorialFault.notACa,
    if (!(extensions.keyUsage?.contains(KeyUsage.keyCertSign) ?? false))
      TutorialFault.certificateSigningMissing,
    if (!withinValidity(
      now,
      from: certificate.notBefore,
      until: certificate.notAfter,
    ))
      TutorialFault.outsideValidity,
  ];
}

bool _isAscii(String name) => name.codeUnits.every((unit) => unit < 0x80);

List<TutorialNote> _notesOn(Certificate certificate) {
  final subject = certificate.subject;
  final commonNames = subject.commonNames.map(normalizedName).toSet();
  final dnsNames = certificate.extensions.dnsNames.map(normalizedName).toSet();
  return [
    if (hostNames(subject, const []).isEmpty)
      TutorialNote.commonNameIsNoHostName,
    // XCA copies such a name in another encoding, so it would look like a
    // further one.
    if (commonNames.every(_isAscii) &&
        dnsNames.difference(commonNames).isNotEmpty)
      TutorialNote.hasFurtherName,
  ];
}

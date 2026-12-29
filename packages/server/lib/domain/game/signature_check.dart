import 'dart:typed_data';

import 'package:trustnet_shared/trustnet_shared.dart'
    show ApiErrorCode, KeyOrigin;

import '../pki/pki.dart';
import 'gate.dart';
import 'hex.dart';
import 'refusal.dart';

/// The certificate with this [fingerprint], written as [hexWithColons] does.
Certificate certificateWith(
  String fingerprint, {
  required Iterable<Certificate> among,
}) => among.firstWhere(
  (certificate) => hexWithColons(certificate.fingerprint) == fingerprint,
  orElse: () => throw const Refusal(ApiErrorCode.invalidRequest),
);

/// Checks the signature of the [certificate] of a [connection] with the key of
/// another one; both are given by fingerprints written as [hexWithColons] does.
/// A [completed] check is kept with the case.
({Uint8List signature, SignatureSteps steps}) checkConnectionSignature(
  ConnectionCase connection, {
  required String certificate,
  required KeyOrigin keyOrigin,
  required String keyCertificate,
  required DirectorySnapshot directory,
  required bool completed,
}) {
  final checked = certificateWith(certificate, among: connection.chain);
  final keyCert = certificateWith(
    keyCertificate,
    among: switch (keyOrigin) {
      KeyOrigin.directory => [
        directory.root,
        for (final company in directory.companies) company.caCertificate,
      ],
      KeyOrigin.sentAlong => connection.chain.where((c) => c != checked),
      KeyOrigin.itself => [checked],
    },
  );
  final steps = signatureSteps(checked, keyCert);
  if (completed) {
    connection.addCheck((
      certificate: checked,
      keyOrigin: keyOrigin,
      keyCertificate: keyCert,
      matches: steps.matches,
    ));
  }
  return (signature: checked.signature, steps: steps);
}

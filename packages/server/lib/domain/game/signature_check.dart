import 'dart:typed_data';

import 'package:trustnet_shared/trustnet_shared.dart'
    show ApiErrorCode, KeyOrigin;

import '../pki/pki.dart';
import 'gate.dart';
import 'hex.dart';
import 'refusal.dart';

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
  Certificate find(Iterable<Certificate> among, String fingerprint) =>
      among.firstWhere(
        (c) => hexWithColons(c.fingerprint) == fingerprint,
        orElse: () => throw const Refusal(ApiErrorCode.invalidRequest),
      );
  final checked = find(connection.chain, certificate);
  final keyCert = find(switch (keyOrigin) {
    KeyOrigin.directory => [
      directory.root,
      for (final company in directory.companies) company.caCertificate,
    ],
    KeyOrigin.sentAlong => connection.chain.where((c) => c != checked),
    KeyOrigin.itself => [checked],
  }, keyCertificate);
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

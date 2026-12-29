import 'dart:typed_data';

import 'package:trustnet_shared/trustnet_shared.dart' as shared;

import '../domain/game/hex.dart';
import '../domain/pki/pki.dart';

/// The values of a signature check in the form the workbench shows them.
shared.SignatureSteps signatureStepsView(
  Uint8List signature,
  SignatureSteps steps,
) {
  final opened = steps.digestFromSignature;
  return shared.SignatureSteps(
    available: steps.stepsAvailable,
    signature: hex(signature),
    digestOfContent: hex(steps.digestOfContent),
    digestFromSignature: opened == null ? null : hex(opened),
    rawOpened: hex(steps.rawOpened),
    matches: steps.matches,
  );
}

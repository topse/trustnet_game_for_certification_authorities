import 'package:trustnet_shared/trustnet_shared.dart' show Station;

import '../catalog/station_texts.dart';
import '../game/authorities.dart';
import '../pki/pki.dart';
import 'tutorial_progress.dart';

/// The certificates a station works with.
class StationChain {
  const StationChain._({
    required this.root,
    required this.ca,
    required this.server,
    required this.texts,
  });

  /// The company's own if it has passed the steps they come from and they can
  /// be used, else the [sample].
  factory StationChain.of(
    TutorialProgress progress,
    Station station, {
    required SampleChain sample,
  }) {
    final root = progress.practiceRoot;
    final ca = progress.subCa;
    final server = progress.serverCertificate;
    final needsServer = station == Station.verify;
    final SampleReason reason;
    if (root == null || ca == null || needsServer && server == null) {
      reason = SampleReason.certificateMissing;
    } else {
      final own = [root, ca, if (needsServer) server!];
      // Station A shows no signature but that of the CA.
      final signatures = needsServer ? own : [ca];
      if (!signatures.every(_showsSingleSteps)) {
        reason = SampleReason.noSingleSteps;
      } else if ({for (final c in own) c.publicKey}.length < own.length) {
        // The key of a wrong answer would open the signature.
        reason = SampleReason.sharedKey;
      } else {
        return StationChain._(
          root: root,
          ca: ca,
          server: server,
          texts: const StationTexts(sampleReason: null),
        );
      }
    }
    return StationChain._(
      root: sample.root.certificate,
      ca: sample.ca.certificate,
      server: sample.server.certificate,
      texts: StationTexts(sampleReason: reason),
    );
  }

  final Certificate root;
  final Certificate ca;

  /// Never null for [Station.verify].
  final Certificate? server;
  final StationTexts texts;
}

/// Spielregeln §13.2: only SHA-256 with RSA. The steps accept no other keys
/// than RSA.
bool _showsSingleSteps(Certificate certificate) =>
    certificate.signatureAlgorithm == SignatureAlgorithm.sha256Rsa;

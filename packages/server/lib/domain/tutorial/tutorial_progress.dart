import 'package:trustnet_shared/trustnet_shared.dart'
    show Station, TutorialStep;

import '../pki/pki.dart';
import 'station_run.dart';

/// How far one company has got in the tutorial. The onboarding is not kept
/// here; it follows from the company.
class TutorialProgress {
  bool databaseConfirmed = false;
  PublicKey? publicKey;
  Certificate? practiceRoot;
  Csr? subCaRequest;
  Certificate? subCa;
  Certificate? serverCertificate;
  Crl? revocationList;

  final Map<Station, StationProgress> _stations = {
    for (final station in Station.values) station: StationProgress(),
  };

  StationProgress at(Station station) => _stations[station]!;

  bool hasPassed(TutorialStep step) => switch (step) {
    TutorialStep.database => databaseConfirmed,
    TutorialStep.keyPair => publicKey != null,
    TutorialStep.practiceRoot => practiceRoot != null,
    TutorialStep.subCaRequest => subCaRequest != null,
    TutorialStep.subCa => subCa != null,
    TutorialStep.serverCertificate => serverCertificate != null,
    TutorialStep.revocation => revocationList != null,
    TutorialStep.onboarding => false,
  };

  /// Opens all steps after this [step] again: what was handed in there was
  /// built on something else.
  void reopenAfter(TutorialStep step) {
    bool later(TutorialStep other) => other.index > step.index;
    if (later(TutorialStep.keyPair)) publicKey = null;
    if (later(TutorialStep.practiceRoot)) practiceRoot = null;
    if (later(TutorialStep.subCaRequest)) subCaRequest = null;
    if (later(TutorialStep.subCa)) subCa = null;
    if (later(TutorialStep.serverCertificate)) serverCertificate = null;
    if (later(TutorialStep.revocation)) revocationList = null;
  }
}

/// What a company has done at one station.
class StationProgress {
  bool completed = false;

  /// Whether a wrong answer was ever given, also in a run broken off.
  bool missed = false;

  /// The one under way or finished last.
  StationRun? run;

  /// Set when the [run] that finished was the first to do so.
  int? pointsEarned;
}

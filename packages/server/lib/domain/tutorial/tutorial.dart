import 'dart:math';

import 'package:clock/clock.dart';
import 'package:trustnet_shared/trustnet_shared.dart'
    show
        ApiErrorCode,
        Station,
        StationAction,
        TutorialFault,
        TutorialNote,
        TutorialStep;

import '../game/authorities.dart';
import '../game/company.dart';
import '../game/refusal.dart';
import '../pki/pki.dart';
import 'checkpoints.dart';
import 'station_chain.dart';
import 'station_run.dart';

/// What is said about a file: accepted if there are no faults.
typedef Checked = ({List<TutorialFault> faults, List<TutorialNote> notes});

/// The steps and workbench stations of the tutorial. Whether it is open now is
/// up to the caller.
class Tutorial {
  Tutorial({
    required this.clock,
    required this.random,
    required this.sampleChain,
    required this.pointsWithoutMiss,
    required this.onPointsEarned,
  });

  final Clock clock;
  final Random random;
  final SampleChain sampleChain;
  final int pointsWithoutMiss;
  final void Function(Company company, int points) onPointsEarned;

  /// In their order.
  List<TutorialStep> passedSteps(Company company) => [
    for (final step in TutorialStep.values)
      if (_hasPassed(company, step)) step,
  ];

  /// Steps and stations together.
  int passedCount(Company company) =>
      passedSteps(company).length +
      Station.values.where((s) => company.tutorial.at(s).completed).length;

  /// The first step not passed; null once all are.
  TutorialStep? nextStep(Company company) => TutorialStep.values
      .where((step) => !_hasPassed(company, step))
      .firstOrNull;

  bool _hasPassed(Company company, TutorialStep step) =>
      step == TutorialStep.onboarding
      ? company.operational
      : company.tutorial.hasPassed(step);

  /// Checks what the [company] hands in for the [step]; the [file] is null for
  /// [TutorialStep.database]. A private key has to be looked for before.
  Checked submit(Company company, TutorialStep step, List<int>? file) {
    final progress = company.tutorial;
    final before = TutorialStep.values.take(step.index);
    if (step == TutorialStep.onboarding || !before.every(progress.hasPassed)) {
      throw const Refusal(ApiErrorCode.actionNotPossible);
    }
    if ((file == null) != (step == TutorialStep.database)) {
      throw const Refusal(ApiErrorCode.invalidRequest);
    }
    if (file == null) {
      progress.databaseConfirmed = true;
      return (faults: const [], notes: const []);
    }
    try {
      return (faults: const [], notes: _accept(company, step, file));
    } on CheckpointFault catch (fault) {
      return (faults: fault.faults, notes: const []);
    }
  }

  List<TutorialNote> _accept(
    Company company,
    TutorialStep step,
    List<int> file,
  ) {
    final progress = company.tutorial;
    final now = clock.now();

    /// Keeps a new file. The same once more leaves everything as it is.
    void keep(bool same, void Function() store) {
      if (same) return;
      store();
      progress.reopenAfter(step);
    }

    bool sameObject(SignedObject? kept, SignedObject handedIn) =>
        kept != null && sameBytes(kept.encoded, handedIn.encoded);

    switch (step) {
      case TutorialStep.keyPair:
        final key = checkPublicKey(file);
        keep(progress.publicKey == key, () => progress.publicKey = key);
      case TutorialStep.practiceRoot:
        final root = checkPracticeRoot(file, now: now);
        keep(
          sameObject(progress.practiceRoot, root),
          () => progress.practiceRoot = root,
        );
      case TutorialStep.subCaRequest:
        final request = checkSubCaRequest(file);
        keep(
          sameObject(progress.subCaRequest, request),
          () => progress.subCaRequest = request,
        );
      case TutorialStep.subCa:
        final ca = checkSubCa(
          file,
          root: progress.practiceRoot!,
          request: progress.subCaRequest!,
          now: now,
        );
        keep(sameObject(progress.subCa, ca), () => progress.subCa = ca);
      case TutorialStep.serverCertificate:
        final (:certificate, :notes) = checkServerCertificate(
          file,
          root: progress.practiceRoot!,
          ca: progress.subCa!,
          now: now,
        );
        keep(
          sameObject(progress.serverCertificate, certificate),
          () => progress.serverCertificate = certificate,
        );
        return notes;
      case TutorialStep.revocation:
        progress.revocationList = checkRevocationList(
          file,
          ca: progress.subCa!,
          serverCertificate: progress.serverCertificate!,
          now: now,
        );
      case TutorialStep.database || TutorialStep.onboarding:
        throw ArgumentError.value(step, 'step', 'has no file');
    }
    return const [];
  }

  /// A click at the [station], meant for the state at this [stage].
  void act(
    Company company,
    Station station,
    StationAction action, {
    required int stage,
  }) {
    final progress = company.tutorial.at(station);
    final run = progress.run;
    if (action == StationAction.start) {
      progress
        ..run = StationRun(
          station,
          chain: StationChain.of(
            company.tutorial,
            station,
            sample: sampleChain,
          ),
          // So that a click meant for the run before doesn't hit this one.
          firstStage: run == null ? 0 : run.stage + 1,
          random: random,
        )
        ..pointsEarned = null;
      return;
    }
    if (run == null) throw const Refusal(ApiErrorCode.actionNotPossible);
    run.act(action, stage: stage);
    if (!run.finished || progress.completed) return;
    progress.completed = true;
    final points = progress.missed ? 0 : pointsWithoutMiss;
    progress.pointsEarned = points;
    if (points != 0) onPointsEarned(company, points);
  }

  /// The answer at this [position] to the question of the [station].
  void answer(
    Company company,
    Station station,
    int position, {
    required int stage,
  }) {
    final progress = company.tutorial.at(station);
    final run = progress.run;
    if (run == null) throw const Refusal(ApiErrorCode.actionNotPossible);
    if (!run.answer(position, stage: stage)) progress.missed = true;
  }
}

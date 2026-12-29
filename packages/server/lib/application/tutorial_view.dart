import 'package:trustnet_shared/trustnet_shared.dart' as shared;

import '../domain/game/game.dart';
import '../domain/tutorial/station_run.dart';
import '../domain/tutorial/tutorial_progress.dart';
import 'certificate_details.dart';

/// The tutorial of the [company], or null while it is closed.
shared.TutorialView? tutorialView(Game game, Company company) =>
    game.tutorialOpen
    ? shared.TutorialView(
        passed: game.tutorial.passedSteps(company),
        stations: [
          for (final station in shared.Station.values)
            _station(station, company.tutorial.at(station)),
        ],
      )
    : null;

shared.StationView _station(shared.Station station, StationProgress progress) =>
    shared.StationView(
      station: station,
      completed: progress.completed,
      run: switch (progress.run) {
        null => null,
        final run => _run(run, progress.pointsEarned),
      },
    );

/// Which answer is right and what the others lack is only in it once the
/// company has chosen them.
shared.StationRun _run(StationRun run, int? pointsEarned) {
  final digest = run.digestOfContent;
  return shared.StationRun(
    stage: run.stage,
    step: run.stepNumber,
    stepCount: run.stepCount,
    introduction: run.introduction,
    certificate: certificateDetails(run.certificate),
    signatureShown: run.signatureShown,
    tampered: run.tampered,
    possibleActions: run.possibleActions,
    finished: run.finished,
    instruction: run.instruction,
    remark: run.remark,
    choice: switch (run.question) {
      null => null,
      final question => shared.StationChoice(
        question: question.text,
        answers: question.answers,
        right: question.right,
        miss: switch (question.miss) {
          null => null,
          (:final answer, :final explanation) => shared.StationMiss(
            answer: answer,
            explanation: explanation,
          ),
        },
      ),
    },
    contentOrigin: run.showsContentOrigin,
    signature: run.signatureShown ? hex(run.certificate.signature) : null,
    lock: run.lock,
    digestOfContent: digest == null ? null : hex(digest),
    opened: switch (run.opened) {
      null => null,
      (:final key, :final steps) => shared.OpenedSignature(
        keyName: nameOf(key),
        raw: hex(steps.rawOpened),
        digest: switch (steps.digestFromSignature) {
          null => null,
          final fromSignature => hex(fromSignature),
        },
      ),
    },
    lesson: run.lesson,
    pointsEarned: pointsEarned,
  );
}

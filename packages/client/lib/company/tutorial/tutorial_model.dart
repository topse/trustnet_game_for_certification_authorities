import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../files/upload_check.dart';
import '../../server/api_client.dart';
import '../company_model.dart';
import '../onboarding_model.dart';

enum TutorialStepState { locked, open, passed }

/// The step that has to be passed before [step]; null if none has to. The
/// onboarding is always open (Tutorial.md).
TutorialStep? blockedBy(TutorialStep step, List<TutorialStep> passed) =>
    step == TutorialStep.onboarding
    ? null
    : TutorialStep.values
          .takeWhile((earlier) => earlier != step)
          .where((earlier) => !passed.contains(earlier))
          .firstOrNull;

TutorialStepState tutorialStepState(
  TutorialStep step,
  List<TutorialStep> passed,
) {
  if (passed.contains(step)) return TutorialStepState.passed;
  return blockedBy(step, passed) == null
      ? TutorialStepState.open
      : TutorialStepState.locked;
}

/// What became of the last file of a step.
class StepFeedback {
  const StepFeedback({
    this.faults = const [],
    this.notes = const [],
    this.failure,
    this.tooLarge = false,
  });

  final List<TutorialFault> faults;
  final List<TutorialNote> notes;
  final ApiException? failure;

  /// The file was too large to be sent.
  final bool tooLarge;

  bool get accepted => faults.isEmpty && failure == null && !tooLarge;
}

/// The state of the tutorial that lives in this browser only: what was entered,
/// which step is open in front of the player and what became of the files. It
/// outlasts the views that show it.
class TutorialModel extends ChangeNotifier {
  TutorialModel(this.company) {
    company.addListener(_follow);
    onboarding = OnboardingModel(company);
    _follow();
  }

  final CompanyModel company;

  final _api = di<TrustNetApi>();

  /// Step 0.8, also where it is shown outside of the tutorial.
  late OnboardingModel onboarding;

  /// Takes the focus once a file is accepted.
  final continueFocus = FocusNode();

  /// On the button that chooses a file, of the one step shown.
  final inputFocus = FocusNode();

  final _pasted = <TutorialStep, TextEditingController>{};
  final _headerFocus = <TutorialStep, FocusNode>{};
  final _stationFocus = <Station, FocusNode>{};
  final _feedback = <TutorialStep, StepFeedback>{};
  final _replacing = <TutorialStep>{};
  final _help = <TutorialStep>{};

  String? _slug;
  List<TutorialStep> _passed = const [];
  TutorialStep? _chosen;
  bool _closed = false;
  bool _disposed = false;

  /// Why the last click at a station was not carried out.
  ApiException? get stationFailure => _stationFailure;
  ApiException? _stationFailure;

  TextEditingController pasted(TutorialStep step) =>
      _pasted.putIfAbsent(step, TextEditingController.new);

  FocusNode headerFocus(TutorialStep step) =>
      _headerFocus.putIfAbsent(step, FocusNode.new);

  /// On the button that opens [station].
  FocusNode stationFocus(Station station) =>
      _stationFocus.putIfAbsent(station, FocusNode.new);

  /// Brings the entry of [station] into view, ready to be opened.
  void goTo(Station station) {
    _focus(() => stationFocus(station));
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  StepFeedback? feedback(TutorialStep step) => _feedback[step];

  /// A passed step is to be handed in again.
  bool replacing(TutorialStep step) => _replacing.contains(step);

  bool helpShown(TutorialStep step) => _help.contains(step);

  /// The step shown with its content: the one chosen, otherwise the first one
  /// open. That one then stays, also when the partner passes it.
  TutorialStep? expanded(List<TutorialStep> passed) {
    if (_closed) return null;
    if (_chosen case final chosen?
        when tutorialStepState(chosen, passed) != TutorialStepState.locked) {
      return chosen;
    }
    return _chosen = TutorialStep.values
        .where(
          (step) => tutorialStepState(step, passed) == TutorialStepState.open,
        )
        .firstOrNull;
  }

  void toggle(TutorialStep step) {
    _closed = expanded(_passed) == step;
    _chosen = _closed ? null : step;
    notifyListeners();
  }

  /// On to [next], the first step still open.
  void proceed(TutorialStep next) {
    _chosen = next;
    _closed = false;
    notifyListeners();
    _focus(() => headerFocus(next), atTop: true);
  }

  /// Once the frame is laid out, what [target] then names takes the focus and
  /// is brought into view, [atTop] so that what follows it is seen too.
  void _focus(FocusNode Function() target, {bool atTop = false}) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_disposed) return;
        final node = target();
        final context = node.context;
        if (context == null) return;
        node.requestFocus();
        unawaited(
          Scrollable.ensureVisible(
            context,
            alignmentPolicy: atTop
                ? ScrollPositionAlignmentPolicy.explicit
                : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          ),
        );
      });

  void toggleHelp(TutorialStep step) {
    if (!_help.remove(step)) _help.add(step);
    notifyListeners();
  }

  void replace(TutorialStep step) {
    _replacing.add(step);
    _feedback.remove(step);
    _chosen = step;
    notifyListeners();
    _focus(() => inputFocus);
  }

  /// Hands in the file of [step]; without [bytes] the step is just confirmed.
  Future<void> submit(TutorialStep step, [List<int>? bytes]) async {
    if (company.busy) return;
    // It stays in front of the player until they go on.
    _chosen = step;
    _closed = false;
    final problem = bytes == null
        ? null
        : checkUpload(bytes, expected: _shape(step));
    _feedback.remove(step);
    // The server would refuse these for the same reason, had it seen them.
    if (problem != null) {
      _feedback[step] = switch (problem) {
        UploadProblem.tooLarge => const StepFeedback(tooLarge: true),
        UploadProblem.privateKey => const StepFeedback(
          failure: RefusedException(ApiErrorCode.containsPrivateKey),
        ),
        UploadProblem.notExpected => StepFeedback(faults: [_unreadable(step)]),
      };
    }
    notifyListeners();
    if (problem != null) return;
    final slug = _slug;
    TutorialResult? result;
    final failure = await company.send((token) async {
      final answer = await _api.tutorial(
        token,
        TutorialSubmission(
          step: step,
          content: bytes == null ? null : base64Encode(bytes),
        ),
      );
      result = answer;
      return answer.view;
    });
    if (_disposed || slug != _slug) return;
    final feedback = StepFeedback(
      faults: result?.faults ?? const [],
      notes: result?.notes ?? const [],
      failure: failure,
    );
    _feedback[step] = feedback;
    if (feedback.accepted) {
      _replacing.remove(step);
      _pasted[step]?.clear();
      // Without a step to go on to, the heading of this one.
      _focus(
        () => continueFocus.context == null ? headerFocus(step) : continueFocus,
      );
    }
    notifyListeners();
  }

  /// A click at [station]; [stage] is the one of the run it was meant for.
  /// Says whether it was carried out.
  Future<bool> act(
    Station station, {
    required int stage,
    StationAction? action,
    int? answer,
  }) async {
    if (company.busy) return false;
    _stationFailure = null;
    notifyListeners();
    final failure = await company.send(
      (token) => _api.station(
        token,
        StationRequest(
          station: station,
          stage: stage,
          action: action,
          answer: answer,
        ),
      ),
    );
    if (_disposed) return false;
    // Refused when someone else was quicker: what is there now is shown.
    _stationFailure = switch (failure) {
      RefusedException(code: ApiErrorCode.actionNotPossible) => null,
      _ => failure,
    };
    notifyListeners();
    return failure == null;
  }

  void resetStationFailure() => _stationFailure = null;

  static DerShape _shape(TutorialStep step) => switch (step) {
    TutorialStep.keyPair => isDerPublicKey,
    TutorialStep.subCaRequest => isDerCsr,
    // A revocation list is signed just as a certificate is.
    _ => isDerCertificate,
  };

  static TutorialFault _unreadable(TutorialStep step) => switch (step) {
    TutorialStep.keyPair => TutorialFault.notAPublicKey,
    TutorialStep.subCaRequest => TutorialFault.notACsr,
    TutorialStep.revocation => TutorialFault.notARevocationList,
    _ => TutorialFault.notACertificate,
  };

  /// What was said about a step goes once it is passed or open again.
  void _follow() {
    final view = company.feed.data?.company;
    if (view == null) return;
    final passed = view.tutorial?.passed;
    if (_slug != view.slug) {
      if (_slug != null) _forget();
      _slug = view.slug;
      _passed = passed ?? const [];
      notifyListeners();
    } else if (passed != null) {
      for (final step in TutorialStep.values) {
        if (passed.contains(step) != _passed.contains(step)) {
          _feedback.remove(step);
          _replacing.remove(step);
        }
      }
      _passed = passed;
      notifyListeners();
    }
  }

  /// Another company: nothing of what was entered belongs to it.
  void _forget() {
    final old = onboarding;
    // Its fields are still on screen until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    onboarding = OnboardingModel(company);
    for (final controller in _pasted.values) {
      controller.clear();
    }
    _feedback.clear();
    _replacing.clear();
    _help.clear();
    _chosen = null;
    _closed = false;
    _stationFailure = null;
  }

  @override
  void dispose() {
    _disposed = true;
    company.removeListener(_follow);
    onboarding.dispose();
    continueFocus.dispose();
    inputFocus.dispose();
    for (final controller in _pasted.values) {
      controller.dispose();
    }
    for (final node in [..._headerFocus.values, ..._stationFocus.values]) {
      node.dispose();
    }
    super.dispose();
  }
}

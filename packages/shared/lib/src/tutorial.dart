import 'package:dart_mappable/dart_mappable.dart';

import 'certificate.dart';
import 'company.dart';

part 'tutorial.mapper.dart';

/// The steps 0.1 to 0.8 (Tutorial.md). All but [onboarding] unlock each other
/// in this order; [onboarding] is passed by the onboarding itself.
@MappableEnum()
enum TutorialStep {
  /// Has no checkpoint: the company only confirms it.
  database,
  keyPair,
  practiceRoot,
  subCaRequest,
  subCa,
  serverCertificate,
  revocation,
  onboarding,
}

/// The exercises at the workbench (Spielregeln §13.4), open at any time.
@MappableEnum()
enum Station { sign, verify }

/// How far a company can get in the tutorial: every step and every station.
final tutorialLength = TutorialStep.values.length + Station.values.length;

/// Why the file for a step was not accepted.
@MappableEnum()
enum TutorialFault {
  notAPublicKey,
  notACertificate,
  notACsr,
  notARevocationList,

  /// Everything in the tutorial needs RSA keys.
  keyNotRsa,

  /// The signature of the request doesn't match its own key.
  requestSignatureInvalid,
  notSelfSigned,
  notACa,
  certificateSigningMissing,

  /// The certificate handed in is the practice root once more.
  sameAsRoot,

  /// The sub-CA has another key than the request of the step before.
  notFromRequest,

  /// Not signed by the certificate of the step it builds on.
  wrongIssuer,

  /// The practice root allows no CA below it.
  pathLengthExceeded,
  isCa,
  wrongPurpose,
  outsideValidity,

  /// The revocation list lacks the server certificate handed in before.
  serverCertificateNotListed,
}

/// What is said about a file that was accepted.
@MappableEnum()
enum TutorialNote {
  commonNameIsNoHostName,

  /// The extra task of step 0.6 is done: the certificate holds for a name
  /// besides the common name. XCA enters that one by itself.
  hasFurtherName,
}

/// The tutorial as a company sees it. Null in [CompanyView] while it is closed:
/// in the lobby, during a round and after the end.
@MappableClass()
class TutorialView with TutorialViewMappable {
  const TutorialView({required this.passed, required this.stations});

  final List<TutorialStep> passed;

  /// One entry for each [Station], in their order.
  final List<StationView> stations;
}

@MappableClass()
class StationView with StationViewMappable {
  const StationView({required this.station, required this.completed, this.run});

  final Station station;

  /// Whether the company got through once. From then on there are no points.
  final bool completed;

  /// The run under way or finished last, the same on all devices of the
  /// company. Null before the first one.
  final StationRun? run;
}

/// What the next click at a station does.
@MappableEnum()
enum StationAction {
  /// Begins a new run, also in the middle of one.
  start,

  /// On to the next step, once the present one is done.
  next,
  computeDigest,
  openSignature,

  /// Changes the content of the certificate on the workbench.
  tamper,
  restore,
}

@MappableClass()
class StationRun with StationRunMappable {
  const StationRun({
    required this.stage,
    required this.step,
    required this.stepCount,
    required this.introduction,
    required this.certificate,
    required this.signatureShown,
    required this.tampered,
    required this.possibleActions,
    required this.finished,
    this.instruction,
    this.remark,
    this.choice,
    this.contentOrigin = false,
    this.signature,
    this.lock,
    this.digestOfContent,
    this.opened,
    this.lesson,
    this.pointsEarned,
  });

  /// Counts what has been done at the station, over all runs; see [StationRequest.stage].
  final int stage;

  /// From 0.
  final int step;
  final int stepCount;

  /// The sentence the station begins with. It says so if the station uses the
  /// sample chain.
  final String introduction;

  /// What lies on the workbench.
  final CertificateDetails certificate;

  /// Whether the content differs from [certificate]: "CA: Ja" instead of
  /// "CA: Nein".
  final bool tampered;

  /// The order. Null once [finished].
  final String? instruction;

  /// Shown below the values, e.g. the sentence with the result.
  final String? remark;

  final StationChoice? choice;

  /// Whether the content is shown in two groups: taken from the request and
  /// added by the issuer.
  final bool contentOrigin;

  /// False while the certificate has only its content yet.
  final bool signatureShown;

  /// Hexadecimal, like all values. Null while not [signatureShown].
  final String? signature;

  /// What the lock at the arrow to the signature says about the private key.
  final String? lock;

  final String? digestOfContent;
  final OpenedSignature? opened;

  /// Besides these there are the answers of an open [choice].
  final List<StationAction> possibleActions;

  final bool finished;

  /// The sentence to remember, once [finished].
  final String? lesson;

  /// Set when the run that [finished] was the first one; 0 after a miss.
  final int? pointsEarned;
}

/// What came out of the signature with the key of [keyName].
@MappableClass()
class OpenedSignature with OpenedSignatureMappable {
  const OpenedSignature({
    required this.keyName,
    required this.raw,
    this.digest,
  });

  final String keyName;

  /// Everything that came out.
  final String raw;

  /// Null if the key doesn't fit: then [raw] is "kein lesbares Ergebnis".
  final String? digest;
}

/// A question with its answers in an order that is new in every run.
@MappableClass()
class StationChoice with StationChoiceMappable {
  const StationChoice({
    required this.question,
    required this.answers,
    this.right,
    this.miss,
  });

  final String question;
  final List<String> answers;

  /// The right answer, once it was given.
  final int? right;

  /// The wrong answer given last, until another is chosen.
  final StationMiss? miss;
}

@MappableClass()
class StationMiss with StationMissMappable {
  const StationMiss({required this.answer, required this.explanation});

  final int answer;
  final String explanation;
}

@MappableClass()
class TutorialSubmission with TutorialSubmissionMappable {
  const TutorialSubmission({required this.step, this.content});

  final TutorialStep step;

  /// The bytes of the file in Base64; null for [TutorialStep.database].
  final String? content;
}

/// The answer to a [TutorialSubmission]: accepted if there are no [faults].
@MappableClass()
class TutorialResult with TutorialResultMappable {
  const TutorialResult({
    required this.faults,
    required this.notes,
    required this.view,
  });

  final List<TutorialFault> faults;
  final List<TutorialNote> notes;
  final CompanyView view;
}

/// Exactly one of [action] and [answer].
@MappableClass()
class StationRequest with StationRequestMappable {
  const StationRequest({
    required this.station,
    required this.stage,
    this.action,
    this.answer,
  });

  final Station station;

  /// The [StationRun.stage] the click was meant for, so that a second click or
  /// one on another device doesn't hit the next question. Any other is refused;
  /// not looked at for [StationAction.start].
  final int stage;
  final StationAction? action;

  /// Position in [StationChoice.answers].
  final int? answer;
}

import 'package:dart_mappable/dart_mappable.dart';

import 'certificate.dart';
import 'desk.dart';
import 'duration_mapper.dart';
import 'settlement.dart';

part 'side_task.mapper.dart';

/// The sorts of side tasks (Katalog §8).
@MappableEnum()
enum SideTaskKind {
  chainPuzzle,
  keyMatch,
  certAssembly,
  templateBuild,
  nameBlitz,
  revocationTimeline,
  findOriginal,
  blastRadius,

  /// Only in the mode [SideTaskMode.duel].
  breakIn,
}

/// Whether and how the companies get side tasks.
@MappableEnum()
enum SideTaskMode { off, single, duel }

@MappableEnum()
enum SideTaskState {
  open,
  solved,
  notSolved,

  /// Left alone, or time was up. Only in the settlement and at the console.
  notWorked,
}

/// A side task of a company (Spielregeln §14).
///
/// Whatever the kind, the answer is one choice for each row of the [board]. It
/// belongs to the company: all its devices work on the same one.
@MappableClass(includeCustomMappers: [DurationMapper()])
class SideTaskView with SideTaskViewMappable {
  const SideTaskView({
    required this.id,
    required this.kind,
    required this.title,
    required this.task,
    required this.reward,
    required this.board,
    required this.answer,
    required this.state,
    required this.remaining,
    required this.resolution,
    this.duel,
  });

  /// Random; nothing can be read from it. Each part of a break-in has its own.
  final String id;
  final SideTaskKind kind;

  /// The name of the [kind] and what is to be done; in German, from the
  /// server's catalog.
  final String title;
  final String task;

  /// The points for solving it.
  final int reward;

  final SideTaskBoard board;

  /// The index of the choice for each row, null for none yet. What rows and
  /// choices are says the [board].
  final List<int?> answer;

  final SideTaskState state;

  /// Time left until the deadline when the server answered; null unless the
  /// task is open.
  final Duration? remaining;

  /// Null as long as the task is open.
  final SideTaskResolution? resolution;

  /// Null for a company that plays on its own.
  final Duel? duel;

  /// Whether it can be handed in.
  bool get complete => !answer.contains(null);
}

/// What a company learns of the others in its duel (Spielregeln §14.6). Whether
/// they were right stays hidden until its own task is closed.
@MappableClass()
class Duel with DuelMappable {
  const Duel({
    required this.opponents,
    required this.bonus,
    required this.outcome,
    required this.winner,
  });

  /// One, or two in a group of three.
  final List<DuelOpponent> opponents;

  /// The points for winning, on top of those for solving.
  final int bonus;

  /// Null while the company's own task is open, and always in a break-in,
  /// where [BreakInReport] says it.
  final DuelOutcome? outcome;

  /// The company that won, if it was another one.
  final String? winner;
}

@MappableClass()
class DuelOpponent with DuelOpponentMappable {
  const DuelOpponent({required this.name, required this.finished});

  final String name;

  /// Has handed in, left it alone or run out of time; in the first part of a
  /// break-in: has chosen its attack.
  final bool finished;
}

@MappableEnum()
enum DuelOutcome {
  won,
  lost,

  /// Nobody has been right so far, but somebody can still be.
  undecided,

  /// Nobody was right.
  noWinner,
}

/// The solution. It leaves the server only when nothing can be handed in any
/// more (Architektur §8).
@MappableClass()
class SideTaskResolution with SideTaskResolutionMappable {
  const SideTaskResolution({
    required this.points,
    required this.solution,
    required this.notes,
    required this.explanation,
    this.chain,
    this.breakIn,
  });

  /// What the task has brought.
  final int points;

  /// The right choice for each row; null where any choice was right.
  final List<int?> solution;

  /// Why, for each row; in German. Null where there is nothing to say.
  final List<String?> notes;

  /// In German, from the server's catalog.
  final String explanation;

  /// Only for [SideTaskKind.chainPuzzle].
  final ChainPicture? chain;

  /// Only for [SideTaskKind.breakIn].
  final BreakInReport? breakIn;

  /// Whether the choice in this [row] was wrong.
  bool wrong(List<int?> answer, int row) =>
      solution[row] != null && answer[row] != solution[row];
}

/// Both sides of a break-in for one company (Spielregeln §14.7).
@MappableClass()
class BreakInReport with BreakInReportMappable {
  const BreakInReport({
    required this.ownAttack,
    required this.attack,
    required this.repelled,
    required this.chain,
  });

  /// Null for a company that only defended itself.
  final OwnAttack? ownAttack;

  /// The short name of the attack against this company; in German.
  final String attack;

  /// Whether the company has repelled it; otherwise it was breached. Null if
  /// the round has ended before either.
  final bool? repelled;

  /// Of the forged connection request.
  final ChainPicture chain;
}

@MappableClass()
class OwnAttack with OwnAttackMappable {
  const OwnAttack({
    required this.target,
    required this.attack,
    required this.gotThrough,
  });

  /// The name of the company that was attacked.
  final String target;

  /// The short name; in German.
  final String attack;

  /// Null while the other company is still defending itself, and for good if
  /// the round has ended before it was done.
  final bool? gotThrough;
}

/// What a side task is worked on with.
@MappableClass(discriminatorKey: 'type')
sealed class SideTaskBoard with SideTaskBoardMappable {
  const SideTaskBoard();
}

/// Rows of text that get one of the same options each:
/// [SideTaskKind.keyMatch] and [SideTaskKind.certAssembly].
@MappableClass(discriminatorValue: 'choice')
class ChoiceBoard extends SideTaskBoard with ChoiceBoardMappable {
  const ChoiceBoard({required this.rows, required this.options});

  final List<String> rows;
  final List<String> options;
}

/// Two rows: "issued by" and the trust anchor. The choices are the [cards].
@MappableClass(discriminatorValue: 'chain')
class ChainBoard extends SideTaskBoard with ChainBoardMappable {
  const ChainBoard({required this.certificate, required this.cards});

  /// The customer's certificate to trace back.
  final CertificateDetails certificate;
  final List<CertificateDetails> cards;
}

/// The rows are the [switches]; the choices are off (0) and on (1). All start
/// switched off.
@MappableClass(discriminatorValue: 'template')
class TemplateBoard extends SideTaskBoard with TemplateBoardMappable {
  const TemplateBoard({required this.order, required this.switches});

  /// What the certificate is for; in German.
  final String order;
  final List<TemplateSwitch> switches;
}

@MappableEnum()
enum TemplateGroup { ca, keyUsage, extendedKeyUsage }

@MappableClass()
class TemplateSwitch with TemplateSwitchMappable {
  const TemplateSwitch({required this.group, required this.label});

  final TemplateGroup group;

  /// In German.
  final String label;
}

/// The rows are the [pairs]; the choices are "fits" (0) and "does not fit" (1).
@MappableClass(discriminatorValue: 'names')
class NamesBoard extends SideTaskBoard with NamesBoardMappable {
  const NamesBoard({required this.pairs});

  final List<NamePair> pairs;
}

@MappableClass()
class NamePair with NamePairMappable {
  const NamePair({required this.certificateName, required this.target});

  final String certificateName;
  final String target;
}

/// The rows are the [attempts]; the choices are the [options].
@MappableClass(
  discriminatorValue: 'timeline',
  includeCustomMappers: [DurationMapper()],
)
class TimelineBoard extends SideTaskBoard with TimelineBoardMappable {
  const TimelineBoard({
    required this.events,
    required this.attempts,
    required this.options,
  });

  /// In the order of time.
  final List<TimelineEvent> events;

  /// The time of day of each connection attempt, in no particular order.
  final List<Duration> attempts;
  final List<String> options;
}

@MappableClass(includeCustomMappers: [DurationMapper()])
class TimelineEvent with TimelineEventMappable {
  const TimelineEvent({required this.time, required this.text});

  /// The time of day.
  final Duration time;

  /// In German.
  final String text;
}

/// One row; the choices are the [contents], of which one was signed.
@MappableClass(discriminatorValue: 'original')
class OriginalBoard extends SideTaskBoard with OriginalBoardMappable {
  const OriginalBoard({
    required this.issuer,
    required this.signature,
    required this.contents,
  });

  /// The name of the CA whose key opens the signature.
  final String issuer;

  /// In hexadecimal.
  final String signature;
  final List<SignedContent> contents;
}

/// What a certificate says, as far as a signature covers it.
@MappableClass()
class SignedContent with SignedContentMappable {
  const SignedContent({required this.fields});

  final List<ContentField> fields;
}

@MappableClass()
class ContentField with ContentFieldMappable {
  const ContentField({required this.label, required this.value});

  /// In German.
  final String label;
  final String value;
}

/// The rows are the [nodes]; the choices are "still to be trusted" (0) and "no
/// longer to be trusted" (1). All start with 0.
@MappableClass(discriminatorValue: 'tree')
class TreeBoard extends SideTaskBoard with TreeBoardMappable {
  const TreeBoard({required this.incident, required this.nodes});

  /// What has happened; in German.
  final String incident;

  /// Each comes after its parent; the first is the root.
  final List<TreeNode> nodes;
}

@MappableClass()
class TreeNode with TreeNodeMappable {
  const TreeNode({required this.name, required this.parent});

  final String name;

  /// Its index among the nodes, null for the root.
  final int? parent;
}

/// The first part of a break-in. Two rows: the choices are the [attacks] and
/// the [positions].
@MappableClass(discriminatorValue: 'attack')
class AttackBoard extends SideTaskBoard with AttackBoardMappable {
  const AttackBoard({
    required this.target,
    required this.attacks,
    required this.positions,
  });

  /// The name of the company to attack.
  final String target;
  final List<BreakInAttack> attacks;

  /// How many places there are to hide the attack in.
  final int positions;
}

@MappableClass()
class BreakInAttack with BreakInAttackMappable {
  const BreakInAttack({required this.name, required this.appearance});

  /// The short name; in German.
  final String name;

  /// What the other side gets to see; in German.
  final String appearance;
}

/// The second part of a break-in. Two rows: the choices are the [connections],
/// of which one is forged, and the [reasons].
@MappableClass(discriminatorValue: 'defence')
class DefenceBoard extends SideTaskBoard with DefenceBoardMappable {
  const DefenceBoard({
    required this.attacker,
    required this.connections,
    required this.reasons,
  });

  /// The name of the attacking company; null if the server attacks.
  final String? attacker;
  final List<DefenceConnection> connections;

  /// Those introduced so far.
  final List<RejectionReason> reasons;
}

@MappableClass()
class DefenceConnection with DefenceConnectionMappable {
  const DefenceConnection({required this.target, required this.chain});

  final String target;

  /// What was sent along, the certificate of the target first.
  final List<CertificateDetails> chain;
}

/// Enters one choice into the company's answer. Row by row, so that two devices
/// do not overwrite each other's work.
@MappableClass()
class SideTaskChoiceRequest with SideTaskChoiceRequestMappable {
  const SideTaskChoiceRequest({
    required this.id,
    required this.row,
    required this.choice,
  });

  final String id;
  final int row;

  /// Null takes the choice back.
  final int? choice;
}

/// Hands the task in. There is only one go.
@MappableClass()
class SubmitSideTaskRequest with SubmitSideTaskRequestMappable {
  const SubmitSideTaskRequest({required this.id, required this.answer});

  final String id;

  /// What the device shows. Refused as not possible if the company's answer has
  /// changed since, so that nobody hands in what they have not seen.
  final List<int?> answer;
}

/// Leaves the task alone for good.
@MappableClass()
class DismissSideTaskRequest with DismissSideTaskRequestMappable {
  const DismissSideTaskRequest(this.id);

  final String id;
}

/// Checks a signature on a [ChainBoard] or a [DefenceBoard]. Both certificates
/// are named by their fingerprints; that of the key is from the board or, on a
/// [DefenceBoard], also from the directory.
@MappableClass()
class SideTaskCheckRequest with SideTaskCheckRequestMappable {
  const SideTaskCheckRequest({
    required this.id,
    required this.certificate,
    required this.keyCertificate,
  });

  final String id;
  final String certificate;
  final String keyCertificate;
}

@MappableClass()
class SideTaskCheckResult with SideTaskCheckResultMappable {
  const SideTaskCheckResult({required this.matches});

  final bool matches;
}

/// Computes the checksum of one content of an [OriginalBoard], or opens its
/// signature.
@MappableClass()
class SideTaskChecksumRequest with SideTaskChecksumRequestMappable {
  const SideTaskChecksumRequest({required this.id, required this.content});

  final String id;

  /// The index of the content; null for the checksum in the signature.
  final int? content;
}

@MappableClass()
class SideTaskChecksum with SideTaskChecksumMappable {
  const SideTaskChecksum(this.checksum);

  /// In hexadecimal.
  final String checksum;
}

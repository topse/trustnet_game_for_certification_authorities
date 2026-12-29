import 'package:dart_mappable/dart_mappable.dart';

import 'certificate.dart';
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
}

/// Whether and how the companies get side tasks.
@MappableEnum()
enum SideTaskMode { off, single }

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
  });

  /// Random; nothing can be read from it.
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

  /// Whether it can be handed in.
  bool get complete => !answer.contains(null);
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

  /// Whether the choice in this [row] was wrong.
  bool wrong(List<int?> answer, int row) =>
      solution[row] != null && answer[row] != solution[row];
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

/// Checks a signature on a [ChainBoard]; both certificates are named by their
/// fingerprints.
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

import 'package:dart_mappable/dart_mappable.dart';

import 'desk.dart';
import 'duration_mapper.dart';
import 'game_status.dart';
import 'projection.dart';
import 'side_task.dart';
import 'tutorial.dart';

part 'console.mapper.dart';

/// The steps the facilitator can take (Spielregeln §1, Bildschirme §4).
@MappableEnum()
enum GameAction {
  openTutorial,
  skipTutorial,
  prepareRounds,
  startRound,
  pauseRound,
  resumeRound,
  extendRound,
  endRound,

  /// Switches the projection to the next step of the settlement.
  showNextStep,

  /// Goes on after an outage of the network instead of repeating the round.
  continueAfterOutage,
  startNextRound,
  repeatRound,
  endGame,

  /// Deletes the companies and everything they have done. Possible in every
  /// state and always the last of the possible actions.
  newGame,
}

@MappableClass()
class ConsoleLoginRequest with ConsoleLoginRequestMappable {
  const ConsoleLoginRequest(this.password);

  final String password;
}

@MappableClass()
class ConsoleSession with ConsoleSessionMappable {
  const ConsoleSession({required this.token, required this.view});

  final String token;
  final ConsoleView view;
}

@MappableClass()
class GameActionRequest with GameActionRequestMappable {
  const GameActionRequest(this.action, {this.shownStep, this.round});

  final GameAction action;

  /// For [GameAction.showNextStep]: the step the console showed. Refused as not
  /// possible if the projection has gone on, so that no step is skipped.
  final SettlementStep? shownStep;

  /// For [GameAction.startNextRound]: one of [ConsoleSettlement.nextRounds].
  final int? round;
}

@MappableClass()
class SelectAddressRequest with SelectAddressRequestMappable {
  const SelectAddressRequest(this.address);

  final String address;
}

/// Everything the console shows.
@MappableClass()
class ConsoleView with ConsoleViewMappable {
  const ConsoleView({
    required this.game,
    required this.possibleActions,
    required this.gameAddresses,
    required this.selectedAddress,
    required this.companies,
    required this.trust,
    required this.runningDamage,
    required this.settings,
    required this.settingsChangeable,
    this.sideTask,
    this.settlement,
  });

  final GameStatus game;

  /// The actions the current state allows, in the order of the buttons.
  final List<GameAction> possibleActions;

  /// All addresses under which the server can be reached in the network.
  final List<String> gameAddresses;

  /// The one the projection shows.
  final String selectedAddress;

  final List<ConsoleCompany> companies;

  /// The network's trust after the last settlement, and what the running round
  /// will take from it so far; rounded.
  final int trust;
  final int runningDamage;

  /// They count from the next round on.
  final GameSettings settings;

  /// False during a round.
  final bool settingsChangeable;

  /// The kind drawn for the running round; in German. Null if there is none.
  final String? sideTask;

  /// Only in [GameState.settlement].
  final ConsoleSettlement? settlement;
}

/// How many cases are attacks and whether they are disguised (Spielregeln §10).
@MappableEnum()
enum Difficulty { easy, normal, hard }

/// What the facilitator can set between the rounds.
@MappableClass()
class GameSettings with GameSettingsMappable {
  const GameSettings({
    required this.difficulty,
    required this.roundMinutes,
    required this.sideTasks,
  });

  final Difficulty difficulty;

  /// How long a round lasts: from [minRoundMinutes] to [maxRoundMinutes].
  final int roundMinutes;
  final SideTaskMode sideTasks;

  static const minRoundMinutes = 5;
  static const maxRoundMinutes = 60;
}

/// What the facilitator steers in the settlement.
@MappableClass()
class ConsoleSettlement with ConsoleSettlementMappable {
  const ConsoleSettlement({
    required this.step,
    required this.outage,
    required this.trustAfterOutage,
    required this.attacks,
    required this.selectedAttack,
    required this.nextRounds,
    required this.proposedRound,
  });

  /// What the projection shows.
  final SettlementStep step;

  /// Whether the round has brought the network's trust down to 0 and the
  /// facilitator has yet to decide how to go on.
  final bool outage;

  /// What [GameAction.continueAfterOutage] sets the trust to.
  final int trustAfterOutage;

  /// What can be shown as the attack of the round, the proposal first; empty if
  /// the round had none.
  final List<AttackChoice> attacks;

  /// The [AttackChoice.id] of the chosen one; null if there is none.
  final String? selectedAttack;

  /// What [GameAction.startNextRound] can start: every round of the game, played
  /// or not. Empty while that action isn't possible.
  final List<RoundChoice> nextRounds;

  /// The number of the one that follows; null after the last one.
  final int? proposedRound;
}

@MappableClass()
class RoundChoice with RoundChoiceMappable {
  const RoundChoice({
    required this.number,
    required this.topic,
    required this.played,
  });

  final int number;
  final String topic;
  final bool played;
}

@MappableClass()
class AttackChoice with AttackChoiceMappable {
  const AttackChoice({
    required this.id,
    required this.name,
    required this.wrong,
    required this.verdicts,
  });

  final String id;
  final String name;

  /// How many of the [verdicts] on it in this round were wrong.
  final int wrong;
  final int verdicts;
}

@MappableClass()
class SelectAttackRequest with SelectAttackRequestMappable {
  const SelectAttackRequest(this.id);

  final String id;
}

/// The verdicts of a company at one desk in the current round.
@MappableClass()
class DeskTally with DeskTallyMappable {
  const DeskTally({
    required this.right,
    required this.wrong,
    required this.expired,
    required this.open,
  });

  final int right;
  final int wrong;
  final int expired;
  final int open;
}

/// What the facilitator sees about a company.
@MappableClass(includeCustomMappers: [DurationMapper()])
class ConsoleCompany with ConsoleCompanyMappable {
  const ConsoleCompany({
    required this.name,
    required this.slug,
    required this.joinCode,
    required this.deviceCount,
    required this.operational,
    required this.tutorialPassed,
    required this.tutorialStep,
    required this.onboardingResettable,
    required this.counter,
    required this.gate,
    required this.counterTally,
    required this.gateTally,
    required this.points,
    required this.sinceLastVerdict,
    required this.notice,
    required this.held,
    required this.hints,
    required this.sideTask,
  });

  final String name;

  /// Identifies the company in requests.
  final String slug;
  final String joinCode;

  /// How many devices are signed in.
  final int deviceCount;
  final bool operational;

  /// How many steps and stations are passed, of [tutorialLength].
  final int tutorialPassed;

  /// The first step not passed yet; null once all are.
  final TutorialStep? tutorialStep;

  /// Whether the company has a CA certificate it could replace, and no round is
  /// running.
  final bool onboardingResettable;
  final CounterRecord counter;
  final GateRecord gate;

  /// Of the running round or the one last played.
  final DeskTally counterTally;
  final DeskTally gateTally;

  /// The score with the running round.
  final int points;

  /// How much of the round's time has passed since the company's last verdict,
  /// or since it got its desk; null while it has none.
  final Duration? sinceLastVerdict;

  /// The latest urgent notice; null if there was none.
  final NoticeRecord? notice;

  /// Whether the facilitator has stopped it.
  final bool held;

  /// How many hint levels it has bought in the running round or the one last
  /// played.
  final int hints;

  /// Of the same round; null if the company got none (yet).
  final SideTaskState? sideTask;
}

@MappableClass(includeCustomMappers: [DurationMapper()])
class NoticeRecord with NoticeRecordMappable {
  const NoticeRecord({
    required this.round,
    required this.hostName,
    required this.sinceReceived,
    required this.revokedAfter,
    required this.uses,
  });

  final int round;
  final String hostName;
  final Duration sinceReceived;

  /// Null while the serial number isn't on the published list.
  final Duration? revokedAfter;

  /// How many companies have trusted the stolen certificate while its number
  /// was not on the list.
  final int uses;
}

/// What happened at a company's counter in the whole game. For the console
/// only: it tells what is wrong with the certificates (Architektur §8).
@MappableClass()
class CounterRecord with CounterRecordMappable {
  const CounterRecord({
    required this.open,
    required this.expired,
    required this.issued,
    required this.refused,
  });

  /// How many requests are open now.
  final int open;

  /// How many requests have passed their deadline.
  final int expired;

  /// The latest first.
  final List<IssuedRecord> issued;

  /// The latest first.
  final List<RefusedRecord> refused;
}

@MappableClass()
class RefusedRecord with RefusedRecordMappable {
  const RefusedRecord({
    required this.round,
    required this.customerName,
    required this.hostName,
    required this.reason,
    required this.attack,
    required this.reasonRight,
  });

  final int round;
  final String customerName;

  /// The name in the CSR.
  final String hostName;
  final RefusalReason reason;

  /// Which attack the request was; in German, from the server's catalog. Null
  /// for a legitimate one, which was to be granted.
  final String? attack;

  /// Null unless the request was rightly refused.
  final bool? reasonRight;
}

@MappableClass()
class IssuedRecord with IssuedRecordMappable {
  const IssuedRecord({
    required this.round,
    required this.customerName,
    required this.hostName,
    required this.defects,
    required this.complaint,
    required this.attack,
  });

  final int round;
  final String customerName;

  /// The name the customer asked for.
  final String hostName;

  /// Empty for a flawless certificate.
  final List<DefectNote> defects;

  /// Null if no company has rightly rejected the certificate.
  final ComplaintState? complaint;

  /// As [RefusedRecord.attack]: the request was to be refused.
  final String? attack;
}

@MappableEnum()
enum ComplaintState {
  open,

  /// A flawless certificate has replaced this one.
  resolved,

  /// The game ended before that.
  discarded,
}

/// What happened at a company's gate in the whole game. For the console only,
/// as [CounterRecord] is.
@MappableClass()
class GateRecord with GateRecordMappable {
  const GateRecord({
    required this.open,
    required this.expired,
    required this.verdicts,
  });

  /// How many connection requests are open now.
  final int open;

  /// How many have passed their deadline.
  final int expired;

  /// The latest first.
  final List<GateVerdictRecord> verdicts;
}

@MappableClass()
class GateVerdictRecord with GateVerdictRecordMappable {
  const GateVerdictRecord({
    required this.round,
    required this.target,
    required this.source,
    required this.decision,
    required this.decisionRight,
    required this.reasonRight,
  });

  final int round;
  final String target;

  /// What was presented; in German, from the server's catalog.
  final String source;
  final Decision decision;
  final bool decisionRight;

  /// Null unless the certificate was rightly rejected.
  final bool? reasonRight;
}

@MappableClass()
class DefectNote with DefectNoteMappable {
  const DefectNote({required this.text, required this.effectiveFromRound});

  /// In German, from the server's catalog.
  final String text;

  /// The round that introduces the rule; before it the defect does not count.
  final int effectiveFromRound;
}

/// Stops a company or lets it go on (Spielregeln §1). Possible in every state;
/// a company stays stopped until it is released.
@MappableClass()
class HoldCompanyRequest with HoldCompanyRequestMappable {
  const HoldCompanyRequest({required this.slug, required this.held});

  final String slug;
  final bool held;
}

@MappableClass()
class ResetOnboardingRequest with ResetOnboardingRequestMappable {
  const ResetOnboardingRequest(this.slug);

  final String slug;
}

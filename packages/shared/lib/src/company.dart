import 'package:dart_mappable/dart_mappable.dart';

import 'desk.dart';
import 'directory.dart';
import 'game_status.dart';
import 'onboarding.dart';
import 'settlement.dart';
import 'tutorial.dart';

part 'company.mapper.dart';

@MappableClass()
class JoinOptions with JoinOptionsMappable {
  const JoinOptions({required this.xcaAvailable});

  /// Whether the server has the XCA package to offer.
  final bool xcaAvailable;
}

@MappableClass()
class FoundCompanyRequest with FoundCompanyRequestMappable {
  const FoundCompanyRequest(this.name);

  final String name;
}

@MappableClass()
class JoinCompanyRequest with JoinCompanyRequestMappable {
  const JoinCompanyRequest(this.joinCode);

  final String joinCode;
}

/// Lets a browser act for its company from now on.
@MappableClass()
class CompanySession with CompanySessionMappable {
  const CompanySession({required this.token, required this.view});

  final String token;
  final CompanyView view;
}

/// Everything the company view shows.
@MappableClass()
class CompanyView with CompanyViewMappable {
  const CompanyView({
    required this.name,
    required this.slug,
    required this.namespace,
    required this.joinCode,
    required this.vanishesOnLeaving,
    required this.onboarding,
    required this.game,
    this.held = false,
    required this.points,
    required this.trust,
    required this.briefings,
    required this.unreadBriefings,
    required this.canPublishRevocationList,
    this.revocationList,
    this.tutorial,
    this.desk,
    this.standings,
  });

  final String name;
  final String slug;
  final String namespace;
  final String joinCode;

  /// Whether the company ceases to exist when this device leaves it.
  final bool vanishesOnLeaving;
  final OnboardingView onboarding;
  final GameStatus game;

  /// Whether the facilitator has stopped this company to help it. During a
  /// round its deadlines then stand still, as in a pause, and nothing can be
  /// judged, uploaded or bought; the round goes on.
  final bool held;

  /// The score and the network's trust after the last settlement. Of the running
  /// round only hints and side tasks are in [points] already.
  final int points;
  final int trust;

  /// All that have been issued, the first round first.
  final List<Briefing> briefings;

  /// The rounds whose briefing the company has yet to confirm. Until then it
  /// has no [desk].
  final List<int> unreadBriefings;

  /// From round 4 on, also between the rounds, for an operational company.
  final bool canPublishRevocationList;

  /// The company's own; null if it has published none.
  final PublishedRevocationList? revocationList;

  /// Null while the tutorial is closed; see [TutorialView].
  final TutorialView? tutorial;

  /// Only during a round, and only for an operational company.
  final DeskView? desk;

  /// Only in [GameState.ended].
  final FinalStandings? standings;
}

/// What everyone may know about a company.
@MappableClass()
class CompanySummary with CompanySummaryMappable {
  const CompanySummary({
    required this.name,
    required this.operational,
    required this.tutorialPassed,
  });

  final String name;
  final bool operational;

  /// How many steps and stations are passed, of [tutorialLength].
  final int tutorialPassed;
}

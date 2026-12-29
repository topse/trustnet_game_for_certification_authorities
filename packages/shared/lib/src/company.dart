import 'package:dart_mappable/dart_mappable.dart';

import 'desk.dart';
import 'game_status.dart';
import 'onboarding.dart';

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
    this.desk,
  });

  final String name;
  final String slug;
  final String namespace;
  final String joinCode;

  /// Whether the company ceases to exist when this device leaves it.
  final bool vanishesOnLeaving;
  final OnboardingView onboarding;
  final GameStatus game;

  /// Only during a round, and only for an operational company.
  final DeskView? desk;
}

/// What everyone may know about a company.
@MappableClass()
class CompanySummary with CompanySummaryMappable {
  const CompanySummary({required this.name, required this.operational});

  final String name;
  final bool operational;
}

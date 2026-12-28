/// A certification authority in the game, run by a team of pupils.
class Company {
  const Company({
    required this.name,
    required this.slug,
    required this.joinCode,
  });

  final String name;

  final String slug;

  /// Lets further devices join this company.
  final String joinCode;

  String get namespace => '$slug.trustnet.game';

  /// Whether the TrustNet Root has signed the company's CA. The onboarding
  /// which does that is not built yet.
  bool get operational => false;
}

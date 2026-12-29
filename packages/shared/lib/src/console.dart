import 'package:dart_mappable/dart_mappable.dart';

import 'game_status.dart';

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
  startNextRound,
  repeatRound,
  endGame,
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
  const GameActionRequest(this.action);

  final GameAction action;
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
  });

  final GameStatus game;

  /// The actions the current state allows, in the order of the buttons.
  final List<GameAction> possibleActions;

  /// All addresses under which the server can be reached in the network.
  final List<String> gameAddresses;

  /// The one the projection shows.
  final String selectedAddress;

  final List<ConsoleCompany> companies;
}

/// What the facilitator sees about a company.
@MappableClass()
class ConsoleCompany with ConsoleCompanyMappable {
  const ConsoleCompany({
    required this.name,
    required this.slug,
    required this.joinCode,
    required this.deviceCount,
    required this.operational,
    required this.onboardingResettable,
  });

  final String name;

  /// Identifies the company in requests.
  final String slug;
  final String joinCode;

  /// How many devices are signed in.
  final int deviceCount;
  final bool operational;

  /// Whether the company has a CA certificate it could replace, and no round is
  /// running.
  final bool onboardingResettable;
}

@MappableClass()
class ResetOnboardingRequest with ResetOnboardingRequestMappable {
  const ResetOnboardingRequest(this.slug);

  final String slug;
}

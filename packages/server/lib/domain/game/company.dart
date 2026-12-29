import 'package:trustnet_shared/trustnet_shared.dart' show OnboardingState;

import '../pki/pki.dart';
import '../tutorial/tutorial_progress.dart';
import 'company_clock.dart';
import 'counter.dart';
import 'gate.dart';
import 'namespace.dart';
import 'revocation_list.dart';

/// A CA certificate the Root has signed and the company still has to import.
typedef PendingCa = ({Certificate certificate, bool nameChanged});

/// A certification authority in the game, run by a team of pupils.
class Company {
  Company({
    required this.name,
    required this.slug,
    required this.joinCode,
    required this.counter,
    required this.gate,
    required this.clock,
  });

  final String name;

  final String slug;

  /// Lets further devices join this company.
  final String joinCode;

  String get namespace => namespaceOf(slug);

  /// What all times of the company are measured in.
  final CompanyClock clock;

  final Counter counter;
  final Gate gate;
  final TutorialProgress tutorial = TutorialProgress();

  Certificate? _caCertificate;

  /// The CA certificate the directory lists. It stays there while the company
  /// replaces it.
  Certificate? get caCertificate => _caCertificate;

  PendingCa? _pendingCa;
  PendingCa? get pendingCa => _pendingCa;

  bool _operational = false;

  /// Whether the onboarding is complete.
  bool get operational => _operational;

  OnboardingState get onboarding => switch (this) {
    _ when _operational => OnboardingState.completed,
    _ when _pendingCa != null => OnboardingState.signed,
    _ => OnboardingState.open,
  };

  /// The Root has signed; an earlier signature that was not imported is void.
  void receiveCa(PendingCa ca) => _pendingCa = ca;

  /// Whether its present CA has signed the [certificate]. What the CA before
  /// has signed is worthless, and no list of the company can revoke it.
  bool hasSigned(Certificate certificate) =>
      verifySignature(certificate, caCertificate!.publicKey);

  /// The one published last with the present CA.
  PublishedList? revocationList;

  /// Whether that one has the serial number of the [certificate].
  bool hasRevoked(Certificate certificate) =>
      revocationList?.contains(certificate) ?? false;

  /// The company has imported the certificate signed last. The revocation list
  /// belongs to the CA before.
  void completeOnboarding() {
    revocationList = null;
    _caCertificate = _pendingCa!.certificate;
    _pendingCa = null;
    _operational = true;
  }

  /// The round up to which the company has read the briefings.
  int briefedUpTo = 0;

  /// The company's last verdict in the running round or, before the first one,
  /// when it got its desk; by its [clock]. Null while it has no desk.
  Duration? lastActiveAt;

  /// Lets the company submit a new request.
  void resetOnboarding() => _operational = false;
}

import 'package:trustnet_shared/trustnet_shared.dart'
    show ComplaintState, RefusalReason;

import '../catalog/attacks.dart';
import '../pki/pki.dart';
import '../scenario/request.dart';
import 'directory.dart';
import 'places.dart';

/// A request standing at the counter.
class CounterCase implements PlacedCase {
  const CounterCase({
    required this.id,
    required this.round,
    required this.deadline,
    required this.request,
  });

  @override
  final String id;

  final int round;

  @override
  final Duration? deadline;

  @override
  bool get briefing => deadline == null;

  final ScenarioRequest request;
}

/// How a company has answered a request.
sealed class CounterVerdict {
  const CounterVerdict({required this.answered});

  final CounterCase answered;
}

/// The company has refused it.
class RefusedRequest extends CounterVerdict {
  const RefusedRequest({required super.answered, required this.reason});

  final RefusalReason reason;

  /// Whether the request was to be refused.
  bool get right => answered.request.attack != null;

  /// Null unless the request was rightly refused.
  bool? get reasonRight =>
      answered.request.attack?.rightReasons.contains(reason);
}

/// A certificate a company has uploaded, what the silent check found and what
/// has become of it since.
class IssuedCertificate extends CounterVerdict {
  IssuedCertificate({
    required this.round,
    required super.answered,
    required this.certificate,
    required this.defects,
    required this.signer,
  });

  /// The round it was uploaded in.
  final int round;

  final Certificate certificate;

  /// All of them, whichever round they count from.
  final List<Defect> defects;

  /// The company whose CA signed, as the directory listed it then, or null if
  /// none of them did.
  final DirectoryListing? signer;

  /// The slugs of the companies it has been presented to at the gate.
  final Set<String> presentedTo = {};

  /// Whether a settlement has explained it, after a verdict or a passed
  /// deadline at a gate.
  bool explained = false;

  /// Null if no company has rightly rejected it.
  ComplaintState? complaint;

  /// Whether an urgent notice is about it (Spielregeln §8.2).
  bool stolen = false;

  /// A certificate complained about or explained is not presented any more, a
  /// stolen one only as such.
  bool get inCirculation => complaint == null && !explained && !stolen;

  /// Whether it gives an attacker what the request was after (Spielregeln
  /// §6.1). A name counts only if it is somebody else's: a certificate for
  /// another name of the applicant does no harm, although the silent check
  /// misses the name asked for.
  bool get servesAttack => switch (answered.request.attack) {
    null => false,
    CounterAttack.caRight => defects.contains(Defect.caRight),
    CounterAttack.foreignName ||
    CounterAttack.letterMismatch ||
    CounterAttack.foreignNamespace ||
    CounterAttack.wildcard => hostNames(
      certificate.subject,
      certificate.extensions.dnsNames,
    ).any((name) => !namesLieWithin([name], answered.request.customer.subtree)),
  };
}

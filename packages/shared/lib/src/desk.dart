import 'package:dart_mappable/dart_mappable.dart';

import 'certificate.dart';
import 'duration_mapper.dart';
import 'settlement.dart';
import 'side_task.dart';

part 'desk.mapper.dart';

/// What a customer wants a certificate for (Spielregeln §5.1).
@MappableEnum()
enum CertificatePurpose { tlsServer, tlsClient }

/// What a company works on during a round (Bildschirme §2.4).
///
/// Nothing here may tell whether a verdict was right (Architektur §8).
@MappableClass()
class DeskView with DeskViewMappable {
  const DeskView({
    required this.counter,
    required this.notice,
    required this.complaints,
    required this.gate,
    required this.refusalReasons,
    required this.rejectionReasons,
    required this.checksByHand,
    this.sideTask,
  });

  /// The places of the counter; their number and order stay the same.
  final List<CounterSlot> counter;

  /// The urgent notice of this round, open or done, or one still open from a
  /// round before.
  final UrgentNotice? notice;

  /// The open complaints, the oldest first. They outlast the round.
  final List<ComplaintCase> complaints;

  /// The places of the gate; their number and order stay the same.
  final List<GateSlot> gate;

  /// What the round offers as reasons for refusing a request; empty as long as
  /// requests can't be refused.
  final List<RefusalReason> refusalReasons;

  /// What the round offers as reasons for [Decision.reject].
  final List<RejectionReason> rejectionReasons;

  /// Whether a signature is checked step by step at the workbench; otherwise
  /// the result appears at once (Spielregeln §13.3).
  final bool checksByHand;

  /// The one of this round while it is open and, once handed in, until the round
  /// ends. Null before it comes and when it was dismissed or time is up.
  final SideTaskView? sideTask;
}

/// The hints on a case (Spielregeln §6.4).
@MappableClass()
class Hints with HintsMappable {
  const Hints({required this.texts, required this.nextPrice});

  /// The levels bought so far, the first first; in German, from the server's
  /// catalog.
  final List<String> texts;

  /// What the next level costs, as a positive number; null after the last one.
  final int? nextPrice;
}

/// Buys the next level of the hints on a case or an urgent notice.
@MappableClass()
class BuyHintRequest with BuyHintRequestMappable {
  const BuyHintRequest({required this.caseId, required this.level});

  final String caseId;

  /// From 1. Refused as not possible unless it is the next one, so that two
  /// devices don't buy two.
  final int level;
}

/// One place at the counter. Without [request] the next one is on its way.
@MappableClass()
class CounterSlot with CounterSlotMappable {
  const CounterSlot({this.request, this.briefing, this.lastClosed});

  final RequestCase? request;

  /// A judged briefing case; it stays until the company closes it.
  final JudgedBriefing? briefing;

  /// What stood here until just now; null as soon as the next case is there.
  final ClosedCase? lastClosed;
}

/// A customer's request that is still open.
@MappableClass(includeCustomMappers: [DurationMapper()])
class RequestCase with RequestCaseMappable {
  const RequestCase({
    required this.id,
    required this.request,
    required this.briefing,
    required this.remaining,
    this.hints,
  });

  /// Random; nothing can be read from it.
  final String id;

  final CustomerRequest request;

  /// Whether this is a briefing case: it does not count and is explained as
  /// soon as it is judged (Spielregeln §7).
  final bool briefing;

  /// Time left until the deadline when the server answered. It stands still
  /// while the round is paused. Null for a briefing case, which has none.
  final Duration? remaining;

  /// Null for a briefing case.
  final Hints? hints;
}

/// What a customer has handed in.
@MappableClass()
class CustomerRequest with CustomerRequestMappable {
  const CustomerRequest({
    required this.coverLetter,
    required this.purpose,
    required this.customer,
    required this.hostName,
    required this.csrPem,
    required this.csrFileName,
    required this.csr,
  });

  final String coverLetter;
  final CertificatePurpose purpose;
  final CustomerFile customer;

  /// The name the cover letter asks for.
  final String hostName;
  final String csrPem;
  final String csrFileName;

  /// What the CSR asks for. Null as long as the round leaves reading it to XCA
  /// (Bildschirme §2.5).
  final CsrContent? csr;
}

/// What a CSR asks for. Facts only: nothing says whether it is allowed.
@MappableClass()
class CsrContent with CsrContentMappable {
  const CsrContent({
    required this.subject,
    required this.subjectAltNames,
    required this.basicConstraints,
    required this.keyUsage,
    required this.extendedKeyUsage,
  });

  final String subject;

  /// As in [CertificateDetails]; null for an extension not asked for.
  final List<String>? subjectAltNames;
  final BasicConstraints? basicConstraints;
  final List<String>? keyUsage;
  final List<String>? extendedKeyUsage;
}

@MappableClass()
class CustomerFile with CustomerFileMappable {
  const CustomerFile({
    required this.number,
    required this.name,
    required this.subtree,
  });

  final int number;
  final String name;

  /// This name and all names below it belong to the customer.
  final String subtree;
}

@MappableEnum()
enum CaseOutcome {
  /// The company has issued a certificate.
  issued,

  /// The company has refused the request.
  refused,

  /// The deadline has passed.
  expired,
}

@MappableClass()
class ClosedCase with ClosedCaseMappable {
  const ClosedCase({
    required this.id,
    required this.customerName,
    required this.outcome,
  });

  final String id;
  final String customerName;
  final CaseOutcome outcome;
}

/// A customer's key has been stolen (Spielregeln §8.2). There is no verdict on
/// it: it is done as soon as the company's published list has the serial number.
@MappableClass(includeCustomMappers: [DurationMapper()])
class UrgentNotice with UrgentNoticeMappable {
  const UrgentNotice({
    required this.id,
    required this.customerName,
    required this.hostName,
    required this.certificate,
    required this.sinceReceived,
    required this.revokedAfter,
    required this.revoked,
    this.hints,
  });

  /// Random; nothing can be read from it.
  final String id;

  final String customerName;
  final String hostName;

  /// The one to revoke.
  final CertificateDetails certificate;

  /// How much of the rounds' time had passed when the server answered.
  final Duration sinceReceived;

  /// How long the company took; null while the notice is open.
  final Duration? revokedAfter;

  /// Whether the number is on the published list now. A later list may lack it
  /// again although [revokedAfter] stays.
  final bool revoked;

  /// Null once the notice is done.
  final Hints? hints;
}

/// Why a request is refused at the counter (Spielregeln §5.3).
@MappableEnum()
enum RefusalReason { rights, notOwner, letterMismatch, namespace }

/// Refuses a request at the counter.
@MappableClass()
class RefuseRequestRequest with RefuseRequestRequestMappable {
  const RefuseRequestRequest({required this.caseId, required this.reason});

  final String caseId;

  /// One of [DeskView.refusalReasons].
  final RefusalReason reason;
}

/// Another company has rightly rejected a certificate of this one (Spielregeln
/// §6.3). It is answered as a request is, with a new certificate.
@MappableClass()
class ComplaintCase with ComplaintCaseMappable {
  const ComplaintCase({
    required this.id,
    required this.rejectedBy,
    required this.request,
    required this.certificate,
    required this.defects,
    required this.chain,
    required this.retryDefects,
    required this.revoked,
    required this.replaced,
  });

  /// Random; nothing can be read from it.
  final String id;

  /// The name of the company that rejected the certificate.
  final String rejectedBy;

  /// The one the certificate was issued for.
  final CustomerRequest request;

  /// The one complained about.
  final CertificateDetails certificate;

  /// What is wrong with [certificate]; in German, from the server's catalog.
  final List<String> defects;

  /// Of [certificate], as it was rejected.
  final ChainPicture chain;

  /// What is wrong with the replacement handed in last; empty if there was
  /// none yet.
  final List<String> retryDefects;

  /// Whether the company's published list has the serial number of
  /// [certificate]; null if that isn't asked for: before round 4, and if
  /// another CA than the company's present one has signed it.
  final bool? revoked;

  /// Whether a flawless replacement has been handed in. The complaint is closed
  /// unless [revoked] is still false.
  final bool replaced;
}

/// One place at the gate. Without [connection] the next one is on its way.
@MappableClass()
class GateSlot with GateSlotMappable {
  const GateSlot({this.connection, this.briefing, this.lastClosed});

  final ConnectionCase? connection;

  /// As [CounterSlot.briefing].
  final JudgedBriefing? briefing;

  /// What stood here until just now; null as soon as the next case is there.
  final ClosedConnection? lastClosed;
}

/// A customer wants to connect to [target]; the other side presents [chain].
@MappableClass(includeCustomMappers: [DurationMapper()])
class ConnectionCase with ConnectionCaseMappable {
  const ConnectionCase({
    required this.id,
    required this.target,
    required this.chain,
    required this.checks,
    required this.briefing,
    required this.remaining,
    this.hints,
  });

  /// Random; nothing can be read from it.
  final String id;

  /// The host name the customer wants to reach.
  final String target;

  /// Always two: the certificate of the other side and the one it sends along.
  final List<CertificateDetails> chain;

  /// The results of all signature checks so far, the oldest first.
  final List<SignatureCheck> checks;

  /// As for [RequestCase].
  final bool briefing;
  final Duration? remaining;
  final Hints? hints;
}

@MappableEnum()
enum GateOutcome { trusted, rejected, expired }

@MappableClass()
class ClosedConnection with ClosedConnectionMappable {
  const ClosedConnection({
    required this.id,
    required this.target,
    required this.outcome,
  });

  final String id;
  final String target;
  final GateOutcome outcome;
}

/// The verdicts at the gate.
@MappableEnum()
enum Decision { trust, reject }

/// Why a certificate is rejected at the gate (Spielregeln §5.3).
@MappableEnum()
enum RejectionReason {
  chain,
  signature,
  issuerNotCa,
  caRight,
  purpose,
  targetName,
  namespace,
  revoked,
}

@MappableClass()
class GateVerdictRequest with GateVerdictRequestMappable {
  const GateVerdictRequest({
    required this.caseId,
    required this.decision,
    this.reason,
  });

  final String caseId;
  final Decision decision;

  /// One of [DeskView.rejectionReasons] for [Decision.reject], else null.
  final RejectionReason? reason;
}

/// Where the certificate comes from whose key a signature is checked with.
@MappableEnum()
enum KeyOrigin { directory, sentAlong, itself }

/// Asks for the check of one signature.
@MappableClass()
class SignatureCheckRequest with SignatureCheckRequestMappable {
  const SignatureCheckRequest({
    required this.caseId,
    required this.certificate,
    required this.keyOrigin,
    required this.keyCertificate,
    required this.completed,
  });

  final String caseId;

  /// The fingerprint of the certificate in [ConnectionCase.chain] whose
  /// signature is checked.
  final String certificate;

  final KeyOrigin keyOrigin;

  /// The fingerprint of the certificate with the key.
  final String keyCertificate;

  /// Whether the result goes into [ConnectionCase.checks]. By hand that is only
  /// after both steps; who stops before has no result.
  final bool completed;
}

/// The values the workbench shows (Spielregeln §13.2). They state facts and
/// never whether to trust. All of them are hexadecimal without separators.
@MappableClass()
class SignatureSteps with SignatureStepsMappable {
  const SignatureSteps({
    required this.available,
    required this.signature,
    required this.digestOfContent,
    required this.digestFromSignature,
    required this.rawOpened,
    required this.matches,
  });

  /// False for any other method than SHA-256 with RSA (PKCS#1 v1.5): then there
  /// is only [matches].
  final bool available;

  final String signature;

  /// SHA-256 over the content.
  final String digestOfContent;

  /// Null if the key does not open the signature.
  final String? digestFromSignature;

  /// What the key makes of the signature, readable or not.
  final String rawOpened;

  final bool matches;
}

/// The result of one signature check, for the sentence of Spielregeln §13.2.
@MappableClass()
class SignatureCheck with SignatureCheckMappable {
  const SignatureCheck({
    required this.certificate,
    required this.certificateName,
    required this.keyOrigin,
    required this.keyCertificate,
    required this.keyName,
    required this.matches,
  });

  /// Fingerprints as in [SignatureCheckRequest].
  final String certificate;
  final String keyCertificate;

  /// The common names of the holders.
  final String certificateName;
  final String keyName;

  final KeyOrigin keyOrigin;
  final bool matches;
}

@MappableClass()
class IssueCertificateRequest with IssueCertificateRequestMappable {
  const IssueCertificateRequest({required this.caseId, required this.content});

  /// Of a request or a complaint.
  final String caseId;

  /// The bytes of the certificate file in Base64: files may be PEM or DER.
  final String content;
}

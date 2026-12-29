import 'package:dart_mappable/dart_mappable.dart';

import 'duration_mapper.dart';

part 'desk.mapper.dart';

/// What a customer wants a certificate for (Spielregeln §5.1).
@MappableEnum()
enum CertificatePurpose { tlsServer, tlsClient }

/// What a company works on during a round (Bildschirme §2.4).
///
/// Nothing here may tell whether a verdict was right (Architektur §8).
@MappableClass()
class DeskView with DeskViewMappable {
  const DeskView({required this.counter});

  /// The places of the counter; their number and order stay the same.
  final List<CounterSlot> counter;
}

/// One place at the counter. Without [request] the next one is on its way.
@MappableClass()
class CounterSlot with CounterSlotMappable {
  const CounterSlot({this.request, this.lastClosed});

  final RequestCase? request;

  /// What stood here until just now; null as soon as the next case is there.
  final ClosedCase? lastClosed;
}

/// A customer's request that is still open.
@MappableClass(includeCustomMappers: [DurationMapper()])
class RequestCase with RequestCaseMappable {
  const RequestCase({
    required this.id,
    required this.coverLetter,
    required this.purpose,
    required this.customer,
    required this.csrPem,
    required this.csrFileName,
    required this.remaining,
  });

  /// Random; nothing can be read from it.
  final String id;

  final String coverLetter;
  final CertificatePurpose purpose;
  final CustomerFile customer;
  final String csrPem;
  final String csrFileName;

  /// Time left until the deadline when the server answered. It stands still
  /// while the round is paused.
  final Duration remaining;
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

@MappableClass()
class IssueCertificateRequest with IssueCertificateRequestMappable {
  const IssueCertificateRequest({required this.caseId, required this.content});

  final String caseId;

  /// The bytes of the certificate file in Base64: files may be PEM or DER.
  final String content;
}

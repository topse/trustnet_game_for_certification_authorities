import 'package:dart_mappable/dart_mappable.dart';

import 'certificate.dart';

part 'onboarding.mapper.dart';

@MappableEnum()
enum OnboardingState {
  /// The company has to submit a CSR.
  open,

  /// The root has signed; the company has to import both certificates.
  signed,

  /// The company is operational.
  completed,
}

/// Where a company stands in its onboarding (Spielregeln §2).
@MappableClass()
class OnboardingView with OnboardingViewMappable {
  const OnboardingView({
    required this.state,
    required this.submissionPossible,
    required this.issued,
  });

  final OnboardingState state;

  /// Whether a CSR can be submitted or the import confirmed now. False in the
  /// lobby, at the end and, for a company that replaces its CA certificate,
  /// during a round.
  final bool submissionPossible;

  /// Only in [OnboardingState.signed].
  final IssuedCa? issued;
}

/// What the company downloads and imports into XCA.
@MappableClass()
class IssuedCa with IssuedCaMappable {
  const IssuedCa({
    required this.root,
    required this.certificate,
    required this.nameChanged,
  });

  final CertificateDetails root;
  final CertificateDetails certificate;

  /// The CSR asked for another name than the root has set.
  final bool nameChanged;
}

/// A file as the pupils chose it or a text they pasted.
@MappableClass()
class SubmitFileRequest with SubmitFileRequestMappable {
  const SubmitFileRequest(this.content);

  /// The bytes in Base64: files may be PEM or DER.
  final String content;
}

@MappableClass()
class ConfirmCaImportRequest with ConfirmCaImportRequestMappable {
  const ConfirmCaImportRequest(this.fingerprint);

  /// Of the CA certificate the company has imported: a teammate may have had
  /// another one signed meanwhile.
  final String fingerprint;
}

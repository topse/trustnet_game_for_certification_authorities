import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../certificate/certificate_actions.dart';
import '../certificate/certificate_texts.dart';
import '../certificate/certificate_view.dart';
import '../certificate/csr_view.dart';
import '../company/company_model.dart';
import '../directory/directory_texts.dart';
import '../revocation/revocation_list_view.dart';
import '../theme/theme.dart';
import '../widgets/copyable_area.dart';
import 'chain_picture_view.dart';
import 'settlement_texts.dart';

/// The right verdict with its explanation (Bildschirme.md §2.10 and §2.14).
class ResolutionText extends StatelessWidget {
  const ResolutionText({super.key, required this.resolution});

  final CaseResolution resolution;

  @override
  Widget build(BuildContext context) => CopyableArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          SettlementTexts.rightVerdict(resolution.rightVerdict),
          style: AppText.of(context).data,
        ),
        for (final paragraph in resolution.explanation) Text(paragraph),
      ],
    ),
  );
}

/// The chain picture, the certificate and the CSR of a case, as far as it has
/// them, with the deciding fields marked.
class CaseEvidence extends StatelessWidget {
  const CaseEvidence({
    super.key,
    required this.resolution,
    required this.company,
  });

  final CaseResolution resolution;
  final CompanyModel company;

  @override
  Widget build(BuildContext context) {
    final certificate = resolution.certificate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (resolution.chain case final chain?) ...[
          const Heading(SettlementTexts.chainTitle),
          ChainPictureView(
            picture: chain,
            onInspect: (inspected) => showCertificate(
              context,
              inspected,
              company,
              highlighted: inspected.fingerprint == certificate?.fingerprint
                  ? resolution.highlighted
                  : const {},
            ),
          ),
        ],
        if (resolution.revocationList case final list?) ...[
          const Heading(DirectoryTexts.revocationList),
          RevocationListView(
            list: list,
            highlighted: certificate?.serialNumber,
          ),
        ],
        if (certificate != null) ...[
          const Heading(CertificateTexts.title),
          CertificateView(
            certificate: certificate,
            highlighted: resolution.highlighted,
          ),
        ],
        if (resolution.csr case final csr?) ...[
          const Heading(CertificateTexts.csrTitle),
          CsrView(
            csr: csr,
            // The deciding fields are the certificate's where there is one.
            highlighted: certificate == null
                ? resolution.highlighted
                : const {},
          ),
        ],
      ],
    );
  }
}

/// Everything about why a case was to be judged as it was.
class CaseResolutionView extends StatelessWidget {
  const CaseResolutionView({
    super.key,
    required this.resolution,
    required this.company,
  });

  final CaseResolution resolution;
  final CompanyModel company;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      ResolutionText(resolution: resolution),
      CaseEvidence(resolution: resolution, company: company),
    ],
  );
}

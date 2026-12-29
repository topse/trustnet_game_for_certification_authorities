import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../company/company_model.dart';
import '../theme/theme.dart';
import '../widgets/close_when.dart';
import '../widgets/copyable_area.dart';
import 'certificate_texts.dart';
import 'certificate_view.dart';

/// What a CSR asks for, laid out like a certificate (Bildschirme.md §2.5). As
/// [CertificateView] it states facts and marks only where a case is resolved.
class CsrView extends StatelessWidget {
  const CsrView({
    super.key,
    required this.csr,
    this.highlighted = const {},
    this.excerpt = false,
  });

  final CsrContent csr;
  final Set<CertificateField> highlighted;

  /// Only the holder and the [highlighted] fields, side by side to save height:
  /// for the projection.
  final bool excerpt;

  @override
  Widget build(BuildContext context) {
    List<String> requested(List<String>? values) =>
        values == null || values.isEmpty
        ? const [CertificateTexts.notRequested]
        : values;
    final constraints = csr.basicConstraints;

    Widget? field(CertificateField id, String label, List<String> values) {
      final marked = highlighted.contains(id);
      if (excerpt && !marked && id != CertificateField.subject) return null;
      return LabelledValues(label, values, decisive: marked);
    }

    final fields = [
      ?field(CertificateField.subject, CertificateTexts.subject, [csr.subject]),
      ?field(
        CertificateField.subjectAltNames,
        CertificateTexts.requestedNames,
        requested(csr.subjectAltNames),
      ),
      ?field(
        CertificateField.basicConstraints,
        CertificateTexts.requestedBasicConstraints,
        [
          if (constraints == null)
            CertificateTexts.notRequested
          else
            CertificateTexts.constraints(constraints),
        ],
      ),
      ?field(CertificateField.keyUsage, CertificateTexts.requestedKeyUsage, [
        requested(csr.keyUsage).join(', '),
      ]),
      ?field(
        CertificateField.extendedKeyUsage,
        CertificateTexts.requestedExtendedKeyUsage,
        [requested(csr.extendedKeyUsage).join(', ')],
      ),
    ];
    return PaperSheet(
      child: CopyableArea(
        child: excerpt
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [for (final shown in fields) Expanded(child: shown)],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: fields,
              ),
      ),
    );
  }
}

/// Opens [CsrView] in a window of its own.
Future<void> showCsr(
  BuildContext context,
  CsrContent csr,
  CompanyModel company,
) => showDialog<void>(
  context: context,
  builder: (context) => _CsrDialog(csr: csr, company: company),
);

class _CsrDialog extends WatchingWidget {
  const _CsrDialog({required this.csr, required this.company});

  final CsrContent csr;
  final CompanyModel company;

  @override
  Widget build(BuildContext context) {
    closeRouteWhen(company, (company) => !company.joined);
    return AppDialog(
      title: CertificateTexts.csrTitle,
      maxWidth: 640,
      actions: [
        AppButton(
          label: CertificateTexts.close,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: CsrView(csr: csr),
    );
  }
}

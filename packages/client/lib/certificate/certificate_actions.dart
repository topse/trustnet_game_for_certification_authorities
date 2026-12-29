import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../company/company_model.dart';
import '../files/download.dart';
import '../theme/theme.dart';
import '../widgets/close_when.dart';
import 'certificate_texts.dart';
import 'certificate_view.dart';

/// Looking at a certificate and saving it as a file.
class CertificateActions extends StatelessWidget {
  const CertificateActions({
    super.key,
    required this.certificate,
    required this.fileName,
    required this.downloadLabel,
    required this.company,
    this.downloadFocus,
    this.onDownload,
    this.between = const [],
  });

  /// Further actions on this certificate, between the two.
  final List<Widget> between;

  /// The certificate window goes when this has no company any more.
  final CompanyModel company;
  final FocusNode? downloadFocus;
  final VoidCallback? onDownload;

  final CertificateDetails certificate;
  final String fileName;
  final String downloadLabel;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      AppButton.secondary(
        label: CertificateTexts.show,
        onPressed: () => showCertificate(context, certificate, company),
      ),
      ...between,
      AppButton.secondary(
        label: downloadLabel,
        icon: Icons.download,
        focusNode: downloadFocus,
        onPressed: () {
          onDownload?.call();
          downloadPem(fileName, certificate.pem);
        },
      ),
    ],
  );
}

/// Opens the certificate view in a window of its own.
Future<void> showCertificate(
  BuildContext context,
  CertificateDetails certificate,
  CompanyModel company, {
  Set<CertificateField> highlighted = const {},
  bool Function(CompanyModel company)? gone,
}) => showDialog<void>(
  context: context,
  builder: (context) => _CertificateDialog(
    certificate: certificate,
    company: company,
    highlighted: highlighted,
    gone: gone,
  ),
);

class _CertificateDialog extends WatchingWidget {
  const _CertificateDialog({
    required this.certificate,
    required this.company,
    required this.highlighted,
    required this.gone,
  });

  /// The window also goes when what it was opened from does.
  final bool Function(CompanyModel company)? gone;
  final Set<CertificateField> highlighted;

  final CertificateDetails certificate;
  final CompanyModel company;

  @override
  Widget build(BuildContext context) {
    closeRouteWhen(
      company,
      (company) => !company.joined || (gone?.call(company) ?? false),
    );
    return AppDialog(
      title: CertificateTexts.title,
      maxWidth: 640,
      actions: [
        AppButton(
          label: CertificateTexts.close,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: CertificateView(
        certificate: certificate,
        highlighted: highlighted,
      ),
    );
  }
}

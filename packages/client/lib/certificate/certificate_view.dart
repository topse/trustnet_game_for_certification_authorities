import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../files/file_texts.dart';
import '../files/pem_text.dart';
import '../theme/theme.dart';
import '../widgets/copyable_area.dart';
import 'certificate_texts.dart';

/// A certificate with all its fields in a fixed order (Bildschirme.md §2.11).
/// It states facts and neither judges nor highlights.
class CertificateView extends StatefulWidget {
  const CertificateView({super.key, required this.certificate});

  final CertificateDetails certificate;

  @override
  State<CertificateView> createState() => _CertificateViewState();
}

class _CertificateViewState extends State<CertificateView> {
  /// How often the PEM text was asked for; each request selects it anew.
  int _pemRequests = 0;

  @override
  Widget build(BuildContext context) {
    final certificate = widget.certificate;
    const absent = [CertificateTexts.absent];
    List<String> list(List<String>? values) =>
        values == null || values.isEmpty ? absent : values;
    final constraints = certificate.basicConstraints;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        PaperSheet(
          child: CopyableArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                _Field(CertificateTexts.subject, [certificate.subject]),
                _Field(CertificateTexts.issuer, [certificate.issuer]),
                _Field(CertificateTexts.serialNumber, [
                  certificate.serialNumber,
                ]),
                _Field(CertificateTexts.validity, [
                  CertificateTexts.from(
                    CertificateTexts.time(certificate.validFrom),
                  ),
                  CertificateTexts.until(
                    CertificateTexts.time(certificate.validUntil),
                  ),
                ]),
                _Field(
                  CertificateTexts.subjectAltNames,
                  list(certificate.subjectAltNames),
                ),
                _Field(CertificateTexts.basicConstraints, [
                  if (constraints == null)
                    CertificateTexts.absent
                  else
                    CertificateTexts.constraints(constraints),
                ]),
                _Field(CertificateTexts.keyUsage, [
                  list(certificate.keyUsage).join(', '),
                ]),
                _Field(CertificateTexts.extendedKeyUsage, [
                  list(certificate.extendedKeyUsage).join(', '),
                ]),
                // Belongs to CA certificates; shown wherever it occurs.
                if ((constraints?.isCa ?? false) ||
                    certificate.nameConstraints != null)
                  _Field(
                    CertificateTexts.nameConstraints,
                    list(certificate.nameConstraints),
                  ),
                _Field(CertificateTexts.keyIds, [
                  CertificateTexts.subjectKeyId(certificate.subjectKeyId),
                  CertificateTexts.authorityKeyId(certificate.authorityKeyId),
                ]),
                _Field(CertificateTexts.fingerprint, [certificate.fingerprint]),
              ],
            ),
          ),
        ),
        Wrap(
          children: [
            AppButton.secondary(
              label: FileTexts.showPem,
              onPressed: () => setState(() => _pemRequests++),
            ),
          ],
        ),
        if (_pemRequests > 0)
          PemText(key: ValueKey(_pemRequests), pem: certificate.pem),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.values);

  final String label;
  final List<String> values;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        for (final value in values)
          Text(value, style: AppText.of(context).data),
      ],
    ),
  );
}

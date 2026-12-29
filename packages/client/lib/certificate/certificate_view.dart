import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../files/pem_actions.dart';
import '../settlement/settlement_texts.dart';
import '../theme/theme.dart';
import '../widgets/copyable_area.dart';
import 'certificate_texts.dart';

/// A certificate with all its fields in a fixed order (Bildschirme.md §2.11).
/// It states facts and never judges; only where a case is resolved are the
/// [highlighted] fields marked.
class CertificateView extends StatelessWidget {
  const CertificateView({
    super.key,
    required this.certificate,
    this.highlighted = const {},
    this.excerpt = false,
  });

  final CertificateDetails certificate;
  final Set<CertificateField> highlighted;

  /// Only holder, issuer and the [highlighted] fields, without anything to
  /// operate: for the projection.
  final bool excerpt;

  @override
  Widget build(BuildContext context) {
    const absent = [CertificateTexts.absent];
    List<String> list(List<String>? values) =>
        values == null || values.isEmpty ? absent : values;
    final constraints = certificate.basicConstraints;

    Widget? field(CertificateField? id, String label, List<String> values) {
      final marked = highlighted.contains(id);
      final always =
          id == CertificateField.subject || id == CertificateField.issuer;
      if (excerpt && !marked && !always) return null;
      return LabelledValues(label, values, decisive: marked);
    }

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
                ?field(CertificateField.subject, CertificateTexts.subject, [
                  certificate.subject,
                ]),
                ?field(CertificateField.issuer, CertificateTexts.issuer, [
                  certificate.issuer,
                ]),
                ?field(
                  CertificateField.serialNumber,
                  CertificateTexts.serialNumber,
                  [certificate.serialNumber],
                ),
                ?field(CertificateField.validity, CertificateTexts.validity, [
                  CertificateTexts.from(
                    CertificateTexts.time(certificate.validFrom),
                  ),
                  CertificateTexts.until(
                    CertificateTexts.time(certificate.validUntil),
                  ),
                ]),
                ?field(
                  CertificateField.subjectAltNames,
                  CertificateTexts.subjectAltNames,
                  list(certificate.subjectAltNames),
                ),
                ?field(
                  CertificateField.basicConstraints,
                  CertificateTexts.basicConstraints,
                  [
                    if (constraints == null)
                      CertificateTexts.absent
                    else
                      CertificateTexts.constraints(constraints),
                  ],
                ),
                ?field(CertificateField.keyUsage, CertificateTexts.keyUsage, [
                  list(certificate.keyUsage).join(', '),
                ]),
                ?field(
                  CertificateField.extendedKeyUsage,
                  CertificateTexts.extendedKeyUsage,
                  [list(certificate.extendedKeyUsage).join(', ')],
                ),
                // Belongs to CA certificates; shown wherever it occurs.
                if ((constraints?.isCa ?? false) ||
                    certificate.nameConstraints != null)
                  ?field(
                    null,
                    CertificateTexts.nameConstraints,
                    list(certificate.nameConstraints),
                  ),
                ?field(null, CertificateTexts.keyIds, [
                  CertificateTexts.subjectKeyId(certificate.subjectKeyId),
                  CertificateTexts.authorityKeyId(certificate.authorityKeyId),
                ]),
                ?field(
                  CertificateField.fingerprint,
                  CertificateTexts.fingerprint,
                  [certificate.fingerprint],
                ),
              ],
            ),
          ),
        ),
        if (!excerpt) PemActions(pem: certificate.pem),
      ],
    );
  }
}

/// One field of a certificate or a CSR.
class LabelledValues extends StatelessWidget {
  const LabelledValues(
    this.label,
    this.values, {
    super.key,
    this.decisive = false,
  });

  final String label;
  final List<String> values;

  /// Marks the field a resolved case depends on.
  final bool decisive;

  @override
  Widget build(BuildContext context) {
    final field = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          for (final value in values)
            Text(value, style: AppText.of(context).data),
        ],
      ),
    );
    return decisive
        ? Highlight(label: SettlementTexts.decisive, child: field)
        : field;
  }
}

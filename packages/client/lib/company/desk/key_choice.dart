import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../certificate/certificate_names.dart';
import '../../server/api_client.dart';
import '../../theme/theme.dart';
import '../../widgets/close_when.dart';
import '../company_texts.dart';
import 'desk_model.dart';
import 'desk_texts.dart';

/// The certificate whose key a signature is checked with, and where it is from.
typedef KeyChoice = ({KeyOrigin origin, CertificateDetails certificate});

/// Asks against which certificate to check the signature of [certificate].
Future<KeyChoice?> chooseKey(
  BuildContext context, {
  required DeskModel desk,
  required CertificateDetails certificate,
  required List<CertificateDetails> chain,
}) => showDialog<KeyChoice>(
  context: context,
  builder: (context) =>
      _KeyChoiceDialog(desk: desk, certificate: certificate, chain: chain),
);

class _KeyChoiceDialog extends WatchingStatefulWidget {
  const _KeyChoiceDialog({
    required this.desk,
    required this.certificate,
    required this.chain,
  });

  final DeskModel desk;
  final CertificateDetails certificate;
  final List<CertificateDetails> chain;

  @override
  State<_KeyChoiceDialog> createState() => _KeyChoiceDialogState();
}

class _KeyChoiceDialogState extends State<_KeyChoiceDialog> {
  late Future<DirectoryView> _directory = widget.desk.company.directory();

  void _choose(KeyOrigin origin, CertificateDetails certificate) =>
      Navigator.of(context)
          .pop<KeyChoice>((origin: origin, certificate: certificate));

  @override
  Widget build(BuildContext context) {
    final desk = widget.desk;
    watch(desk);
    closeRouteWhen(desk.company, (company) => !company.joined);
    // Nothing can be checked then; the choice stays to be read.
    final blocked = desk.paused
        ? DeskTexts.gatePaused
        : desk.openCase == null
        ? DeskTexts.goneRoundOver
        : desk.openCaseGone
        ? DeskTexts.gone
        : null;
    Widget option(KeyOrigin origin, CertificateDetails certificate) =>
        AppButton.secondary(
          label: commonName(certificate.subject),
          semanticLabel: DeskTexts.keyOption(
            commonName(certificate.subject),
            origin,
          ),
          onPressed: blocked == null
              ? () => _choose(origin, certificate)
              : null,
        );
    return AppDialog(
      title: DeskTexts.chooseKey,
      actions: [
        AppButton.secondary(
          label: DeskTexts.cancel,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (blocked != null) InlineMessage.notice(blocked),
          const Heading(DeskTexts.fromDirectory),
          FutureBuilder(
            future: _directory,
            builder: (context, snapshot) => switch (snapshot) {
              AsyncSnapshot(connectionState: ConnectionState.waiting) =>
                const Text(DeskTexts.loading),
              AsyncSnapshot(:final data?) => Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  option(KeyOrigin.directory, data.root),
                  for (final entry in data.companies)
                    option(KeyOrigin.directory, entry.certificate),
                ],
              ),
              AsyncSnapshot(:final error) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  InlineMessage.error(
                    CompanyTexts.failure(
                      error is ApiException
                          ? error
                          : const NoConnectionException(),
                    ),
                  ),
                  AppButton.secondary(
                    label: DeskTexts.retry,
                    onPressed: () => setState(() {
                      _directory = desk.company.directory();
                    }),
                  ),
                ],
              ),
            },
          ),
          const Heading(DeskTexts.sentAlong),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final other in widget.chain)
                if (other.fingerprint != widget.certificate.fingerprint)
                  option(KeyOrigin.sentAlong, other),
            ],
          ),
          const Heading(DeskTexts.itself),
          option(KeyOrigin.itself, widget.certificate),
        ],
      ),
    );
  }
}

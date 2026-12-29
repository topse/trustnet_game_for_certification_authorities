import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../certificate/certificate_actions.dart';
import '../company/company_model.dart';
import '../settlement/chain_picture_view.dart';
import '../theme/theme.dart';
import '../widgets/copyable_area.dart';
import 'break_in_report_view.dart';

/// The explanation below a solved board, with the chain where there is one.
class SideTaskExplanation extends StatelessWidget {
  const SideTaskExplanation({
    super.key,
    required this.resolution,
    required this.company,
    this.roundOver = false,
  });

  final SideTaskResolution resolution;
  final CompanyModel company;
  final bool roundOver;

  @override
  Widget build(BuildContext context) => switch (resolution.breakIn) {
    final report? => BreakInReportView(
      report: report,
      explanation: resolution.explanation,
      company: company,
      roundOver: roundOver,
    ),
    null => _Explanation(resolution: resolution, company: company),
  };
}

class _Explanation extends StatelessWidget {
  const _Explanation({required this.resolution, required this.company});

  final SideTaskResolution resolution;
  final CompanyModel company;

  @override
  Widget build(BuildContext context) => PaperSheet(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CopyableArea(child: Text(resolution.explanation)),
        if (resolution.chain case final chain?)
          ChainPictureView(
            picture: chain,
            onInspect: (certificate) =>
                showCertificate(context, certificate, company),
          ),
      ],
    ),
  );
}

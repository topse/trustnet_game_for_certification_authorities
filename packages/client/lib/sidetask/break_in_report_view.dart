import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../certificate/certificate_actions.dart';
import '../company/company_model.dart';
import '../settlement/chain_picture_view.dart';
import '../theme/theme.dart';
import '../widgets/copyable_area.dart';
import 'side_task_texts.dart';

/// Both sides of a break-in: the own attack and the own defence.
class BreakInReportView extends StatelessWidget {
  const BreakInReportView({
    super.key,
    required this.report,
    required this.explanation,
    required this.company,
    required this.roundOver,
  });

  final BreakInReport report;
  final String explanation;
  final CompanyModel company;

  /// What is still open stays so.
  final bool roundOver;

  /// Room for both fields side by side, the chain still in one line.
  static const _wide = 900.0;

  @override
  Widget build(BuildContext context) {
    final own = report.ownAttack;
    final attack = _Field(
      title: SideTaskTexts.ownAttack,
      children: [
        if (own == null)
          const Text(SideTaskTexts.onlyDefended)
        else ...[
          Text(SideTaskTexts.against(own.target)),
          Text(SideTaskTexts.attackName(own.attack)),
          Semantics(
            container: true,
            liveRegion: true,
            child: switch (own.gotThrough) {
              true => const Heading(SideTaskTexts.gotThrough),
              false => const Heading(SideTaskTexts.fendedOff),
              null when roundOver => const Text(SideTaskTexts.endedFirst),
              null => const Heading(SideTaskTexts.stillRunning),
            },
          ),
        ],
      ],
    );
    final defence = _Field(
      title: SideTaskTexts.ownDefence,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: switch (report.repelled) {
            true => const Stamp.right(SideTaskTexts.repelledStamp),
            false => const Stamp.wrong(SideTaskTexts.breachedStamp),
            null => const Text(SideTaskTexts.endedFirst),
          },
        ),
        Text(SideTaskTexts.attackName(report.attack)),
        ChainPictureView(
          picture: report.chain,
          onInspect: (certificate) =>
              showCertificate(context, certificate, company),
        ),
        CopyableArea(child: Text(explanation)),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        return constraints.maxWidth >= _wide * scale
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Expanded(child: attack),
                  Expanded(flex: 3, child: defence),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [attack, defence],
              );
      },
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: PaperSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [Heading(title), ...children],
      ),
    ),
  );
}

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../settlement/case_resolution_view.dart';
import '../../settlement/settlement_texts.dart';
import '../../theme/theme.dart';
import '../company_texts.dart';
import 'case_view.dart';
import 'desk_model.dart';
import 'desk_texts.dart';

/// The resolution of a briefing case, right after the verdict
/// (Bildschirme.md §2.10).
class BriefingCaseView extends StatelessWidget {
  const BriefingCaseView({super.key, required this.desk, required this.judged});

  final DeskModel desk;
  final JudgedBriefing judged;

  @override
  Widget build(BuildContext context) {
    final failure = desk.failure(judged.id);
    final verdict = switch (judged.verdict) {
      Verdict.issued => CompanyTexts.youIssued,
      Verdict.refused => CompanyTexts.youRefused(switch (judged.refusalReason) {
        final reason? => DeskTexts.refusalReason(reason),
        null => null,
      }),
      Verdict.trusted => DeskTexts.judged(judged.subject, Decision.trust),
      Verdict.rejected => CompanyTexts.youRejected(switch (judged.reason) {
        final reason? => DeskTexts.reason(reason),
        null => null,
      }),
      // Briefing cases have no urgent notices.
      Verdict.revoked => DeskTexts.revokedStamp,
      Verdict.expired => DeskTexts.expired,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        BackToDesk(desk, autofocus: false),
        AppWindow(
          title: '${DeskTexts.briefingCase} · ${judged.subject}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Semantics(
                container: true,
                liveRegion: true,
                child: Wrap(
                  children: [
                    if (judged.right)
                      const Stamp.right(SettlementTexts.right)
                    else
                      const Stamp.wrong(SettlementTexts.notRight),
                  ],
                ),
              ),
              Text(verdict),
              ResolutionText(resolution: judged.resolution),
              if (judged.checklist.isNotEmpty) ...[
                const Heading(DeskTexts.checklist),
                for (final item in judged.checklist)
                  MergeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Icon(
                          item.passed ? Icons.check : Icons.close,
                          semanticLabel: item.passed
                              ? DeskTexts.passed
                              : DeskTexts.failed,
                        ),
                        Expanded(child: Text(item.text)),
                      ],
                    ),
                  ),
              ],
              Wrap(
                children: [
                  AppButton(
                    label: DeskTexts.proceed,
                    autofocus: true,
                    onPressed: desk.company.busy
                        ? null
                        : () => desk.closeBriefing(judged.id),
                  ),
                ],
              ),
              if (failure != null)
                InlineMessage.error(DeskTexts.failure(failure)),
            ],
          ),
        ),
        // Its headings and lines need paper under them.
        if (judged.resolution.chain != null ||
            judged.resolution.certificate != null ||
            judged.resolution.csr != null ||
            judged.resolution.revocationList != null)
          PaperSheet(
            child: CaseEvidence(
              resolution: judged.resolution,
              company: desk.company,
            ),
          ),
      ],
    );
  }
}

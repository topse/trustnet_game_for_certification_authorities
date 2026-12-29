import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../theme/theme.dart';
import '../widgets/centered_page.dart';
import '../widgets/close_when.dart';
import '../widgets/connection_lost.dart';
import '../widgets/copyable_area.dart';
import 'company_model.dart';
import 'company_texts.dart';

/// The order issued for a round, on its own sheet (Bildschirme.md §5.5).
class BriefingSheet extends StatelessWidget {
  const BriefingSheet(this.briefing, {super.key});

  final Briefing briefing;

  @override
  Widget build(BuildContext context) => PaperSheet(
    child: CopyableArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Heading(CompanyTexts.briefingNumber(briefing.round)),
          const Divider(),
          Text(briefing.topic, style: AppText.of(context).number),
          Text(briefing.principle),
          for (final section in briefing.sections) ...[
            Semantics(
              header: true,
              child: Text(section.heading, style: AppText.of(context).data),
            ),
            Text(section.text),
          ],
        ],
      ),
    ),
  );
}

/// All briefings so far, the newest first (Bildschirme.md §2.13).
class BriefingsPage extends WatchingWidget {
  const BriefingsPage({super.key, required this.company});

  final CompanyModel company;

  @override
  Widget build(BuildContext context) {
    watch(company);
    closeRouteWhen(company, (company) => !company.joined);
    void close() => Navigator.of(context).pop();
    final briefings = company.feed.data?.company?.briefings ?? const [];

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
      child: TopAlignedPage(
        header: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            if (company.feed.connectionLost) const ConnectionLost(),
            Bevel(
              padding: const EdgeInsets.all(8),
              child: Wrap(
                children: [
                  AppButton(
                    label: CompanyTexts.closeBriefings,
                    autofocus: true,
                    onPressed: close,
                  ),
                ],
              ),
            ),
          ],
        ),
        child: AppWindow(
          title: CompanyTexts.briefings,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              if (briefings.isEmpty) const Text(CompanyTexts.noBriefings),
              for (final briefing in briefings.reversed)
                BriefingSheet(briefing),
            ],
          ),
        ),
      ),
    );
  }
}

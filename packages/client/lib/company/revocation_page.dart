import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watch_it/watch_it.dart';

import '../files/file_input.dart';
import '../revocation/revocation_list_view.dart';
import '../theme/theme.dart';
import '../widgets/centered_page.dart';
import '../widgets/close_when.dart';
import '../widgets/connection_lost.dart';
import '../widgets/copyable_area.dart';
import 'company_texts.dart';
import 'desk/desk_texts.dart';
import 'desk/reason_choice.dart';
import 'revocation_model.dart';
import 'xca_language.dart';

/// Opens "Sperrliste veröffentlichen" above the current view, which keeps what
/// was entered there.
void openRevocationPage(
  BuildContext context,
  RevocationModel model,
  XcaLanguageModel xca,
) {
  // What was said last time is not about this visit.
  model.reset();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => RevocationPage(model: model, xca: xca),
    ),
  );
}

/// Publishing the company's revocation list (Bildschirme.md §2.8).
class RevocationPage extends WatchingWidget {
  const RevocationPage({super.key, required this.model, required this.xca});

  final RevocationModel model;
  final XcaLanguageModel xca;

  @override
  Widget build(BuildContext context) {
    watch(model);
    watch(model.company);
    final language = watch(xca).language;
    final done = createOnce(GlobalKey.new, dispose: (_) {});
    closeRouteWhen(model.company, (company) => !company.joined);
    void close() => Navigator.of(context).pop();
    final company = model.company.feed.data?.company;
    final list = company?.revocationList;
    final error = model.held
        ? DeskTexts.heldBusy
        : model.fileTooLarge
        ? CompanyTexts.listTooLarge
        : switch (model.failure) {
            final failure? => CompanyTexts.publishingFailure(failure),
            null => null,
          };

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
      child: TopAlignedPage(
        header: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            if (model.company.feed.connectionLost) const ConnectionLost(),
            Bevel(
              padding: const EdgeInsets.all(8),
              child: Wrap(
                children: [
                  AppButton.secondary(
                    label: CompanyTexts.closePublishing,
                    autofocus: true,
                    onPressed: close,
                  ),
                ],
              ),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            AppWindow(
              title: CompanyTexts.publishList,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (company?.canPublishRevocationList ?? false) ...[
                    const Heading(CompanyTexts.publishingHelp),
                    XcaLanguageSwitch(xca),
                    CopyableArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          for (final step in CompanyTexts.publishingSteps(
                            language,
                          ))
                            Text(step),
                        ],
                      ),
                    ),
                    FileInput(
                      pasted: model.pasted,
                      textLabel: CompanyTexts.publishListPasteLabel,
                      busy: model.company.busy,
                      error: error,
                      onFile: (bytes) async {
                        await model.submit(bytes);
                        if (model.published) reveal(done);
                      },
                    ),
                    if (model.published)
                      KeyedSubtree(
                        key: done,
                        child: const InlineMessage.done(
                          CompanyTexts.listPublished,
                        ),
                      ),
                  ] else
                    const Text(CompanyTexts.publishingNotYet),
                ],
              ),
            ),
            AppWindow(
              title: CompanyTexts.ownList,
              child: list == null
                  ? const Text(CompanyTexts.noOwnList)
                  : RevocationListView(list: list),
            ),
          ],
        ),
      ),
    );
  }
}

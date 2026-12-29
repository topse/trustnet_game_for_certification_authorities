import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../theme/theme.dart';
import '../../widgets/centered_page.dart';
import '../../widgets/close_when.dart';
import '../../widgets/connection_lost.dart';
import '../xca_language.dart';
import 'tutorial_list.dart';
import 'tutorial_model.dart';
import 'tutorial_texts.dart';

/// Opens the tutorial with its stations above the page of the time between the
/// rounds.
void openTutorialPage(
  BuildContext context,
  TutorialModel model,
  XcaLanguageModel xca,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) => _TutorialPage(model: model, xca: xca),
  ),
);

class _TutorialPage extends WatchingWidget {
  const _TutorialPage({required this.model, required this.xca});

  final TutorialModel model;
  final XcaLanguageModel xca;

  @override
  Widget build(BuildContext context) {
    watch(model.company);
    // Back in the state Tutorial the page below is the tutorial itself.
    closeRouteWhen(model.company, (company) {
      final view = company.feed.data?.company;
      return view?.tutorial == null || view?.game.state == GameState.tutorial;
    });
    final company = model.company.feed.data?.company;
    final tutorial = company?.tutorial;
    void close() => Navigator.of(context).pop();
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
      child: TopAlignedPage(
        header: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (model.company.feed.connectionLost) const ConnectionLost(),
            Bevel(
              padding: const EdgeInsets.all(8),
              child: Wrap(
                children: [
                  AppButton.secondary(
                    label: TutorialTexts.back,
                    icon: Icons.arrow_back,
                    autofocus: true,
                    onPressed: close,
                  ),
                ],
              ),
            ),
          ],
        ),
        child: company == null || tutorial == null
            ? const SizedBox.shrink()
            : TutorialList(
                model: model,
                company: company,
                tutorial: tutorial,
                xca: xca,
                embedsOnboarding: false,
              ),
      ),
    );
  }
}

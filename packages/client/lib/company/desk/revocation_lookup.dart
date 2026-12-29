import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../directory/directory_loader.dart';
import '../../directory/directory_texts.dart';
import '../../revocation/revocation_list_view.dart';
import '../../theme/theme.dart';
import '../../widgets/close_when.dart';
import '../company_texts.dart';
import 'desk_model.dart';
import 'desk_texts.dart';

/// "Sperrliste abrufen" at the gate (Bildschirme.md §2.9): the list of any
/// company of the directory, as it was when asked for. It never relates it to
/// what is presented.
class RevocationLookup extends StatelessWidget {
  const RevocationLookup({super.key, required this.desk, required this.caseId});

  final DeskModel desk;
  final String caseId;

  Future<void> _fetch(BuildContext context) async {
    final entry = await showDialog<DirectoryEntry>(
      context: context,
      builder: (context) => _CompanyChoice(desk: desk),
    );
    if (entry != null) desk.keepLookup(caseId, entry);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Wrap(
        children: [
          AppButton.secondary(
            label: DeskTexts.fetchRevocationList,
            onPressed: desk.openCaseGone ? null : () => _fetch(context),
          ),
        ],
      ),
      if (desk.lookup(caseId) case (:final entry, :final at))
        PaperSheet(
          child: Semantics(
            container: true,
            liveRegion: true,
            explicitChildNodes: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text(
                  DeskTexts.revocationListOf(entry.name),
                  style: AppText.of(context).number,
                ),
                Text(DeskTexts.fetchedAt(at)),
                if (entry.revocationList case final list?)
                  RevocationListView(key: ValueKey(entry.namespace), list: list)
                else
                  const Text(DirectoryTexts.noRevocationList),
                Wrap(
                  children: [
                    AppButton.secondary(
                      label: DeskTexts.fetchAgain,
                      icon: Icons.refresh,
                      onPressed: desk.openCaseGone || desk.lookingUp(caseId)
                          ? null
                          : () => desk.lookUpAgain(caseId),
                    ),
                  ],
                ),
                if (desk.lookupFailure(caseId) case final failure?)
                  InlineMessage.error(CompanyTexts.failure(failure)),
              ],
            ),
          ),
        ),
    ],
  );
}

/// As the choice of a key, it stays to be read once nothing can be chosen.
class _CompanyChoice extends WatchingWidget {
  const _CompanyChoice({required this.desk});

  final DeskModel desk;

  @override
  Widget build(BuildContext context) {
    watch(desk);
    closeRouteWhen(desk.company, (company) => !company.joined);
    // Looking up is allowed in a pause, unlike checking.
    final blocked = desk.openCase == null
        ? DeskTexts.goneRoundOver
        : desk.openCaseGone
        ? DeskTexts.gone
        : null;
    return AppDialog(
      title: DeskTexts.whoseRevocationList,
      actions: [
        AppButton.secondary(
          label: DeskTexts.cancel,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (blocked != null) InlineMessage.notice(blocked),
          DirectoryLoader(
            company: desk.company,
            builder: (directory) => directory.companies.isEmpty
                ? const Text(DirectoryTexts.noCompanies)
                : Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final entry in directory.companies)
                        AppButton.secondary(
                          label: entry.name,
                          onPressed: blocked == null
                              ? () => Navigator.of(context).pop(entry)
                              : null,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

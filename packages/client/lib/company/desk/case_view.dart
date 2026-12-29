import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../files/file_input.dart';
import '../../files/pem_actions.dart';
import '../../server/api_client.dart';
import '../../theme/theme.dart';
import '../../widgets/copyable_area.dart';
import '../xca_language.dart';
import 'desk_model.dart';
import 'desk_texts.dart';

/// A customer's request with the way to issue its certificate
/// (Bildschirme.md §2.5).
class CaseView extends WatchingWidget {
  const CaseView({
    super.key,
    required this.desk,
    required this.request,
    required this.companyName,
    required this.xca,
  });

  final DeskModel desk;
  final RequestCase request;
  final String companyName;
  final XcaLanguageModel xca;

  @override
  Widget build(BuildContext context) {
    final language = watch(xca).language;
    final gone = desk.openCaseGone;
    final busy = desk.company.busy || desk.paused || gone;
    final pasted = desk.pasted(request.id);
    final customer = request.customer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Wrap(
          children: [
            AppButton.secondary(
              label: DeskTexts.back,
              icon: Icons.arrow_back,
              autofocus: true,
              onPressed: desk.close,
            ),
          ],
        ),
        if (gone) InlineMessage.notice(_whyGone(pasted.text.isNotEmpty)),
        Folder(
          tab: DeskTexts.folder(customer.name),
          child: CopyableArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                const Heading(DeskTexts.coverLetter),
                Text(request.coverLetter),
                const Divider(),
                Heading(DeskTexts.customerFile(customer.number)),
                Text(DeskTexts.customer(customer.name)),
                Text(DeskTexts.registeredNames(customer.subtree)),
              ],
            ),
          ),
        ),
        AppWindow(
          title: DeskTexts.csr,
          child: PemActions(
            // What was shown belongs to this request.
            key: ValueKey(request.id),
            pem: request.csrPem,
            download: (
              label: DeskTexts.downloadCsr,
              fileName: request.csrFileName,
            ),
          ),
        ),
        AppWindow(
          title: DeskTexts.issue,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (desk.paused) const InlineMessage.notice(DeskTexts.paused),
              Wrap(
                children: [
                  AppButton.secondary(
                    label: DeskTexts.signingHelp,
                    icon: desk.helpShown
                        ? Icons.expand_less
                        : Icons.expand_more,
                    onPressed: desk.toggleHelp,
                  ),
                ],
              ),
              if (desk.helpShown) ...[
                XcaLanguageSwitch(xca),
                CopyableArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      for (final step in DeskTexts.signingSteps(
                        companyName,
                        request.purpose,
                        language,
                      ))
                        Text(step),
                    ],
                  ),
                ),
              ],
              FileInput(
                key: ValueKey(request.id),
                pasted: pasted,
                textLabel: DeskTexts.pasteLabel,
                busy: busy,
                error: _error(gone: gone),
                onFile: desk.submit,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// What is said at the input about the last file.
  String? _error({required bool gone}) {
    final failure = desk.failure(request.id);
    final warning = switch (failure) {
      RefusedException(code: ApiErrorCode.containsPrivateKey) => true,
      _ => false,
    };
    return switch (desk.hold(request.id)) {
      Hold.paused => DeskTexts.heldPaused,
      Hold.busy => DeskTexts.heldBusy,
      Hold.gone => DeskTexts.heldGone,
      // Once the case is gone, the message above says the rest.
      null when gone && !warning => null,
      null when desk.tooLarge(request.id) => DeskTexts.fileTooLarge,
      null => failure == null ? null : DeskTexts.failure(failure),
    };
  }

  String _whyGone(bool entered) {
    final why = switch (desk.openOutcome) {
      CaseOutcome.issued when desk.openUnanswered => DeskTexts.goneArrived,
      CaseOutcome.issued => DeskTexts.goneIssued,
      CaseOutcome.expired => DeskTexts.goneExpired,
      null when !desk.roundRunning => DeskTexts.goneRoundOver,
      null => DeskTexts.gone,
    };
    return entered && !desk.openUnanswered
        ? '$why ${DeskTexts.notHandedIn}'
        : why;
  }
}

/// The time left for the open case. It stands below the header, so that it
/// stays in sight down to the upload.
class CaseDeadline extends WatchingWidget {
  const CaseDeadline({super.key, required this.desk, required this.request});

  final DeskModel desk;
  final RequestCase request;

  @override
  Widget build(BuildContext context) {
    final remaining = watch(desk.countdown(request.id)!).value!;
    final urgent = desk.urgent.containsKey(request.id);
    return UrgentFrame(
      urgent: urgent,
      child: Bevel(
        padding: const EdgeInsets.all(8),
        child: Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(DeskTexts.deadline(request.customer.name)),
            Counter(remaining),
            UrgentMark(urgent: urgent, label: DeskTexts.lastMinute),
          ],
        ),
      ),
    );
  }
}

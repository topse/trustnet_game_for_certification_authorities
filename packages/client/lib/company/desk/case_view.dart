import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../certificate/certificate_actions.dart';
import '../../certificate/certificate_texts.dart';
import '../../certificate/csr_view.dart';
import '../../files/file_input.dart';
import '../../files/pem_actions.dart';
import '../../server/api_client.dart';
import '../../settlement/chain_picture_view.dart';
import '../../settlement/settlement_texts.dart';
import '../../theme/theme.dart';
import '../../widgets/copyable_area.dart';
import '../company_model.dart';
import '../company_texts.dart';
import '../xca_language.dart';
import 'desk_model.dart';
import 'desk_texts.dart';
import 'hint_section.dart';
import 'reason_choice.dart';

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
    final gone = desk.openCaseGone;
    final goneNotice = createOnce(GlobalKey.new, dispose: (_) {});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        BackToDesk(desk),
        if (gone)
          KeyedSubtree(
            key: goneNotice,
            child: InlineMessage.notice(_whyGone()),
          ),
        if (request.briefing)
          const InlineMessage.notice(DeskTexts.briefingHint),
        RequestPapers(
          id: request.id,
          request: request.request,
          tab: DeskTexts.folder(request.request.customer.name),
          company: desk.company,
        ),
        if (request.hints case final hints?)
          HintSection(desk: desk, id: request.id, hints: hints),
        _IssueWindow(
          desk: desk,
          id: request.id,
          purpose: request.request.purpose,
          companyName: companyName,
          xca: xca,
          error: _fileError(desk, request.id, gone: gone),
          refusal: desk.refusalReasons.isEmpty
              ? null
              : _Refusal(desk: desk, id: request.id, goneNotice: goneNotice),
        ),
      ],
    );
  }

  String _whyGone() {
    final why = switch (desk.openOutcome) {
      CaseOutcome.issued when desk.openUnanswered => DeskTexts.goneArrived,
      CaseOutcome.issued => DeskTexts.goneIssued,
      CaseOutcome.refused => DeskTexts.goneRefused,
      CaseOutcome.expired => DeskTexts.goneExpired,
      null => DeskTexts.gone,
    };
    return _withUnsent(desk, why);
  }
}

/// A complaint about a certificate with the way to replace it
/// (Bildschirme.md §2.6).
class ComplaintView extends WatchingWidget {
  const ComplaintView({
    super.key,
    required this.desk,
    required this.complaint,
    required this.companyName,
    required this.xca,
    required this.onPublish,
  });

  /// Leads to publishing the revocation list.
  final VoidCallback onPublish;

  final DeskModel desk;
  final ComplaintCase complaint;
  final String companyName;
  final XcaLanguageModel xca;

  @override
  Widget build(BuildContext context) {
    final gone = desk.openCaseGone;
    final id = complaint.id;
    final request = complaint.request;
    final retry = complaint.retryDefects;
    // Publishing may have closed the complaint, here or on the partner's
    // device; what was last seen of it doesn't know that yet.
    final listed = desk.listed(complaint.certificate.serialNumber);
    final replaced = complaint.replaced || (gone && listed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        BackToDesk(desk),
        if (gone)
          InlineMessage.notice(_withUnsent(desk, DeskTexts.goneComplaint)),
        PaperSheet(
          child: CopyableArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    DeskTexts.complaintHeading(
                      complaint.rejectedBy,
                      request.hostName,
                    ),
                    style: AppText.of(context).data,
                  ),
                ),
                const Divider(),
                const Heading(DeskTexts.defects),
                for (final defect in complaint.defects)
                  Text(DeskTexts.defect(defect)),
              ],
            ),
          ),
        ),
        if (complaint.revoked case final revoked?)
          _Revoking(
            key: const ValueKey('revoking'),
            complaint: complaint,
            revoked: revoked || listed,
            replaced: replaced,
            onPublish: onPublish,
          ),
        // Directly on the page background.
        DefaultTextStyle.merge(
          style: const TextStyle(color: Palette.edgeLight),
          child: const Heading(DeskTexts.originalRequest),
        ),
        RequestPapers(
          id: id,
          request: request,
          tab: DeskTexts.complaintFolder(request.customer.name),
          company: desk.company,
        ),
        AppWindow(
          title: DeskTexts.complainedCertificate,
          child: CertificateActions(
            certificate: complaint.certificate,
            fileName: '${request.hostName}.crt',
            downloadLabel: DeskTexts.downloadCertificate,
            company: desk.company,
          ),
        ),
        AppWindow(
          title: SettlementTexts.chainTitle,
          child: ChainPictureView(
            picture: complaint.chain,
            onInspect: (certificate) =>
                showCertificate(context, certificate, desk.company),
          ),
        ),
        // Once the replacement is accepted, there is nothing to hand in.
        if (!replaced)
          _IssueWindow(
            desk: desk,
            id: id,
            purpose: request.purpose,
            companyName: companyName,
            xca: xca,
            error:
                _fileError(desk, id, gone: gone) ??
                // Not while the next one is on its way, so that the answer is
                // brought into view even if it is the same.
                (retry.isEmpty || gone || desk.submitting(id)
                    ? null
                    : DeskTexts.retryRejected(retry)),
          ),
      ],
    );
  }
}

/// What a complaint asks for from round 4 on, and how far it is.
class _Revoking extends StatefulWidget {
  const _Revoking({
    super.key,
    required this.complaint,
    required this.revoked,
    required this.replaced,
    required this.onPublish,
  });

  final ComplaintCase complaint;
  final bool revoked;
  final bool replaced;
  final VoidCallback onPublish;

  @override
  State<_Revoking> createState() => _RevokingState();
}

class _RevokingState extends State<_Revoking> {
  final _focus = FocusNode();
  final _missing = GlobalKey();
  bool _focused = false;

  /// The upload further down goes once the replacement is accepted; what is
  /// still missing is said up here.
  @override
  void didUpdateWidget(_Revoking old) {
    super.didUpdateWidget(old);
    if (old.replaced || !widget.replaced || widget.revoked) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focus.requestFocus();
      // The whole part can be taller than the window, so it is what is
      // missing that has to be seen, whether it lies above or below.
      final missing = _missing.currentContext;
      if (missing == null) return;
      for (final policy in const [
        ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ]) {
        Scrollable.ensureVisible(missing, alignmentPolicy: policy);
      }
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _focus,
    skipTraversal: true,
    onFocusChange: (_) => setState(() => _focused = _focus.hasPrimaryFocus),
    child: FocusRing(visible: _focused, child: _content(context)),
  );

  Widget _content(BuildContext context) {
    final complaint = widget.complaint;
    final revoked = widget.revoked;
    final replaced = widget.replaced;
    final (before, after) = DeskTexts.revokeFirst;
    return PaperSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (replaced && !revoked)
            Text(DeskTexts.onlyListMissing, key: _missing),
          CopyableArea(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: before),
                  TextSpan(
                    text: complaint.certificate.serialNumber,
                    style: AppText.of(context).data,
                  ),
                  TextSpan(text: after),
                ],
              ),
            ),
          ),
          revoked
              ? const InlineMessage.done(DeskTexts.oldRevoked)
              : const InlineMessage.notice(DeskTexts.oldNotRevoked),
          replaced
              ? const InlineMessage.done(DeskTexts.replacementAccepted)
              : const InlineMessage.notice(DeskTexts.replacementMissing),
          if (!revoked)
            Wrap(
              children: [
                AppButton.secondary(
                  label: CompanyTexts.publishList,
                  onPressed: widget.onPublish,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The way back, and what takes the focus when a case is opened.
class BackToDesk extends StatelessWidget {
  const BackToDesk(this.desk, {super.key, this.autofocus = true});

  final DeskModel desk;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => Wrap(
    children: [
      AppButton.secondary(
        label: DeskTexts.back,
        icon: Icons.arrow_back,
        autofocus: autofocus,
        onPressed: desk.close,
      ),
    ],
  );
}

/// What the customer has handed in.
class RequestPapers extends StatelessWidget {
  const RequestPapers({
    super.key,
    required this.id,
    required this.request,
    required this.tab,
    required this.company,
  });

  /// The window with the CSR goes when this has no company any more.
  final CompanyModel company;

  /// Of the case; what is shown belongs to it.
  final String id;
  final CustomerRequest request;
  final String tab;

  @override
  Widget build(BuildContext context) {
    final customer = request.customer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Folder(
          tab: tab,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (request.csr == null) const Text(DeskTexts.readCsrInXca),
              PemActions(
                key: ValueKey(id),
                pem: request.csrPem,
                download: (
                  label: DeskTexts.downloadCsr,
                  fileName: request.csrFileName,
                ),
                actions: [
                  if (request.csr case final csr?)
                    AppButton.secondary(
                      label: CertificateTexts.showCsr,
                      onPressed: () => showCsr(context, csr, company),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The upload of the certificate, with the help for XCA; with a [refusal], the
/// two verdicts stand one below the other.
class _IssueWindow extends WatchingWidget {
  const _IssueWindow({
    required this.desk,
    required this.id,
    required this.purpose,
    required this.companyName,
    required this.xca,
    required this.error,
    this.refusal,
  });

  final DeskModel desk;
  final String id;
  final CertificatePurpose purpose;
  final String companyName;
  final XcaLanguageModel xca;
  final String? error;
  final Widget? refusal;

  @override
  Widget build(BuildContext context) {
    final language = watch(xca).language;
    return AppWindow(
      title: refusal == null ? DeskTexts.issue : DeskTexts.verdict,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (desk.paused) const InlineMessage.notice(DeskTexts.paused),
          if (desk.held) const InlineMessage.notice(DeskTexts.heldBlocked),
          if (refusal != null) const Heading(DeskTexts.issue),
          Wrap(
            children: [
              AppButton.secondary(
                label: DeskTexts.signingHelp,
                icon: desk.helpShown ? Icons.expand_less : Icons.expand_more,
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
                    purpose,
                    language,
                  ))
                    Text(step),
                ],
              ),
            ),
          ],
          FileInput(
            key: ValueKey(id),
            pasted: desk.pasted(id),
            textLabel: DeskTexts.pasteLabel,
            busy: desk.company.busy || desk.blocked || desk.openCaseGone,
            error: error,
            onFile: desk.submit,
          ),
          if (refusal case final refusal?) ...[const Divider(), refusal],
        ],
      ),
    );
  }
}

/// The verdict "refuse" with its choice of a reason.
class _Refusal extends StatefulWidget {
  const _Refusal({
    required this.desk,
    required this.id,
    required this.goneNotice,
  });

  final DeskModel desk;
  final String id;

  /// Where it is said that the case has closed, at the top of the case.
  final GlobalKey goneNotice;

  @override
  State<_Refusal> createState() => _RefusalState();
}

class _RefusalState extends State<_Refusal> {
  final _reasons = GlobalKey();
  final _message = GlobalKey();

  Future<void> _refuse() async {
    await widget.desk.refuse();
    if (!mounted) return;
    if (widget.desk.openCaseGone) {
      reveal(
        widget.goneNotice,
        policy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    } else {
      reveal(_message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final desk = widget.desk;
    final id = widget.id;
    final blocked = desk.blocked || desk.openCaseGone || desk.company.busy;
    final rejecting = desk.rejecting(id);
    final failure = desk.refusalFailed(id) ? desk.failure(id) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Wrap(
          children: [
            AppButton.secondary(
              label: DeskTexts.refuse,
              icon: rejecting ? Icons.expand_less : Icons.expand_more,
              onPressed: blocked
                  ? null
                  : () {
                      desk.toggleRejecting(id);
                      if (desk.rejecting(id)) reveal(_reasons);
                    },
            ),
          ],
        ),
        if (rejecting)
          ReasonChoice(
            key: _reasons,
            question: DeskTexts.chooseRefusalReason,
            reasons: desk.refusalReasons,
            label: DeskTexts.refusalReason,
            chosen: desk.refusalReason(id),
            blocked: blocked,
            onChoose: (reason) => desk.chooseRefusalReason(id, reason),
            sendLabel: DeskTexts.sendRefusal,
            onSend: _refuse,
          ),
        // Once the case is gone, the message above says the rest.
        if (failure != null && !desk.openCaseGone)
          KeyedSubtree(
            key: _message,
            child: InlineMessage.error(DeskTexts.failure(failure)),
          ),
      ],
    );
  }
}

/// What is said at the input about the last file.
String? _fileError(DeskModel desk, String id, {required bool gone}) {
  final failure = desk.refusalFailed(id) ? null : desk.failure(id);
  final warning = switch (failure) {
    RefusedException(code: ApiErrorCode.containsPrivateKey) => true,
    _ => false,
  };
  return switch (desk.hold(id)) {
    Hold.paused => DeskTexts.heldPaused,
    Hold.held => DeskTexts.heldHeld,
    Hold.busy => DeskTexts.heldBusy,
    Hold.gone => DeskTexts.heldGone,
    // Once the case is gone, the message above says the rest.
    null when gone && !warning => null,
    null when desk.tooLarge(id) => DeskTexts.fileTooLarge,
    null => failure == null ? null : DeskTexts.failure(failure),
  };
}

/// Adds that the entered text was not handed in, where that is known.
String _withUnsent(DeskModel desk, String why) =>
    desk.openUnsent ? '$why ${DeskTexts.notHandedIn}' : why;

/// The time left for the open case. It stands below the header, so that it
/// stays in sight down to the upload or the verdict.
class CaseDeadline extends WatchingWidget {
  const CaseDeadline({super.key, required this.desk, required this.item});

  final DeskModel desk;
  final DeskCase item;

  @override
  Widget build(BuildContext context) {
    final remaining = watch(desk.countdown(item.id)!).value!;
    final urgent = desk.urgent.containsKey(item.id);
    return UrgentFrame(
      urgent: urgent,
      child: Bevel(
        padding: const EdgeInsets.all(8),
        child: Wrap(
          spacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(DeskTexts.deadline(item.subject)),
            Counter(remaining),
            UrgentMark(urgent: urgent, label: DeskTexts.lastMinute),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import '../../certificate/certificate_actions.dart';
import '../../certificate/certificate_names.dart';
import '../../theme/theme.dart';
import '../../widgets/copyable_area.dart';
import 'case_view.dart';
import 'check_sentence.dart';
import 'desk_model.dart';
import 'desk_texts.dart';
import 'key_choice.dart';
import 'workbench.dart';

/// A connection request with its tools and the verdict (Bildschirme.md §2.9).
/// It states facts and never says what to decide.
class ConnectionView extends StatefulWidget {
  const ConnectionView({
    super.key,
    required this.desk,
    required this.connection,
  });

  final DeskModel desk;
  final ConnectionCase connection;

  @override
  State<ConnectionView> createState() => _ConnectionViewState();
}

class _ConnectionViewState extends State<ConnectionView> {
  final _results = GlobalKey();

  DeskModel get desk => widget.desk;
  ConnectionCase get connection => widget.connection;

  Future<void> _check(CertificateDetails certificate) async {
    final choice = await chooseKey(
      context,
      desk: desk,
      certificate: certificate,
      chain: connection.chain,
    );
    if (choice == null || !mounted) return;
    final request = SignatureCheckRequest(
      caseId: connection.id,
      certificate: certificate.fingerprint,
      keyOrigin: choice.origin,
      keyCertificate: choice.certificate.fingerprint,
      completed: !desk.checksByHand,
    );
    if (desk.checksByHand) {
      final recorded = await showWorkbench(
        context,
        desk: desk,
        request: request,
        certificate: certificate,
        keyName: commonName(choice.certificate.subject),
        mode: WorkbenchMode.byHand,
      );
      if (recorded) _reveal(_results);
    } else {
      await desk.quickCheck(request);
      _reveal(_results);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gone = desk.openCaseGone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        BackToDesk(desk),
        if (gone) InlineMessage.notice(_whyGone()),
        if (connection.briefing)
          const InlineMessage.notice(DeskTexts.briefingHint),
        if (desk.paused) const InlineMessage.notice(DeskTexts.gatePaused),
        PaperSheet(
          child: CopyableArea(child: Text(DeskTexts.target(connection.target))),
        ),
        AppWindow(
          title: DeskTexts.chain,
          titleColor: Palette.green,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              for (final (index, certificate) in connection.chain.indexed)
                _ChainRow(
                  desk: desk,
                  certificate: certificate,
                  fileName: index == 0
                      ? '${connection.target}.crt'
                      : certificateFileName(certificate),
                  onCheck: () => _check(certificate),
                ),
            ],
          ),
        ),
        AppWindow(
          key: _results,
          title: DeskTexts.results,
          titleColor: Palette.green,
          child: _Results(desk: desk, connection: connection),
        ),
        _Verdict(desk: desk, connection: connection),
      ],
    );
  }

  String _whyGone() => switch (desk.openGateOutcome) {
    GateOutcome.trusted => DeskTexts.goneTrusted,
    GateOutcome.rejected => DeskTexts.goneRejected,
    GateOutcome.expired => DeskTexts.goneExpired,
    null => DeskTexts.gone,
  };
}

/// Scrolls to what has just appeared, once it is laid out.
void _reveal(GlobalKey key) =>
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = key.currentContext;
      if (context == null) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });

class _ChainRow extends StatelessWidget {
  const _ChainRow({
    required this.desk,
    required this.certificate,
    required this.fileName,
    required this.onCheck,
  });

  final DeskModel desk;
  final CertificateDetails certificate;
  final String fileName;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final id = desk.openCase!.id;
    final checking = desk.checking(id, certificate.fingerprint);
    final blocked = desk.paused;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: PaperSheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            CopyableArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(DeskTexts.holder(commonName(certificate.subject))),
                  Text(DeskTexts.issuer(commonName(certificate.issuer))),
                ],
              ),
            ),
            CertificateActions(
              certificate: certificate,
              fileName: fileName,
              downloadLabel: DeskTexts.download,
              company: desk.company,
              between: [
                AppButton.secondary(
                  label: DeskTexts.checkSignature,
                  onPressed: blocked || checking || desk.openCaseGone
                      ? null
                      : onCheck,
                ),
              ],
            ),
            if (checking) const Text(DeskTexts.checking),
            // Once the case is gone, the message above says the rest.
            if (desk.checkFailure(id, certificate.fingerprint)
                case final failure? when !desk.openCaseGone)
              InlineMessage.error(DeskTexts.failure(failure)),
          ],
        ),
      ),
    );
  }
}

/// All signature checks of this case, so far.
class _Results extends StatelessWidget {
  const _Results({required this.desk, required this.connection});

  final DeskModel desk;
  final ConnectionCase connection;

  @override
  Widget build(BuildContext context) {
    if (connection.checks.isEmpty) return const Text(DeskTexts.noResults);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final check in connection.checks)
          Semantics(
            container: true,
            explicitChildNodes: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                CopyableArea(
                  // Announced when it appears: the sentence itself.
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    child: CheckSentence(
                      certificate: check.certificateName,
                      keyName: check.keyName,
                      keyOrigin: check.keyOrigin,
                      matches: check.matches,
                    ),
                  ),
                ),
                if (!desk.checksByHand)
                  AppButton.secondary(
                    label: DeskTexts.showSteps,
                    onPressed: desk.paused || desk.openCaseGone
                        ? null
                        : () => _showSteps(context, check),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _showSteps(BuildContext context, SignatureCheck check) async {
    final certificate = connection.chain
        .where((c) => c.fingerprint == check.certificate)
        .firstOrNull;
    if (certificate == null) return;
    await showWorkbench(
      context,
      desk: desk,
      request: SignatureCheckRequest(
        caseId: connection.id,
        certificate: check.certificate,
        keyOrigin: check.keyOrigin,
        keyCertificate: check.keyCertificate,
        completed: false,
      ),
      certificate: certificate,
      keyName: check.keyName,
      mode: WorkbenchMode.quick,
    );
  }
}

class _Verdict extends StatefulWidget {
  const _Verdict({required this.desk, required this.connection});

  final DeskModel desk;
  final ConnectionCase connection;

  @override
  State<_Verdict> createState() => _VerdictState();
}

class _VerdictState extends State<_Verdict> {
  final _reasons = GlobalKey();
  final _message = GlobalKey();

  Future<void> _judge(Decision decision) async {
    await widget.desk.judge(decision);
    if (mounted) _reveal(_message);
  }

  @override
  Widget build(BuildContext context) {
    final desk = widget.desk;
    final id = widget.connection.id;
    final blocked = desk.paused || desk.openCaseGone || desk.company.busy;
    final rejecting = desk.rejecting(id);
    final chosen = desk.reason(id);
    final failure = desk.failure(id);
    return AppWindow(
      title: DeskTexts.verdict,
      titleColor: Palette.green,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (desk.paused) const Text(DeskTexts.gatePaused),
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              AppButton.secondary(
                label: DeskTexts.trust,
                onPressed: blocked ? null : () => _judge(Decision.trust),
              ),
              AppButton.secondary(
                label: DeskTexts.reject,
                icon: rejecting ? Icons.expand_less : Icons.expand_more,
                onPressed: blocked
                    ? null
                    : () {
                        desk.toggleRejecting(id);
                        if (desk.rejecting(id)) _reveal(_reasons);
                      },
              ),
            ],
          ),
          if (rejecting)
            Column(
              key: _reasons,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                const Heading(DeskTexts.chooseReason),
                for (final reason in desk.rejectionReasons)
                  AppButton.secondary(
                    label: DeskTexts.reason(reason),
                    icon: reason == chosen ? Icons.check : null,
                    selected: reason == chosen,
                    onPressed: blocked
                        ? null
                        : () => desk.chooseReason(id, reason),
                  ),
                if (chosen == null) const Text(DeskTexts.reasonMissing),
                AppButton(
                  label: DeskTexts.sendRejection,
                  onPressed: blocked || chosen == null
                      ? null
                      : () => _judge(Decision.reject),
                ),
              ],
            ),
          // Once the case is gone, the message above says the rest.
          if (failure != null && !desk.openCaseGone)
            KeyedSubtree(
              key: _message,
              child: InlineMessage.error(DeskTexts.failure(failure)),
            ),
        ],
      ),
    );
  }
}

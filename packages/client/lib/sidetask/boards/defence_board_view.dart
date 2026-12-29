import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../certificate/certificate_actions.dart';
import '../../certificate/certificate_names.dart';
import '../../company/company_model.dart';
import '../../company/company_texts.dart';
import '../../company/desk/check_sentence.dart';
import '../../company/desk/desk_texts.dart';
import '../../company/desk/key_choice.dart';
import '../../company/desk/reason_choice.dart';
import '../../theme/theme.dart';
import '../../widgets/copyable_area.dart';
import '../side_task_model.dart';
import '../side_task_texts.dart';
import 'board_parts.dart';

/// The second part of a break-in: three connection requests as tabs, the
/// forged one and the reason for turning it away.
class DefenceBoardView extends WatchingWidget {
  const DefenceBoardView({
    super.key,
    required this.task,
    required this.board,
    required this.answer,
    required this.onChoose,
    required this.company,
    this.model,
  });

  final SideTaskView task;
  final DefenceBoard board;
  final List<int?> answer;
  final ChooseRow? onChoose;
  final CompanyModel company;

  /// For checking signatures; null where the board is only to be read.
  final SideTaskModel? model;

  static const _leastWidth = 300.0;

  @override
  Widget build(BuildContext context) {
    final tab = createOnce(
      // A resolution opens at the forged request.
      () => ValueNotifier<int>(task.resolution?.solution[0] ?? 0),
      dispose: (notifier) => notifier.dispose(),
    );
    final shown = watch(tab).value;
    final results = createOnce(GlobalKey.new, dispose: (_) {});
    final connection = board.connections[shown];
    final forged = answer[0];
    final model = this.model;

    Future<void> check(CertificateDetails certificate) async {
      if (model == null) return;
      final choice = await chooseKey(
        context,
        company: company,
        changes: model,
        blocked: () =>
            model.task?.id == task.id && model.task?.state == SideTaskState.open
            ? null
            : SideTaskTexts.goneNow,
        certificate: certificate,
        chain: connection.chain,
      );
      if (choice == null || model.task?.id != task.id) return;
      await model.check(
        certificate.fingerprint,
        choice.certificate.fingerprint,
        keyName: commonName(choice.certificate.subject),
        origin: choice.origin,
      );
      reveal(results);
    }

    String connectionName(int index) =>
        SideTaskTexts.connectionOf(index, board.connections[index].target);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(SideTaskTexts.attacker(board.attacker)),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (var index = 0; index < board.connections.length; index++)
              AppButton.secondary(
                label: SideTaskTexts.connectionTab(
                  index,
                  chosen: forged == index,
                ),
                icon: shown == index ? Icons.check : null,
                selected: shown == index,
                onPressed: () => tab.value = index,
              ),
          ],
        ),
        WrongFrame(
          wrong: forged == shown && rowIsWrong(task, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              CopyableArea(child: Text(DeskTexts.target(connection.target))),
              SideBySide(
                leastWidth: _leastWidth,
                children: [
                  for (final certificate in connection.chain)
                    _ChainCard(
                      key: ValueKey('$shown ${certificate.fingerprint}'),
                      certificate: certificate,
                      company: company,
                      onCheck: model == null ? null : () => check(certificate),
                    ),
                ],
              ),
              if (onChoose case final onChoose?)
                SelectableCard(
                  selected: forged == shown,
                  icon: forged == shown
                      ? Icons.check_box
                      : Icons.check_box_outline_blank,
                  onPressed: () => onChoose(0, forged == shown ? null : shown),
                  child: const Text(SideTaskTexts.forged),
                ),
            ],
          ),
        ),
        Semantics(
          container: true,
          liveRegion: true,
          child: Text(
            forged == null
                ? SideTaskTexts.noneForged
                : SideTaskTexts.forgedChoice(connectionName(forged)),
          ),
        ),
        RowResolution(task: task, row: 0, choice: connectionName),
        ChoiceRow(
          task: task,
          row: 1,
          chosen: answer[1],
          options: [
            for (final reason in board.reasons) DeskTexts.reason(reason),
          ],
          onChoose: onChoose,
          label: const Text(SideTaskTexts.rejectionReason),
          spokenLabel: SideTaskTexts.rejectionReason,
        ),
        if (model != null)
          Column(
            key: results,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              if (model.checks.isNotEmpty) const Heading(SideTaskTexts.results),
              for (final checked in model.checks)
                if ((checked.keyName, checked.origin) case (
                  final keyName?,
                  final origin?,
                ))
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: CheckSentence(
                      certificate: _nameOf(checked.certificate),
                      keyName: keyName,
                      keyOrigin: origin,
                      matches: checked.matches,
                    ),
                  ),
              if (model.checkFailure case final failure?)
                InlineMessage.error(CompanyTexts.failure(failure)),
            ],
          ),
      ],
    );
  }

  String _nameOf(String fingerprint) => commonName(
    board.connections
        .expand((connection) => connection.chain)
        .firstWhere((certificate) => certificate.fingerprint == fingerprint)
        .subject,
  );
}

class _ChainCard extends StatelessWidget {
  const _ChainCard({
    super.key,
    required this.certificate,
    required this.company,
    required this.onCheck,
  });

  final CertificateDetails certificate;
  final CompanyModel company;

  /// Null where the board is only to be read.
  final VoidCallback? onCheck;

  @override
  Widget build(BuildContext context) => Semantics(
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
            fileName: certificateFileName(certificate),
            downloadLabel: DeskTexts.download,
            company: company,
            between: [
              if (onCheck case final onCheck?)
                AppButton.secondary(
                  label: DeskTexts.checkSignature,
                  onPressed: onCheck,
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../certificate/certificate_actions.dart';
import '../../certificate/certificate_names.dart';
import '../../certificate/certificate_texts.dart';
import '../../company/company_model.dart';
import '../../company/company_texts.dart';
import '../../company/desk/desk_texts.dart';
import '../../theme/theme.dart';
import '../../widgets/close_when.dart';
import '../../widgets/copyable_area.dart';
import '../side_task_model.dart';
import '../side_task_texts.dart';
import 'board_parts.dart';
import 'card_focus.dart';

/// The customer's certificate, two empty fields and the cards to fill them.
class ChainBoardView extends WatchingWidget {
  const ChainBoardView({
    super.key,
    required this.task,
    required this.board,
    required this.answer,
    required this.onChoose,
    required this.company,
    this.model,
  });

  final SideTaskView task;
  final ChainBoard board;
  final List<int?> answer;
  final ChooseRow? onChoose;
  final CompanyModel company;

  /// For checking signatures; null where the board is only to be read.
  final SideTaskModel? model;

  /// Two buttons fit beside each other in a card.
  static const _leastWidth = 300.0;

  /// The first 8 characters of the fingerprint.
  static String _start(CertificateDetails certificate) =>
      certificate.fingerprint.length <= 8
      ? certificate.fingerprint
      : certificate.fingerprint.substring(0, 8);

  static String _name(CertificateDetails certificate) => SideTaskTexts.cardName(
    commonName(certificate.subject),
    _start(certificate),
  );

  @override
  Widget build(BuildContext context) {
    final selection = createOnce(
      () => ValueNotifier<int?>(null),
      dispose: (notifier) => notifier.dispose(),
    );
    final selected = watch(selection).value;
    final focus = createOnce(
      () => CardFocus(board.cards.length),
      dispose: (focus) => focus.dispose(),
    );
    void put(int row, int card) {
      selection.value = null;
      final laid = {...answer, card};
      focus.moveToNext(card, unassigned: (c) => !laid.contains(c));
      // A card lies in one field only.
      for (var other = 0; other < answer.length; other++) {
        if (other != row && answer[other] == card) onChoose?.call(other, null);
      }
      if (answer[row] != card) onChoose?.call(row, card);
    }

    final model = this.model;

    Future<void> check(CertificateDetails certificate) async {
      final key = await showDialog<CertificateDetails>(
        context: context,
        builder: (context) => _KeyDialog(company: company, cards: board.cards),
      );
      if (key != null) {
        await model!.check(certificate.fingerprint, key.fingerprint);
      }
    }

    Widget certificateSheet(CertificateDetails certificate, {int? card}) =>
        PaperSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              CopyableArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(SideTaskTexts.holder(commonName(certificate.subject))),
                    Text(SideTaskTexts.issuer(commonName(certificate.issuer))),
                    Text(
                      SideTaskTexts.fingerprint(_start(certificate)),
                      style: AppText.of(context).data,
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (card != null && onChoose != null)
                    AppButton.secondary(
                      label: SideTaskTexts.pickCard,
                      semanticLabel:
                          '${SideTaskTexts.pickCard}: ${_name(certificate)}',
                      icon: card == selected
                          ? Icons.check
                          : Icons.drag_indicator,
                      selected: card == selected,
                      focusNode: focus[card],
                      onPressed: () =>
                          selection.value = card == selected ? null : card,
                    ),
                  AppButton.secondary(
                    label: CertificateTexts.show,
                    semanticLabel:
                        '${CertificateTexts.show}: ${_name(certificate)}',
                    onPressed: () =>
                        showCertificate(context, certificate, company),
                  ),
                  if (model != null)
                    AppButton.secondary(
                      label: DeskTexts.checkSignature,
                      semanticLabel:
                          '${DeskTexts.checkSignature}: ${_name(certificate)}',
                      onPressed: () => check(certificate),
                    ),
                ],
              ),
            ],
          ),
        );

    Widget slot(int row) {
      final card = answer[row];
      Widget content(bool hovered) => WrongFrame(
        wrong: rowIsWrong(task, row),
        child: Bevel(
          edge: AppEdge.sunken,
          color: hovered ? Palette.paper : Palette.surface,
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Heading(SideTaskTexts.slots[row]),
              Text(
                card == null
                    ? SideTaskTexts.nothingHere
                    : _name(board.cards[card]),
              ),
              if (onChoose case final onChoose?)
                if (selected != null)
                  AppButton.secondary(
                    label: SideTaskTexts.putCard,
                    semanticLabel:
                        '${SideTaskTexts.putCard}: ${SideTaskTexts.slots[row]}',
                    onPressed: () => put(row, selected),
                  )
                else if (card != null)
                  AppButton.secondary(
                    label: SideTaskTexts.takeCard,
                    semanticLabel:
                        '${SideTaskTexts.takeCard}: ${SideTaskTexts.slots[row]}',
                    onPressed: () {
                      focus.moveTo(card);
                      onChoose(row, null);
                    },
                  ),
              RowResolution(
                task: task,
                row: row,
                choice: (i) => _name(board.cards[i]),
              ),
            ],
          ),
        ),
      );
      if (onChoose == null) return content(false);
      return DragTarget<int>(
        onAcceptWithDetails: (details) => put(row, details.data),
        builder: (context, candidates, _) => content(candidates.isNotEmpty),
      );
    }

    String? named(String fingerprint) {
      final certificate = [
        board.certificate,
        ...board.cards,
      ].where((c) => c.fingerprint == fingerprint).firstOrNull;
      return certificate == null ? null : _name(certificate);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        const Heading(SideTaskTexts.customerCertificate),
        certificateSheet(board.certificate),
        SideBySide(
          leastWidth: _leastWidth,
          children: [for (var row = 0; row < answer.length; row++) slot(row)],
        ),
        const Heading(SideTaskTexts.cards),
        SideBySide(
          leastWidth: _leastWidth,
          children: [
            for (final (index, certificate) in board.cards.indexed)
              if (onChoose == null)
                certificateSheet(certificate, card: index)
              else
                Draggable<int>(
                  data: index,
                  feedback: Material(child: Text(_name(certificate))),
                  child: certificateSheet(certificate, card: index),
                ),
          ],
        ),
        if (model != null) ...[
          if (model.checks.isNotEmpty) const Heading(SideTaskTexts.results),
          for (final checked in model.checks)
            if ((named(checked.certificate), named(checked.keyCertificate))
                case (final certificate?, final key?))
              Semantics(
                container: true,
                liveRegion: true,
                child: Text(
                  SideTaskTexts.checked(
                    certificate,
                    key,
                    matches: checked.matches,
                  ),
                ),
              ),
          if (model.checkFailure case final failure?)
            InlineMessage.error(CompanyTexts.failure(failure)),
        ],
      ],
    );
  }
}

class _KeyDialog extends StatelessWidget {
  const _KeyDialog({required this.company, required this.cards});

  final CompanyModel company;
  final List<CertificateDetails> cards;

  @override
  Widget build(BuildContext context) => _ClosesWithCompany(
    company: company,
    child: AppDialog(
      title: SideTaskTexts.chooseKey,
      actions: [
        AppButton.secondary(
          label: DeskTexts.cancel,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          for (final card in cards)
            AppButton.secondary(
              label: ChainBoardView._name(card),
              onPressed: () => Navigator.of(context).pop(card),
            ),
        ],
      ),
    ),
  );
}

class _ClosesWithCompany extends WatchingWidget {
  const _ClosesWithCompany({required this.company, required this.child});

  final CompanyModel company;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    closeRouteWhen(company, (company) => !company.joined);
    return child;
  }
}

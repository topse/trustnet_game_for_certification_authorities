import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../../certificate/certificate_actions.dart';
import '../../theme/theme.dart';
import '../../widgets/copyable_area.dart';
import '../company_texts.dart';
import 'case_view.dart';
import 'desk_model.dart';
import 'desk_texts.dart';
import 'hint_section.dart';

/// Said above the desk until it is clicked (Bildschirme.md §2.4).
class NoticeAlert extends StatelessWidget {
  const NoticeAlert({super.key, required this.desk, required this.notice});

  final DeskModel desk;
  final UrgentNotice notice;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: Pressable(
      onPressed: () => desk.open(DeskNotice(notice)),
      builder: (context, {required hovered, required pressed}) => Bevel(
        edge: pressed ? AppEdge.sunken : AppEdge.raised,
        color: Palette.red,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          '${DeskTexts.noticeHead} '
          '${DeskTexts.noticeAlert(notice.customerName)}',
          style: AppText.of(context).data.copyWith(
            color: Palette.edgeLight,
            decoration: hovered ? TextDecoration.underline : null,
            decorationColor: Palette.edgeLight,
          ),
        ),
      ),
    ),
  );
}

/// An urgent notice with the way to publishing the list (Bildschirme.md §2.7).
class NoticeView extends StatelessWidget {
  const NoticeView({
    super.key,
    required this.desk,
    required this.notice,
    required this.onPublish,
  });

  final DeskModel desk;
  final UrgentNotice notice;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    final data = AppText.of(context).data;
    final gone = desk.openCaseGone;
    final revokedAfter = notice.revokedAfter;
    // A notice only leaves the desk once it is done.
    final open = !notice.revoked && !gone;
    final (before, after) = DeskTexts.noticeText(
      notice.customerName,
      notice.hostName,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        BackToDesk(desk),
        if (gone) const InlineMessage.done(DeskTexts.goneNotice),
        WrongFrame(
          wrong: open,
          child: PaperSheet(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                CopyableArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      Text(DeskTexts.noticeHead, style: data),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: before),
                            TextSpan(
                              text: notice.certificate.serialNumber,
                              style: data,
                            ),
                            TextSpan(text: after),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (open && revokedAfter != null)
                  const MissingAgain()
                else if (revokedAfter != null)
                  InlineMessage.done(
                    DeskTexts.revokedAfter(Counter.format(revokedAfter)),
                  )
                else if (open) ...[
                  _Age(desk: desk, notice: notice),
                  const InlineMessage.notice(DeskTexts.notRevoked),
                ],
                if (!gone)
                  Wrap(
                    children: [
                      AppButton(
                        label: CompanyTexts.publishList,
                        onPressed: onPublish,
                      ),
                    ],
                  ),
                if (notice.hints case final hints? when !gone)
                  HintSection(desk: desk, id: notice.id, hints: hints),
                CertificateActions(
                  certificate: notice.certificate,
                  fileName: '${notice.hostName}.crt',
                  downloadLabel: DeskTexts.downloadCertificate,
                  company: desk.company,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The warning that a later list has lost the number of a done notice.
class MissingAgain extends StatelessWidget {
  const MissingAgain({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    child: const ColoredBox(
      color: Palette.red,
      child: Padding(
        padding: EdgeInsets.all(8),
        child: Text(
          DeskTexts.numberMissingAgain,
          style: TextStyle(color: Palette.edgeLight),
        ),
      ),
    ),
  );
}

class _Age extends WatchingWidget {
  const _Age({required this.desk, required this.notice});

  final DeskModel desk;
  final UrgentNotice notice;

  @override
  Widget build(BuildContext context) {
    watch(desk.company.feed.countdown);
    return Wrap(
      spacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(DeskTexts.noticeSince),
        Counter(desk.noticeAge(notice)),
      ],
    );
  }
}

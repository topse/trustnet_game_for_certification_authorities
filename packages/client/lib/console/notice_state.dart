import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';
import 'package:watch_it/watch_it.dart';

import '../theme/theme.dart';
import 'console_model.dart';
import 'console_texts.dart';

/// In one line, how a company's urgent notice stands.
class NoticeState extends WatchingWidget {
  const NoticeState({
    super.key,
    required this.model,
    required this.view,
    required this.notice,
    required this.held,
  });

  /// The company's clock stands still.
  final bool held;

  final ConsoleModel model;
  final ConsoleView view;
  final NoticeRecord notice;

  @override
  Widget build(BuildContext context) {
    watch(model.feed.countdown);
    if (notice.revokedAfter case final after?) {
      return Text(ConsoleTexts.noticeDone(Counter.format(after)));
    }
    final age = held
        ? notice.sinceReceived
        : model.feed.countdown.countedOn(
            notice.sinceReceived,
            view.game.round?.remaining,
          );
    return Text(ConsoleTexts.noticeOpen(Counter.format(age)));
  }
}

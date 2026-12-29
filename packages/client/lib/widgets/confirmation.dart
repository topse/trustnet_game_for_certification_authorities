import 'package:material_ui/material_ui.dart';
import 'package:watch_it/watch_it.dart';

import '../theme/theme.dart';

/// Asks before an action that can't be undone; says whether to go ahead.
///
/// The [consequence] follows the [model]. Once it is null, nothing is left to
/// confirm and the question goes away.
Future<bool> confirm<T extends ChangeNotifier>(
  BuildContext context, {
  required String caption,
  required T model,
  required String? Function(T model) consequence,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => _Confirmation<T>(
        caption: caption,
        model: model,
        consequence: consequence,
      ),
    ) ??
    false;

class _Confirmation<T extends ChangeNotifier> extends WatchingWidget {
  const _Confirmation({
    required this.caption,
    required this.model,
    required this.consequence,
  });

  final String caption;
  final T model;
  final String? Function(T model) consequence;

  @override
  Widget build(BuildContext context) {
    registerChangeNotifierHandler(
      target: model,
      handler: (context, model, cancel) {
        if (consequence(model) != null) return;
        cancel();
        // An answered question is still there while it fades out; closing it
        // again would close the page below.
        if (ModalRoute.isCurrentOf(context) ?? false) {
          Navigator.of(context).pop(false);
        }
      },
    );
    return AppDialog(
      title: caption,
      actions: [
        AppButton.secondary(
          label: 'Abbrechen',
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: caption,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
      child: Text(consequence(watch(model)) ?? ''),
    );
  }
}

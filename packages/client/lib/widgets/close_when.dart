import 'package:material_ui/material_ui.dart';
import 'package:watch_it/watch_it.dart';

/// Closes the dialog or page that is being built as soon as what it shows is
/// [gone]. Call it from the build method of a `WatchingWidget`.
void closeRouteWhen<T extends ChangeNotifier>(
  T model,
  bool Function(T model) gone,
) => registerChangeNotifierHandler<T>(
  target: model,
  handler: (context, model, cancel) {
    if (!gone(model)) return;
    cancel();
    // Removes this very route: another one may lie above it, and it may
    // already be on its way out.
    final route = ModalRoute.of(context)!;
    if (route.isActive) Navigator.of(context).removeRoute(route);
  },
);

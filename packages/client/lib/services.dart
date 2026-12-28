import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'server/api_client.dart';
import 'server/live_updates.dart';
import 'server/view_feed.dart';

/// What the app can only do with the browser; main.dart connects it.
class BrowserActions {
  const BrowserActions({
    required this.openProjection,
    required this.downloadXca,
  });

  /// Opens the projection in a window of its own.
  final VoidCallback openProjection;

  final VoidCallback downloadXca;
}

/// Registers what the models of the views work with.
void setUpServices({
  required http.Client httpClient,
  required Uri origin,
  required ChannelFactory openChannel,
  required Clock clock,
  required SharedPreferencesAsync preferences,
  required BrowserActions browser,
}) {
  GetIt.instance
    ..registerSingleton(TrustNetApi(httpClient, origin))
    ..registerSingleton<ChannelFactory>(openChannel)
    ..registerSingleton(clock)
    ..registerSingleton(preferences)
    ..registerSingleton(browser);
}

Future<void> resetServices() => GetIt.instance.reset();

/// A feed on the registered services.
ViewFeed<T> newFeed<T extends Object>({
  required Future<T> Function() fetch,
  RoundStatus? Function(T data)? roundOf,
}) {
  final services = GetIt.instance;
  final api = services<TrustNetApi>();
  return ViewFeed<T>(
    fetch: fetch,
    live: ({required onChange, required onPoll}) => LiveUpdates(
      open: services<ChannelFactory>(),
      uri: api.liveUri,
      onChange: onChange,
      onPoll: onPoll,
    ),
    clock: services<Clock>(),
    roundOf: roundOf,
  );
}

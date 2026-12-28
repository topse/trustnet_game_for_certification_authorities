import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:watch_it/watch_it.dart';

import '../theme/theme.dart';
import 'console_texts.dart';

/// Version and licences.
class InfoDialog extends WatchingWidget {
  const InfoDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final version = createOnceAsync(
      PackageInfo.fromPlatform,
      initialValue: null,
    ).data?.version;
    return AppDialog(
      title: ConsoleTexts.info,
      actions: [
        AppButton.secondary(
          label: ConsoleTexts.licences,
          onPressed: () => showLicensePage(
            context: context,
            applicationName: 'TrustNet',
            applicationVersion: version,
          ),
        ),
        AppButton(
          label: ConsoleTexts.close,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Text(
        version == null ? ConsoleTexts.loading : ConsoleTexts.version(version),
      ),
    );
  }
}

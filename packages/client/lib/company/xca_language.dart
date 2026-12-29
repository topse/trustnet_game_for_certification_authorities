import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:watch_it/watch_it.dart';

/// The language XCA runs in on this computer. The game itself stays German.
enum XcaLanguage {
  german('Deutsch'),
  english('Englisch');

  const XcaLanguage(this.label);

  final String label;
}

/// Which names of XCA the instructions use; the browser remembers the choice.
class XcaLanguageModel extends ChangeNotifier {
  XcaLanguageModel() {
    unawaited(_load());
  }

  static const _key = 'xcaLanguage';

  final _preferences = di<SharedPreferencesAsync>();
  XcaLanguage? _language;
  bool _disposed = false;

  XcaLanguage get language => _language ?? XcaLanguage.german;

  Future<void> choose(XcaLanguage language) async {
    _language = language;
    notifyListeners();
    await _preferences.setString(_key, language.name);
  }

  Future<void> _load() async {
    final name = await _preferences.getString(_key);
    // A choice made in the meantime counts.
    if (_disposed || _language != null) return;
    _language = XcaLanguage.values.asNameMap()[name];
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class XcaLanguageSwitch extends StatelessWidget {
  const XcaLanguageSwitch(this.model, {super.key});

  final XcaLanguageModel model;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const Text('Sprache von XCA auf diesem Rechner:'),
      SegmentedButton<XcaLanguage>(
        segments: [
          for (final language in XcaLanguage.values)
            ButtonSegment(value: language, label: Text(language.label)),
        ],
        selected: {model.language},
        onSelectionChanged: (selected) =>
            unawaited(model.choose(selected.single)),
      ),
    ],
  );
}

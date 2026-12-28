import 'package:material_ui/material_ui.dart';

import 'caps_text.dart';
import 'edges.dart';
import 'palette.dart';
import 'text_styles.dart';

/// The title of the game with its block letters. Stands on the desk.
class TitleLettering extends StatelessWidget {
  const TitleLettering({super.key});

  static const _title = 'TRUSTNET';
  static const _subtitle = 'Eine Zertifizierungsstelle betreiben';

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final letter = text.largeNumber.copyWith(
      color: Palette.edgeLight,
      fontSize: text.largeNumber.fontSize! * 1.6,
      letterSpacing: 0,
    );
    return Semantics(
      container: true,
      header: true,
      label: 'TrustNet. $_subtitle',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                for (final character in _title.split(''))
                  Bevel(
                    color: Palette.blue,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(character, style: letter),
                  ),
              ],
            ),
          ),
          CapsText(
            _subtitle,
            textAlign: TextAlign.center,
            style: text.titleBar.copyWith(color: Palette.edgeLight),
          ),
        ],
      ),
    );
  }
}

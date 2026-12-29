import 'package:material_ui/material_ui.dart';
import 'package:trustnet_shared/trustnet_shared.dart';

import 'desk_texts.dart';

/// The result of a signature check as a sentence (Spielregeln.md §13.2).
class CheckSentence extends StatelessWidget {
  const CheckSentence({
    super.key,
    required this.certificate,
    required this.keyName,
    required this.keyOrigin,
    required this.matches,
  });

  final String certificate;
  final String keyName;
  final KeyOrigin keyOrigin;
  final bool matches;

  @override
  Widget build(BuildContext context) {
    final (before, not, after) = DeskTexts.checkSentence(
      certificate: certificate,
      key: keyName,
      keyOrigin: keyOrigin,
      matches: matches,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: before),
          TextSpan(
            text: not,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }
}

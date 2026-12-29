import 'package:material_ui/material_ui.dart';

import 'text_styles.dart';

/// Text shown in upper case but read aloud as written.
class CapsText extends StatelessWidget {
  const CapsText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.semanticsLabel,
  });

  /// Read aloud instead of [text].
  final String? semanticsLabel;

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    semanticsLabel: semanticsLabel ?? text,
    style: style,
    textAlign: textAlign,
  );
}

/// A heading within a window or on a sheet.
class Heading extends StatelessWidget {
  const Heading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: CapsText(text, style: AppText.of(context).heading),
  );
}

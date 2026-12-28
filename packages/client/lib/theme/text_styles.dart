import 'package:material_ui/material_ui.dart';

/// Family of running text.
const sansFamily = 'Roboto';

/// Family of headings, buttons, numbers and data.
const monoFamily = 'RobotoMono';

/// The text styles of Bildschirme.md §5.3. They carry no colour: it comes from
/// the background they stand on. Upper case is applied by `CapsText`.
@immutable
class AppText extends ThemeExtension<AppText> {
  AppText({required double scale})
    : body = TextStyle(fontFamily: sansFamily, fontSize: 16 * scale),
      data = TextStyle(fontFamily: monoFamily, fontSize: 16 * scale),
      heading = _caps(24 * scale),
      titleBar = _caps(18 * scale),
      button = _caps(16 * scale),
      number = _caps(20 * scale),
      largeNumber = _caps(40 * scale);

  /// Factor that turns the 16 px minimum into the 28 px of the projection.
  static const projectionScale = 28 / 16;

  static TextStyle _caps(double size) => TextStyle(
    fontFamily: monoFamily,
    fontSize: size,
    fontWeight: FontWeight.w700,
    letterSpacing: 1,
  );

  /// Running text.
  final TextStyle body;

  /// Host names, serial numbers, hashes, PEM text.
  final TextStyle data;

  final TextStyle heading;
  final TextStyle titleBar;
  final TextStyle button;
  final TextStyle number;

  /// Remaining time and Netzvertrauen at the projection.
  final TextStyle largeNumber;

  static AppText of(BuildContext context) =>
      Theme.of(context).extension<AppText>()!;

  @override
  AppText copyWith() => this;

  @override
  AppText lerp(AppText? other, double t) => t < 0.5 ? this : other ?? this;
}

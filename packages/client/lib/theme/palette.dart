import 'package:material_ui/material_ui.dart';

/// The only colours of the game (Bildschirme.md §5.2, German names in the
/// comments). Text is used in these pairings only: [ink] on [surface] or
/// [paper]; [edgeLight] on [desk], [blue], [red] or [green]; [glow] or
/// [edgeLight] on [screen]. [amber] is a fill and frame colour, never a text
/// colour on light ground.
abstract final class Palette {
  /// Schreibtisch: page background.
  static const desk = Color(0xFF22303C);

  /// Fläche: windows, bars, buttons.
  static const surface = Color(0xFFC9C2AB);

  /// Kante hell: top and left edge of raised areas.
  static const edgeLight = Color(0xFFF2ECD9);

  /// Kante dunkel: bottom and right edge, dividers.
  static const edgeDark = Color(0xFF5F5A4C);

  /// Papier: applications, files, directives, certificate view.
  static const paper = Color(0xFFF6F0DC);

  /// Tinte: text on surface and paper.
  static const ink = Color(0xFF16181A);

  /// Blau: title bars, links, counter column.
  static const blue = Color(0xFF27579B);

  /// Grün: "passt", "gelöst", gate column, progress.
  static const green = Color(0xFF2C7D3A);

  /// Rot: urgent message, "passt nicht", rejection, end of a deadline.
  static const red = Color(0xFFB03226);

  /// Bernstein: deadlines, special task, highlighted field.
  static const amber = Color(0xFFD99A1C);

  /// Bildschirm: background of value fields and of the projection.
  static const screen = Color(0xFF0E1A12);

  /// Leuchtgrün: values on [screen].
  static const glow = Color(0xFF63E06B);
}

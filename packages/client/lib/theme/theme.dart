import 'package:material_ui/material_ui.dart';

import 'edges.dart';
import 'palette.dart';
import 'text_styles.dart';

export 'app_button.dart';
export 'app_dialog.dart';
export 'app_text_field.dart';
export 'app_window.dart';
export 'caps_text.dart';
export 'counter.dart';
export 'edges.dart';
export 'folder.dart';
export 'inline_message.dart';
export 'marks.dart';
export 'palette.dart';
export 'paper_sheet.dart';
export 'pressable.dart';
export 'screen_field.dart';
export 'segment_bar.dart';
export 'stamp.dart';
export 'telex.dart';
export 'text_styles.dart';
export 'title_lettering.dart';
export 'urgent_frame.dart';

/// The one theme of the game (Bildschirme.md §5.6). With [projection] all text
/// is at least 28 px. It replaces everything Material would otherwise bring in:
/// round corners, shadows, ripples, tints, transparency and transitions.
ThemeData appTheme({bool projection = false}) {
  final text = AppText(scale: projection ? AppText.projectionScale : 1);
  TextStyle ink(TextStyle style) => style.copyWith(color: Palette.ink);
  final body = ink(text.body);

  const square = RoundedRectangleBorder();
  const framed = RoundedRectangleBorder(
    side: BorderSide(color: Palette.edgeDark, width: AppEdge.width),
  );
  const inputEdge = OutlineInputBorder(
    borderRadius: BorderRadius.zero,
    borderSide: BorderSide(color: Palette.edgeDark, width: AppEdge.width),
  );
  final flatButton = ButtonStyle(
    shape: const WidgetStatePropertyAll(framed),
    elevation: const WidgetStatePropertyAll(0),
    backgroundColor: const WidgetStatePropertyAll(Palette.surface),
    foregroundColor: const WidgetStatePropertyAll(Palette.ink),
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    textStyle: WidgetStatePropertyAll(text.button),
    splashFactory: NoSplash.splashFactory,
    animationDuration: Duration.zero,
  );

  return ThemeData(
    fontFamily: sansFamily,
    extensions: [text],
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Palette.blue,
      onPrimary: Palette.edgeLight,
      primaryContainer: Palette.paper,
      onPrimaryContainer: Palette.ink,
      secondary: Palette.green,
      onSecondary: Palette.edgeLight,
      secondaryContainer: Palette.paper,
      onSecondaryContainer: Palette.ink,
      tertiary: Palette.amber,
      onTertiary: Palette.ink,
      error: Palette.red,
      onError: Palette.edgeLight,
      surface: Palette.surface,
      onSurface: Palette.ink,
      onSurfaceVariant: Palette.ink,
      surfaceContainerLowest: Palette.paper,
      surfaceContainerLow: Palette.surface,
      surfaceContainer: Palette.surface,
      surfaceContainerHigh: Palette.surface,
      surfaceContainerHighest: Palette.surface,
      surfaceTint: Palette.surface,
      inverseSurface: Palette.ink,
      onInverseSurface: Palette.edgeLight,
      inversePrimary: Palette.paper,
      outline: Palette.edgeDark,
      outlineVariant: Palette.edgeDark,
      shadow: Colors.transparent,
      scrim: Palette.desk,
    ),
    textTheme: TextTheme(
      displayLarge: ink(text.largeNumber),
      displayMedium: ink(text.largeNumber),
      displaySmall: ink(text.largeNumber),
      headlineLarge: ink(text.heading),
      headlineMedium: ink(text.heading),
      headlineSmall: ink(text.heading),
      titleLarge: ink(text.titleBar),
      titleMedium: body,
      titleSmall: body,
      bodyLarge: body,
      bodyMedium: body,
      bodySmall: body,
      labelLarge: ink(text.button),
      labelMedium: body,
      labelSmall: body,
    ),
    scaffoldBackgroundColor: Palette.desk,
    canvasColor: Palette.surface,
    shadowColor: Colors.transparent,
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    hoverColor: Palette.paper,
    focusColor: Palette.paper,
    iconTheme: const IconThemeData(color: Palette.ink),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const _NoTransition(),
      },
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Palette.ink,
      selectionColor: Palette.amber,
      selectionHandleColor: Palette.blue,
    ),
    inputDecorationTheme: const InputDecorationThemeData(
      filled: true,
      fillColor: Palette.paper,
      hoverColor: Palette.paper,
      border: inputEdge,
      enabledBorder: inputEdge,
      focusedBorder: inputEdge,
      disabledBorder: inputEdge,
      errorBorder: inputEdge,
      focusedErrorBorder: inputEdge,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: const BoxDecoration(
        color: Palette.paper,
        border: AppEdge.flat,
      ),
      textStyle: body,
      padding: const EdgeInsets.all(8),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Palette.surface,
      barrierColor: Palette.desk,
      elevation: 0,
      shape: AppEdge.raised,
      titleTextStyle: ink(text.titleBar),
      contentTextStyle: body,
    ),
    scrollbarTheme: const ScrollbarThemeData(
      radius: Radius.zero,
      thickness: WidgetStatePropertyAll(12),
      thumbColor: WidgetStatePropertyAll(Palette.edgeDark),
      trackColor: WidgetStatePropertyAll(Palette.surface),
      trackBorderColor: WidgetStatePropertyAll(Palette.edgeDark),
    ),
    dividerTheme: const DividerThemeData(
      color: Palette.edgeDark,
      thickness: AppEdge.width,
    ),
    cardTheme: const CardThemeData(
      color: Palette.surface,
      elevation: 0,
      shape: AppEdge.raised,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.blue,
      foregroundColor: Palette.edgeLight,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(style: flatButton),
    outlinedButtonTheme: OutlinedButtonThemeData(style: flatButton),
    textButtonTheme: TextButtonThemeData(style: flatButton),
    elevatedButtonTheme: ElevatedButtonThemeData(style: flatButton),
    iconButtonTheme: IconButtonThemeData(style: flatButton),
    segmentedButtonTheme: SegmentedButtonThemeData(style: flatButton),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      shape: square,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: Palette.surface,
      elevation: 0,
      shape: AppEdge.raised,
    ),
    menuTheme: const MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Palette.surface),
        elevation: WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(framed),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Palette.paper,
      contentTextStyle: body,
      elevation: 0,
      shape: AppEdge.raised,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.surface,
      elevation: 0,
      modalElevation: 0,
      modalBarrierColor: Palette.desk,
      shape: square,
    ),
    checkboxTheme: const CheckboxThemeData(shape: square),
    chipTheme: const ChipThemeData(
      shape: square,
      elevation: 0,
      pressElevation: 0,
    ),
    listTileTheme: const ListTileThemeData(shape: square),
    expansionTileTheme: const ExpansionTileThemeData(
      shape: square,
      collapsedShape: square,
    ),
    tabBarTheme: TabBarThemeData(
      indicator: const BoxDecoration(color: Palette.paper),
      labelColor: Palette.ink,
      unselectedLabelColor: Palette.ink,
      labelStyle: text.button,
      unselectedLabelStyle: text.button,
      splashFactory: NoSplash.splashFactory,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Palette.green,
      linearTrackColor: Palette.paper,
      borderRadius: BorderRadius.zero,
    ),
  );
}

/// Scrolling without the stretching or glowing at the ends.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// Views change in one step.
class _NoTransition extends PageTransitionsBuilder {
  const _NoTransition();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

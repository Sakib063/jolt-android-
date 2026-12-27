import 'package:material_ui/material_ui.dart';

import 'models/job_enums.dart';

const _body = 'Barlow';
const _heading = 'Barlow Condensed';
const _amber = Color(0xFFFFC247);
const _line = Color(0xFF2A3245);

/// The app is dark on every phone, like a departures board.
final appTheme = _theme(
  ColorScheme.fromSeed(
    seedColor: const Color(0xFF2F55E0),
    brightness: Brightness.dark,
  ).copyWith(
    primary: _amber,
    onPrimary: const Color(0xFF1B1400),
    surface: const Color(0xFF0F1420),
    onSurface: const Color(0xFFF3F0E6),
    onSurfaceVariant: const Color(0xFFA5ADC0),
    surfaceContainerLow: const Color(0xFF1A2132),
    surfaceContainerHigh: const Color(0xFF1A2132),
    surfaceContainerHighest: _line,
    outlineVariant: _line,
    inverseSurface: const Color(0xFFF3F0E6),
    onInverseSurface: const Color(0xFF0F1420),
    inversePrimary: const Color(0xFF7A4B00),
  ),
);

ThemeData _theme(ColorScheme colors) {
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
  );
  // An underline border keeps the label inside the filled box
  UnderlineInputBorder border(Color color) => UnderlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color, width: 2),
  );
  TextStyle heading(double size, [FontWeight weight = FontWeight.w700]) =>
      TextStyle(
        color: colors.onSurface,
        fontFamily: _heading,
        fontSize: size,
        fontWeight: weight,
        height: 1.1,
        letterSpacing: 0,
      );
  const button = TextStyle(
    fontFamily: _body,
    fontSize: 17,
    fontWeight: FontWeight.w600,
  );

  return ThemeData(
    colorScheme: colors,
    fontFamily: _body,
    textTheme: TextTheme(
      headlineLarge: heading(42),
      titleLarge: heading(26),
      titleMedium: heading(21, FontWeight.w600),
      bodyLarge: const TextStyle(fontSize: 17, height: 1.4, letterSpacing: 0),
      bodyMedium: const TextStyle(fontSize: 15, height: 1.4, letterSpacing: 0),
    ),
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarThemeData(
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: heading(26),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: DividerThemeData(
      color: colors.outlineVariant,
      space: 1,
      thickness: 1,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.surfaceContainerHighest,
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(colors.primary),
      errorBorder: border(colors.error),
      focusedErrorBorder: border(colors.error),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: rounded,
        textStyle: button,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: rounded,
        textStyle: button,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surfaceContainerHighest,
      selectedColor: colors.primary,
      side: BorderSide.none,
      showCheckmark: false,
      labelPadding: const EdgeInsets.symmetric(horizontal: 3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      labelStyle: TextStyle(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onPrimary
              : colors.onSurface,
        ),
        fontFamily: _body,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: rounded,
    ),
  );
}

extension StageColors on ColorScheme {
  Color forStage(JobStage stage) => switch (stage) {
    JobStage.interviews => const Color(0xFF8FA8FF),
    JobStage.pending => const Color(0xFFFFBE55),
    JobStage.rejected => const Color(0xFFFF8597),
  };

  /// A background carrying a hint of the stage's colour.
  Color tintFor(JobStage stage) =>
      Color.alphaBlend(forStage(stage).withValues(alpha: 0.16), surface);
}

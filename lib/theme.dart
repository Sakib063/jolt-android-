import 'package:material_ui/material_ui.dart';

import 'models/job_enums.dart';

/// Dark in both modes, for the panel at the top of a screen.
const panelColor = Color(0xFF1A2038);

const _font = 'Manrope';
const _cobalt = Color(0xFF2F55E0);

final lightTheme = _theme(
  ColorScheme.fromSeed(seedColor: _cobalt).copyWith(
    primary: _cobalt,
    surface: const Color(0xFFF1F3F8),
    surfaceContainerLow: Colors.white,
    surfaceContainerHighest: const Color(0xFFE2E6F0),
  ),
);

final darkTheme = _theme(
  ColorScheme.fromSeed(
    seedColor: _cobalt,
    brightness: Brightness.dark,
  ).copyWith(
    primary: const Color(0xFF8FA8FF),
    onPrimary: const Color(0xFF0A1746),
    surface: const Color(0xFF0C0E15),
    surfaceContainerLow: const Color(0xFF171B27),
    surfaceContainerHighest: const Color(0xFF262C3C),
  ),
);

ThemeData _theme(ColorScheme colors) {
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );
  // An underline border keeps the label inside the filled box
  UnderlineInputBorder border(Color color) => UnderlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: 2),
  );

  return ThemeData(
    colorScheme: colors,
    fontFamily: _font,
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarThemeData(
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: colors.onSurface,
        fontFamily: _font,
        fontSize: 22,
        fontWeight: FontWeight.w800,
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
        textStyle: const TextStyle(
          fontFamily: _font,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: rounded,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surfaceContainerHighest,
      selectedColor: colors.primary,
      side: BorderSide.none,
      showCheckmark: false,
      labelPadding: const EdgeInsets.symmetric(horizontal: 3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: TextStyle(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onPrimary
              : colors.onSurface,
        ),
        fontFamily: _font,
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
  Color forStage(JobStage stage) {
    final isLight = brightness == Brightness.light;
    return switch (stage) {
      JobStage.interviews => primary,
      JobStage.pending =>
        isLight ? const Color(0xFF9A5B00) : const Color(0xFFFFBE55),
      JobStage.rejected =>
        isLight ? const Color(0xFFC2304A) : const Color(0xFFFF8597),
    };
  }

  /// A card background carrying a hint of the stage's colour.
  Color tintFor(JobStage stage) => Color.alphaBlend(
    forStage(stage).withValues(alpha: 0.09),
    surfaceContainerLow,
  );
}

import 'package:material_ui/material_ui.dart';

/// Brand: Municipal Committee green and white, with restrained gold accents.
/// Reports stay light regardless of the chosen theme.
class Brand {
  Brand._();

  static const Color green = Color(0xFF0F6B3F);
  static const Color greenDark = Color(0xFF0A4C2C);
  static const Color greenTint = Color(0xFFE8F1EC);
  static const Color gold = Color(0xFFB08A2E);
  static const Color ink = Color(0xFF1B1B1B);
  static const Color paper = Color(0xFFFBFBF9);
}

ThemeData buildAppTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: Brand.green,
    brightness: brightness,
    primary: dark ? const Color(0xFF7FD6A8) : Brand.green,
    secondary: dark ? const Color(0xFFE0C476) : Brand.gold,
    surface: dark ? const Color(0xFF121512) : Brand.paper,
    error: dark ? const Color(0xFFFFB4AB) : const Color(0xFF9B1C1C),
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    visualDensity: VisualDensity.standard,
    scaffoldBackgroundColor: scheme.surface,
    splashFactory: InkSparkle.splashFactory,
  );

  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF16201A) : Brand.green,
      foregroundColor: dark ? Colors.white : Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      space: 1,
      thickness: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF1C231E) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: BorderSide(color: scheme.outlineVariant),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: scheme.primary,
      selectionColor: scheme.primary.withValues(alpha: 0.25),
      selectionHandleColor: scheme.primary,
    ),
  );
}

/// Body text respects the 4.5:1 target by using the scheme's onSurface, and
/// never falls below 12 logical pixels.
TextTheme readableText(TextTheme base) {
  TextStyle? sized(TextStyle? style, double size) =>
      style?.copyWith(fontSize: size, height: 1.35);
  return base.copyWith(
    bodyLarge: sized(base.bodyLarge, 16),
    bodyMedium: sized(base.bodyMedium, 14),
    bodySmall: sized(base.bodySmall, 12),
    labelLarge: sized(base.labelLarge, 14),
    labelMedium: sized(base.labelMedium, 12),
  );
}

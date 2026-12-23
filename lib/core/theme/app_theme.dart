import 'package:material_ui/material_ui.dart';

/// Semantic colors. The raw brand constants are brightness-agnostic;
/// anything drawn as text or an icon MUST go through [AppColors.correct],
/// [AppColors.wrong] or [AppColors.warning], which return a shade that
/// meets WCAG AA (>= 4.5:1) against the current theme's surfaces.
class AppColors {
  static const Color seed = Color(0xFF6D4C41); // bronze brown
  static const Color heroA = Color(0xFF3E2723);
  static const Color heroB = Color(0xFF8D6E63);
  static const Color gold = Color(0xFFFFD54F);

  // Light-theme shades: AA on surface (#F7F9FE) and cards.
  static const Color _correctLight = Color(0xFF1B7340); // 5.6:1 / 5.0:1
  static const Color _wrongLight = Color(0xFFB3261E); //   6.2:1 / 5.6:1
  static const Color _warningLight = Color(0xFF7A4E00); // 6.8:1 / 6.1:1

  // Dark-theme shades: AA on dark surface and cards.
  static const Color _correctDark = Color(0xFF7BD89B); // 10.7:1
  static const Color _wrongDark = Color(0xFFF2B8B5); //   10.8:1
  static const Color _warningDark = Color(0xFFF2C66D); // 11.5:1

  static bool _isLight(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light;

  static Color correct(BuildContext context) =>
      _isLight(context) ? _correctLight : _correctDark;
  static Color wrong(BuildContext context) =>
      _isLight(context) ? _wrongLight : _wrongDark;
  static Color warning(BuildContext context) =>
      _isLight(context) ? _warningLight : _warningDark;

  /// Translucent fill behind a correct/wrong choice tile. Alpha only,
  /// drawn under regular onSurface text, so it carries no contrast duty.
  static Color correctFill(BuildContext context) =>
      correct(context).withValues(alpha: 0.12);
  static Color wrongFill(BuildContext context) =>
      wrong(context).withValues(alpha: 0.12);
}

class AppTheme {
  static ThemeData build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    );
    final base = ThemeData(brightness: brightness).textTheme;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'PT Serif',
      fontFamilyFallback: const ['Almarai', 'AppGlyphs'],
      // Large, clear type for long study sessions: question text 22,
      // choices and body 17, minimum label size 13.
      textTheme: base
          .apply(
            fontFamily: 'PT Serif',
            fontFamilyFallback: const ['Almarai', 'AppGlyphs'],
          )
          .copyWith(
            titleLarge: const TextStyle(
              fontSize: 22,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
            titleMedium: const TextStyle(
              fontSize: 18,
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
            bodyLarge: const TextStyle(fontSize: 18, height: 1.45),
            bodyMedium: const TextStyle(fontSize: 17, height: 1.45),
            bodySmall: const TextStyle(fontSize: 14, height: 1.4),
            labelLarge: const TextStyle(
              fontSize: 16,
              height: 1.3,
              fontWeight: FontWeight.w600,
            ),
            labelMedium: const TextStyle(fontSize: 14, height: 1.3),
            labelSmall: const TextStyle(fontSize: 13, height: 1.3),
          )
          .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF8F4F1)
          : null,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: brightness == Brightness.light
            ? Colors.white
            : scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      appBarTheme: const AppBarTheme(centerTitle: false),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

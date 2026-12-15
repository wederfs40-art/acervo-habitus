import 'package:flutter/material.dart';

/// Design System inédito do Acervo & Habitus:
/// Paleta em Azul-Marinho Profundo, Cinza-Ardósia e detalhes em Âmbar/Dourado.
class AppTheme {
  static const Color navyDeep = Color(0xFF0D1B2A);
  static const Color navySurface = Color(0xFF1B263B);
  static const Color slateGray = Color(0xFF415A77);
  static const Color slateMuted = Color(0xFF778DA9);
  static const Color amberGold = Color(0xFFE09F3E);
  static const Color amberSoft = Color(0xFFF4D58D);

  static const Color statusValid = Color(0xFF2E7D32);
  static const Color statusWarning = Color(0xFFED6C02);
  static const Color statusExpired = Color(0xFFC62828);

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: navyDeep,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFD6E2F0),
      onPrimaryContainer: navyDeep,
      secondary: slateGray,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE2E8F0),
      onSecondaryContainer: navySurface,
      tertiary: amberGold,
      onTertiary: navyDeep,
      tertiaryContainer: Color(0xFFFFF0D4),
      onTertiaryContainer: Color(0xFF3E2700),
      error: statusExpired,
      onError: Colors.white,
      surface: Color(0xFFF6F8FA),
      onSurface: navyDeep,
      surfaceContainerHighest: Color(0xFFE8EDF2),
      onSurfaceVariant: slateGray,
      outline: Color(0xFFCBD5E1),
    );

    return _baseTheme(colorScheme);
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: amberGold,
      onPrimary: navyDeep,
      primaryContainer: navySurface,
      onPrimaryContainer: amberSoft,
      secondary: slateMuted,
      onSecondary: navyDeep,
      secondaryContainer: Color(0xFF24344D),
      onSecondaryContainer: Colors.white,
      tertiary: amberSoft,
      onTertiary: navyDeep,
      tertiaryContainer: Color(0xFF3D2E14),
      onTertiaryContainer: amberSoft,
      error: Color(0xFFEF5350),
      onError: navyDeep,
      surface: navyDeep,
      onSurface: Color(0xFFE8EDF2),
      surfaceContainerHighest: navySurface,
      onSurfaceVariant: slateMuted,
      outline: Color(0xFF334155),
    );

    return _baseTheme(colorScheme);
  }

  static ThemeData _baseTheme(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.brightness == Brightness.light
            ? Colors.white
            : navySurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.4)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.brightness == Brightness.light
            ? Colors.white
            : navySurface,
        indicatorColor: amberGold.withValues(alpha: 0.22),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: amberGold,
        foregroundColor: navyDeep,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Design System do Acervo & Habitus inspirado na identidade do CTREC:
/// Preto/Grafite (#141414 / #1E1E1E), Dourado Metálico (#D4AF37),
/// Verde Bandeira (#0F6B35) e Amarelo Ouro (#F2C900).
class AppTheme {
  static const Color navyDeep = Color(0xFF141414); // Preto Grafite
  static const Color navySurface = Color(0xFF1E1E1E); // Superfície Escura
  static const Color slateGray = Color(0xFF0F6B35); // Verde Bandeira CTREC
  static const Color slateMuted = Color(0xFF9E9E9E); // Cinza Neutro
  static const Color amberGold = Color(0xFFD4AF37); // Dourado Metálico CTREC
  static const Color amberSoft = Color(0xFFF2C900); // Amarelo Ouro CTREC

  static const Color statusValid = Color(0xFF0F6B35);
  static const Color statusWarning = Color(0xFFF2C900);
  static const Color statusExpired = Color(0xFFC62828);

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: navyDeep,
      onPrimary: amberSoft,
      primaryContainer: Color(0xFFF5E9C3),
      onPrimaryContainer: navyDeep,
      secondary: slateGray,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFD8EFE0),
      onSecondaryContainer: Color(0xFF083D1D),
      tertiary: amberGold,
      onTertiary: navyDeep,
      tertiaryContainer: Color(0xFFFFF3CC),
      onTertiaryContainer: Color(0xFF3A2D00),
      error: statusExpired,
      onError: Colors.white,
      surface: Color(0xFFF7F7F5),
      onSurface: navyDeep,
      surfaceContainerHighest: Color(0xFFE9E9E4),
      onSurfaceVariant: Color(0xFF4A4A4A),
      outline: Color(0xFFD0CEC4),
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
      secondary: slateGray,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFF123821),
      onSecondaryContainer: Color(0xFFC8E6D2),
      tertiary: amberSoft,
      onTertiary: navyDeep,
      tertiaryContainer: Color(0xFF332B0E),
      onTertiaryContainer: amberSoft,
      error: Color(0xFFEF5350),
      onError: navyDeep,
      surface: navyDeep,
      onSurface: Color(0xFFF2F2EE),
      surfaceContainerHighest: navySurface,
      onSurfaceVariant: slateMuted,
      outline: Color(0xFF333333),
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
        indicatorColor: amberGold.withValues(alpha: 0.24),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: amberGold,
        foregroundColor: navyDeep,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

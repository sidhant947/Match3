import 'package:material_ui/material_ui.dart';
import 'app_theme_skin.dart';

class AppTheme {
  AppTheme._();

  static ThemeData _build(AppThemeSkin skin) {
    return ThemeData(
      brightness: skin.brightness,
      scaffoldBackgroundColor: skin.canvas,
      colorScheme: ColorScheme(
        brightness: skin.brightness,
        primary: skin.primaryAccent,
        onPrimary: skin.primaryAccent.computeLuminance() > 0.5
            ? const Color(0xFF111113)
            : Colors.white,
        secondary: skin.accent,
        onSecondary: Colors.white,
        error: skin.danger,
        onError: Colors.white,
        surface: skin.surface,
        onSurface: skin.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: skin.textPrimary,
          letterSpacing: 0.2,
        ),
        iconTheme: IconThemeData(color: skin.textPrimary),
      ),
      dividerTheme: DividerThemeData(
        color: skin.border,
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: skin.textPrimary,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: skin.textPrimary,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: skin.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: skin.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: skin.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: skin.textSecondary,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: skin.textPrimary,
        ),
      ),
    );
  }

  static ThemeData get dark => _build(AppThemeSkin.darkSkin);
  static ThemeData get light => _build(AppThemeSkin.lightSkin);
}

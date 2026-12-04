import 'package:material_ui/material_ui.dart';

class AppThemeSkin {
  final String id;
  final String name;
  final Color canvas;
  final Color surface;
  final Color surfaceSubtle;
  final Color border;
  final Color primaryAccent;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Color danger;
  final Color success;
  final Brightness brightness;

  const AppThemeSkin({
    required this.id,
    required this.name,
    required this.canvas,
    required this.surface,
    required this.surfaceSubtle,
    required this.border,
    required this.primaryAccent,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.danger,
    required this.success,
    this.brightness = Brightness.dark,
  });

  static const AppThemeSkin darkSkin = AppThemeSkin(
    id: 'dark',
    name: 'Dark',
    canvas: Color(0xFF111113),
    surface: Color(0xFF1A1A1D),
    surfaceSubtle: Color(0xFF232327),
    border: Color(0xFF2C2C32),
    primaryAccent: Color(0xFFF4F4F5),
    accent: Color(0xFFFF6B4A),
    textPrimary: Color(0xFFF4F4F5),
    textSecondary: Color(0xFF8E8E93),
    danger: Color(0xFFFF4D4D),
    success: Color(0xFF4ECCA3),
    brightness: Brightness.dark,
  );

  static const AppThemeSkin lightSkin = AppThemeSkin(
    id: 'light',
    name: 'Light',
    canvas: Color(0xFFF7F5F0),
    surface: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEEECE6),
    border: Color(0xFFE2DFD7),
    primaryAccent: Color(0xFF18181B),
    accent: Color(0xFFE5484D),
    textPrimary: Color(0xFF18181B),
    textSecondary: Color(0xFF71717A),
    danger: Color(0xFFE5484D),
    success: Color(0xFF16A34A),
    brightness: Brightness.light,
  );

  static const List<AppThemeSkin> allSkins = [darkSkin, lightSkin];

  static AppThemeSkin getSkin(
    String? themeId, [
    Brightness? platformBrightness,
  ]) {
    if (themeId == 'system') {
      return platformBrightness == Brightness.light ? lightSkin : darkSkin;
    }
    if (themeId == 'light') {
      return lightSkin;
    }
    return darkSkin;
  }
}

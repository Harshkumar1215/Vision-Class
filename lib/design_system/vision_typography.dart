import 'package:material_ui/material_ui.dart';

abstract final class VisionTypography {
  static const _fallbacks = ['Noto Sans Devanagari', 'Noto Sans'];

  static TextStyle _style(double size, FontWeight weight) => TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: _fallbacks,
    fontSize: size,
    fontWeight: weight,
    height: 1.35,
  );

  static TextTheme textTheme(Color primary, Color secondary) => TextTheme(
    displayLarge: _style(32, FontWeight.w700).copyWith(color: primary),
    headlineLarge: _style(26, FontWeight.w600).copyWith(color: primary),
    headlineMedium: _style(24, FontWeight.w600).copyWith(color: primary),
    titleLarge: _style(20, FontWeight.w600).copyWith(color: primary),
    titleMedium: _style(17, FontWeight.w500).copyWith(color: primary),
    titleSmall: _style(16, FontWeight.w500).copyWith(color: primary),
    bodyLarge: _style(17, FontWeight.w400).copyWith(color: primary),
    bodyMedium: _style(14, FontWeight.w400).copyWith(color: secondary),
    bodySmall: _style(12, FontWeight.w500).copyWith(color: secondary),
    labelLarge: _style(16, FontWeight.w600).copyWith(color: primary),
    labelMedium: _style(12, FontWeight.w500).copyWith(color: secondary),
  );

  static TextStyle question(Color color, {double fontSize = 20}) =>
      _style(fontSize, FontWeight.w500).copyWith(color: color);

  static TextStyle score(Color color) =>
      _style(38, FontWeight.w700).copyWith(color: color);
}

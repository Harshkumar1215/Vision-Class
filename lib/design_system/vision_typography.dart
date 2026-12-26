import 'package:material_ui/material_ui.dart';

abstract final class VisionTypography {
  static const _fallbacks = ['Noto Sans Devanagari', 'Noto Sans', 'Roboto'];

  static TextStyle _style(double size, FontWeight weight) => TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontFamilyFallback: _fallbacks,
    fontSize: size,
    fontWeight: weight,
    height: 1.4,
  );

  static TextTheme textTheme(Color primary, Color secondary) => TextTheme(
    displayLarge: _style(30, FontWeight.w700).copyWith(color: primary),
    headlineLarge: _style(24, FontWeight.w600).copyWith(color: primary),
    headlineMedium: _style(22, FontWeight.w600).copyWith(color: primary),
    titleLarge: _style(20, FontWeight.w600).copyWith(color: primary),
    titleMedium: _style(16, FontWeight.w500).copyWith(color: primary),
    titleSmall: _style(16, FontWeight.w500).copyWith(color: primary),
    bodyLarge: _style(16, FontWeight.w400).copyWith(color: primary),
    bodyMedium: _style(14, FontWeight.w400).copyWith(color: secondary),
    bodySmall: _style(13, FontWeight.w500).copyWith(color: secondary),
    labelLarge: _style(15, FontWeight.w600).copyWith(color: primary),
    labelMedium: _style(13, FontWeight.w500).copyWith(color: secondary),
  );

  static TextStyle? chapterTitle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
      );

  static TextStyle question(Color color, {double fontSize = 18}) =>
      _style(fontSize, FontWeight.w500).copyWith(color: color);

  static TextStyle score(Color color) =>
      _style(38, FontWeight.w700).copyWith(color: color);
}

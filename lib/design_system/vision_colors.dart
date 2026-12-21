import 'package:material_ui/material_ui.dart';

abstract final class VisionColors {
  static const deepNavy = Color(0xFF142650);
  static const royalBlue = Color(0xFF2456D8);
  static const lightBlue = Color(0xFFE3EBFF);
  static const goldenYellow = Color(0xFFF5BC50);
  static const emeraldGreen = Color(0xFF16A34A);
  static const crimsonRed = Color(0xFFDC2626);
  static const purple = Color(0xFF7C3AED);
  static const orange = Color(0xFFD97706);
  static const lightBackground = Color(0xFFF3F6FC);
  static const white = Color(0xFFFFFFFF);
  static const primaryText = Color(0xFF172033);
  static const secondaryText = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const darkBackground = Color(0xFF0B1220);
  static const darkCard = Color(0xFF172338);
  static const disabled = Color(0xFFE5E7EB);
  static const darkSecondaryText = Color(0xFFB8C2D3);

  static const premiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepNavy, royalBlue],
  );
}

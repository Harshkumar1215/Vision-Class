import 'package:material_ui/material_ui.dart';

abstract final class VisionColors {
  static const oceanBlue = Color(0xFF356C91);
  static const sageGreen = Color(0xFF729B89);
  static const warmGold = Color(0xFFD6A94D);

  static const appBackground = Color(0xFFF5F8F6);
  static const cardBackground = Color(0xFFFFFFFF);
  static const secondarySurface = Color(0xFFEDF3F0);
  static const primaryText = Color(0xFF203A45);
  static const secondaryText = Color(0xFF5F727A);
  static const cardBorder = Color(0xFFDCE7E1);

  static const softBlue = Color(0xFFE5EFF4);
  static const softMint = Color(0xFFE5F0EA);
  static const softLavender = Color(0xFFECEAF3);
  static const softCream = Color(0xFFFFF3D9);
  static const softError = Color(0xFFF6E7E4);
  static const success = Color(0xFF56896B);
  static const error = Color(0xFFB95F59);
  static const selectedOption = Color(0xFFDCEBF2);
  static const hintBackground = Color(0xFFFFF3D9);
  static const hintText = Color(0xFF80611F);

  static const darkBackground = Color(0xFF14211F);
  static const darkCard = Color(0xFF1F302D);
  static const darkSecondarySurface = Color(0xFF293B36);
  static const darkPrimary = Color(0xFF8CB5C7);
  static const darkSage = Color(0xFF8EB5A0);
  static const darkPrimaryText = Color(0xFFEDF4F0);
  static const darkSecondaryText = Color(0xFFB0C1B9);
  static const darkBorder = Color(0xFF3B5048);
  static const darkSelectedOption = Color(0xFF29443F);
  static const darkHintBackground = Color(0xFF3B3626);
  static const darkHintText = Color(0xFFE2C779);
  static const darkSuccess = Color(0xFF8FC4A0);
  static const darkError = Color(0xFFE08A80);
  static const darkErrorSurface = Color(0xFF48302D);

  static const white = cardBackground;
  static const deepNavy = primaryText;
  static const royalBlue = oceanBlue;
  static const lightBlue = softBlue;
  static const goldenYellow = warmGold;
  static const emeraldGreen = success;
  static const crimsonRed = error;
  static const purple = Color(0xFF77698F);
  static const orange = Color(0xFFB77D49);
  static const lightBackground = appBackground;
  static const border = cardBorder;
  static const disabled = Color(0xFFE2E9E5);

  static const premiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [softMint, softBlue],
  );
}

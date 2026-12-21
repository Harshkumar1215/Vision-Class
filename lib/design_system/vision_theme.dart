import 'package:material_ui/material_ui.dart';

import 'vision_colors.dart';
import 'vision_motion.dart';
import 'vision_spacing.dart';
import 'vision_typography.dart';

abstract final class VisionTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final background = dark
        ? VisionColors.darkBackground
        : VisionColors.lightBackground;
    final surface = dark ? VisionColors.darkCard : VisionColors.white;
    final primaryText = dark ? VisionColors.white : VisionColors.primaryText;
    final secondaryText = dark
        ? VisionColors.darkSecondaryText
        : VisionColors.secondaryText;
    final border = dark
        ? VisionColors.secondaryText.withValues(alpha: 0.35)
        : VisionColors.border;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: VisionColors.royalBlue,
      onPrimary: VisionColors.white,
      secondary: VisionColors.goldenYellow,
      onSecondary: VisionColors.deepNavy,
      error: VisionColors.crimsonRed,
      onError: VisionColors.white,
      surface: surface,
      onSurface: primaryText,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: VisionTypography.textTheme(primaryText, secondaryText),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: VisionPageTransitionsBuilder(),
          TargetPlatform.iOS: VisionPageTransitionsBuilder(),
          TargetPlatform.windows: VisionPageTransitionsBuilder(),
          TargetPlatform.linux: VisionPageTransitionsBuilder(),
          TargetPlatform.macOS: VisionPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: background,
        foregroundColor: primaryText,
        titleTextStyle: VisionTypography.textTheme(
          primaryText,
          secondaryText,
        ).titleLarge,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 1,
        shadowColor: VisionColors.deepNavy.withValues(alpha: 0.08),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
          side: BorderSide(color: border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(VisionSpacing.buttonHeight),
          backgroundColor: VisionColors.royalBlue,
          foregroundColor: VisionColors.white,
          disabledBackgroundColor: VisionColors.disabled,
          disabledForegroundColor: VisionColors.secondaryText,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VisionSpacing.buttonRadius),
          ),
          textStyle: VisionTypography.textTheme(
            primaryText,
            secondaryText,
          ).labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(VisionSpacing.buttonHeight),
          foregroundColor: VisionColors.royalBlue,
          side: const BorderSide(color: VisionColors.royalBlue),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VisionSpacing.buttonRadius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(
            VisionSpacing.touchTarget,
            VisionSpacing.touchTarget,
          ),
          foregroundColor: VisionColors.royalBlue,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        constraints: const BoxConstraints(minHeight: VisionSpacing.inputHeight),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VisionSpacing.buttonRadius),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VisionSpacing.buttonRadius),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VisionSpacing.buttonRadius),
          borderSide: const BorderSide(color: VisionColors.royalBlue, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: VisionSpacing.navigationHeight,
        backgroundColor: surface,
        indicatorColor: VisionColors.lightBlue,
        labelTextStyle: WidgetStatePropertyAll(
          VisionTypography.textTheme(primaryText, secondaryText).labelMedium,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: VisionSpacing.divider,
      ),
      listTileTheme: const ListTileThemeData(
        minTileHeight: VisionSpacing.touchTarget,
        iconColor: VisionColors.secondaryText,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VisionSpacing.buttonRadius),
        ),
      ),
    );
  }
}

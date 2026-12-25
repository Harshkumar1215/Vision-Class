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
        : VisionColors.appBackground;
    final surface = dark ? VisionColors.darkCard : VisionColors.cardBackground;
    final secondarySurface = dark
        ? VisionColors.darkSecondarySurface
        : VisionColors.secondarySurface;
    final primary = dark ? VisionColors.darkPrimary : VisionColors.oceanBlue;
    final secondary = dark ? VisionColors.darkSage : VisionColors.sageGreen;
    final primaryText = dark
        ? VisionColors.darkPrimaryText
        : VisionColors.primaryText;
    final secondaryText = dark
        ? VisionColors.darkSecondaryText
        : VisionColors.secondaryText;
    final border = dark ? VisionColors.darkBorder : VisionColors.cardBorder;
    final onPrimary = dark ? VisionColors.darkBackground : VisionColors.white;

    final scheme =
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: onPrimary,
          secondary: secondary,
          onSecondary: primaryText,
          tertiary: VisionColors.warmGold,
          onTertiary: VisionColors.primaryText,
          error: dark ? VisionColors.darkError : VisionColors.error,
          onError: dark ? VisionColors.darkBackground : VisionColors.white,
          surface: surface,
          onSurface: primaryText,
          surfaceContainerLow: secondarySurface,
          surfaceContainerHighest: secondarySurface,
          outline: border,
          outlineVariant: border,
          surfaceTint: Colors.transparent,
        );

    final textTheme = VisionTypography.textTheme(primaryText, secondaryText);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(VisionSpacing.buttonRadius),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      textTheme: textTheme,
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
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shadowColor: (dark ? Colors.black : VisionColors.primaryText)
            .withValues(alpha: 0.045),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
          side: BorderSide(color: border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(VisionSpacing.touchTarget),
          backgroundColor: primary,
          foregroundColor: onPrimary,
          disabledBackgroundColor: VisionColors.disabled,
          disabledForegroundColor: VisionColors.secondaryText,
          elevation: 0,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(VisionSpacing.touchTarget),
          backgroundColor: primary,
          foregroundColor: onPrimary,
          disabledBackgroundColor: VisionColors.disabled,
          disabledForegroundColor: VisionColors.secondaryText,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(VisionSpacing.touchTarget),
          foregroundColor: primary,
          side: BorderSide(color: primary),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(
            VisionSpacing.touchTarget,
            VisionSpacing.touchTarget,
          ),
          foregroundColor: primary,
          textStyle: textTheme.labelLarge,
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
        hintStyle: textTheme.bodyMedium?.copyWith(color: secondaryText),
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
          borderSide: BorderSide(color: primary, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: VisionSpacing.navigationHeight,
        backgroundColor: surface,
        indicatorColor: dark
            ? VisionColors.darkSelectedOption
            : VisionColors.softBlue,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? primary
                : secondaryText,
          );
        }),
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: secondarySurface,
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: VisionSpacing.divider,
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: VisionSpacing.touchTarget,
        iconColor: secondaryText,
        textColor: primaryText,
      ),
      iconTheme: IconThemeData(color: secondaryText),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark
            ? VisionColors.darkSecondarySurface
            : VisionColors.primaryText,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: VisionColors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VisionSpacing.buttonRadius),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 1,
      ),
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashColor: primary.withValues(alpha: 0.08),
      highlightColor: primary.withValues(alpha: 0.04),
      hoverColor: primary.withValues(alpha: 0.04),
      focusColor: primary.withValues(alpha: 0.08),
      dividerColor: border,
      applyElevationOverlayColor: dark,
    );
  }
}

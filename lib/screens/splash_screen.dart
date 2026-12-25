import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_spacing.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _splashDuration = Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();
    _initializeOfflineSession();
    Future<void>.delayed(_splashDuration, () {
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
    });
  }

  Future<void> _initializeOfflineSession() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt('selected_class', 10);
    await preferences.setBool('class_selected', true);
    await preferences.setString('offline_uid', 'vision_class_offline');
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark
        ? VisionColors.darkPrimaryText
        : VisionColors.primaryText;
    final secondaryText = dark
        ? VisionColors.darkSecondaryText
        : VisionColors.secondaryText;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: dark
              ? const LinearGradient(
                  colors: [
                    VisionColors.darkSecondarySurface,
                    VisionColors.darkBackground,
                  ],
                )
              : VisionColors.premiumGradient,
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'lib/logo.png',
                height: 120,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.school_outlined,
                  size: 96,
                  color: textColor,
                ),
              ),
              const SizedBox(height: VisionSpacing.item),
              const Text(
                'Vision Class',
                style: TextStyle(
                  color: textColor,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: VisionSpacing.tiny),
              const Text(
                'पढ़ें • अभ्यास करें • सफलता पाएं',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: VisionSpacing.section),
              const Text(
                'बिहार बोर्ड • कक्षा 10वीं',
                style: TextStyle(
                  color: dark ? VisionColors.darkSage : VisionColors.sageGreen,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: VisionSpacing.section),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: dark
                      ? VisionColors.darkPrimary
                      : VisionColors.oceanBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

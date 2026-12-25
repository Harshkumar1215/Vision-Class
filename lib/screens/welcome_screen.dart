import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(VisionSpacing.screen),
        children: [
          const SizedBox(height: VisionSpacing.section),
          Center(
            child: Image.asset(
              'lib/logo.png',
              height: 110,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.school_outlined,
                size: 80,
                color: VisionColors.royalBlue,
              ),
            ),
          ),
          const SizedBox(height: VisionSpacing.item),
          Text(
            'Vision Class',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: VisionColors.royalBlue,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: VisionSpacing.tiny),
          Text(
            'पढ़ें • अभ्यास करें • सफलता पाएं',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: VisionColors.secondaryText,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: VisionSpacing.small),
          const Center(
            child: VisionBadge(
              label: 'बिहार बोर्ड · कक्षा 10वीं',
              color: VisionColors.lightBlue,
              textColor: VisionColors.royalBlue,
            ),
          ),
          const SizedBox(height: VisionSpacing.section),
          Container(
            padding: const EdgeInsets.all(VisionSpacing.card),
            decoration: BoxDecoration(
              gradient: VisionColors.premiumGradient,
              borderRadius: BorderRadius.circular(VisionSpacing.bannerRadius),
              boxShadow: [
                BoxShadow(
                  color: VisionColors.deepNavy.withValues(alpha: 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'आज की मेहनत, कल की सफलता।',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: VisionColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: VisionSpacing.small),
                Text(
                  'संपूर्ण पाठ्यक्रम के अध्यायवार MCQ अभ्यास, बोर्ड पैटर्न टेस्ट और अपनी प्रगति का विश्लेषण।',
                  style: TextStyle(
                    color: VisionColors.white.withValues(alpha: 0.88),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: VisionSpacing.item),
                _FeatureRow(
                  icon: Icons.menu_book_outlined,
                  text: 'अध्यायवार अभ्यास और विषयवार प्रश्न',
                ),
                _FeatureRow(
                  icon: Icons.check_circle_outline,
                  text: 'पूरा अभ्यास इंटरनेट के बिना उपलब्ध',
                ),
                _FeatureRow(
                  icon: Icons.insights_outlined,
                  text: 'तुरंत अंक, सटीकता और उत्तर समीक्षा',
                ),
              ],
            ),
          ),
          const SizedBox(height: VisionSpacing.section),
          ElevatedButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              '/home',
              (_) => false,
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Get Started'),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
          const SizedBox(height: VisionSpacing.item),
          const SizedBox(height: VisionSpacing.item),
          const SizedBox(height: VisionSpacing.item),
        ],
      ),
    ),
  );
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icon, size: 16, color: VisionColors.goldenYellow),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: VisionColors.white, fontSize: 12),
          ),
        ),
      ],
    ),
  );
}


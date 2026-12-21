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
            'Learn. Practice. Compete. Achieve.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: VisionColors.secondaryText,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: VisionSpacing.small),
          const Center(
            child: VisionBadge(
              label: 'Bihar Board · Class 8th, 9th & 10th',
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
                  'Your Future Starts Here',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: VisionColors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: VisionSpacing.small),
                Text(
                  'Master your Bihar Board syllabus with chapter-wise MCQs, timed test series, and instant performance analysis.',
                  style: TextStyle(
                    color: VisionColors.white.withValues(alpha: 0.88),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: VisionSpacing.item),
                _FeatureRow(
                  icon: Icons.menu_book_outlined,
                  text: '500+ Chapter-wise MCQs per chapter',
                ),
                _FeatureRow(
                  icon: Icons.check_circle_outline,
                  text: '100% Inbuilt offline practice mode',
                ),
                _FeatureRow(
                  icon: Icons.insights_outlined,
                  text: 'Instant score, accuracy & explanation breakdown',
                ),
              ],
            ),
          ),
          const SizedBox(height: VisionSpacing.section),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/register'),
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
          OutlinedButton(
            onPressed: () => Navigator.pushNamed(context, '/login'),
            child: const Text('Student Login'),
          ),
          const SizedBox(height: VisionSpacing.small),
          TextButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/teacher-login'),
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
            label: const Text('Teacher / Admin Portal'),
          ),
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


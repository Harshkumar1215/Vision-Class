import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';

import 'package:shared_preferences/shared_preferences.dart';

class ClassSelectionScreen extends StatefulWidget {
  const ClassSelectionScreen({super.key});
  @override
  State<ClassSelectionScreen> createState() => _ClassSelectionScreenState();
}

class _ClassSelectionScreenState extends State<ClassSelectionScreen> {
  int? _selected;
  bool _busy = false;

  Future<void> _save() async {
    if (_selected == null) return;
    setState(() => _busy = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('selected_class', _selected!);
      await prefs.setBool('class_selected', true);
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
      appBar: AppBar(title: const Text('Choose Your Class')),
      body: ListView(
        padding: const EdgeInsets.all(VisionSpacing.screen),
        children: [
          Container(
            padding: const EdgeInsets.all(VisionSpacing.card),
            decoration: BoxDecoration(
              gradient: dark
                  ? const LinearGradient(
                      colors: [
                        VisionColors.darkSecondarySurface,
                        VisionColors.darkCard,
                      ],
                    )
                  : VisionColors.premiumGradient,
              borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
              border: Border.all(
                color: dark ? VisionColors.darkBorder : VisionColors.cardBorder,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Academic Class',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'This will customize your subject lists, practice sets, and examination schedule for Bihar Board.',
                        style: TextStyle(color: secondaryText, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.school_rounded,
                  size: 48,
                  color: VisionColors.goldenYellow,
                ),
              ],
            ),
          ),
          const SizedBox(height: VisionSpacing.section),
          for (final item in [
            (
              number: 8,
              title: 'Class 8th',
              subtitle: 'Foundation Level',
              description: 'Core concepts & basic chapter practice sets.',
              icon: Icons.menu_book_outlined,
            ),
            (
              number: 9,
              title: 'Class 9th',
              subtitle: 'Academic Preparation',
              description: 'Comprehensive chapter MCQs & subject preparation.',
              icon: Icons.workspace_premium_outlined,
            ),
            (
              number: 10,
              title: 'Class 10th',
              subtitle: 'Board Examination Preparation',
              description: 'Full board exam series, model test papers & 500+ MCQs/chapter.',
              icon: Icons.stars_outlined,
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: VisionSpacing.item),
              child: _ClassOptionCard(
                title: item.title,
                subtitle: item.subtitle,
                description: item.description,
                icon: item.icon,
                isSelected: _selected == item.number,
                onTap: () => setState(() => _selected = item.number),
              ),
            ),
          const SizedBox(height: VisionSpacing.section),
          ElevatedButton(
            onPressed: _selected == null || _busy ? null : _save,
            child: Text(_busy ? 'Saving...' : 'Continue to Dashboard'),
          ),
        ],
      ),
    );
  }
}

class _ClassOptionCard extends StatelessWidget {
  const _ClassOptionCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final primary = dark ? VisionColors.darkPrimary : VisionColors.oceanBlue;
    final secondary = dark
        ? VisionColors.darkSecondaryText
        : VisionColors.secondaryText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(VisionSpacing.card),
        decoration: BoxDecoration(
          color: isSelected
              ? dark
                    ? VisionColors.darkSelectedOption
                    : VisionColors.softBlue
              : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
          border: Border.all(
            color: isSelected
                ? primary
                : dark
                ? VisionColors.darkBorder
                : VisionColors.cardBorder,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primary.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primary.withValues(alpha: isSelected ? 1 : 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? dark
                          ? VisionColors.darkBackground
                          : VisionColors.white
                    : primary,
                size: 26,
              ),
            ),
            const SizedBox(width: VisionSpacing.item),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      VisionBadge(
                        label: subtitle,
                        color: isSelected
                            ? primary
                            : (dark
                                  ? VisionColors.darkSecondarySurface
                                  : VisionColors.secondarySurface),
                        textColor: isSelected
                            ? (dark
                                  ? VisionColors.darkBackground
                                  : VisionColors.white)
                            : (dark
                                  ? VisionColors.darkPrimaryText
                                  : VisionColors.primaryText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: secondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? primary : secondary,
            ),
          ],
        ),
      ),
    );
  }
}

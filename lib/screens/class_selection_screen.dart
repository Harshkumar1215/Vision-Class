import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/local_learning_store.dart';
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Choose Your Class')),
    body: ListView(
      padding: const EdgeInsets.all(VisionSpacing.screen),
      children: [
        Container(
          padding: const EdgeInsets.all(VisionSpacing.card),
          decoration: BoxDecoration(
            gradient: VisionColors.premiumGradient,
            borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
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
                        color: VisionColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'This will customize your subject lists, practice sets, and examination schedule for Bihar Board.',
                      style: TextStyle(
                        color: VisionColors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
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
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(VisionSpacing.card),
      decoration: BoxDecoration(
        color: isSelected
            ? VisionColors.lightBlue
            : Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
        border: Border.all(
          color: isSelected ? VisionColors.royalBlue : VisionColors.border,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: VisionColors.royalBlue.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected
                  ? VisionColors.royalBlue
                  : VisionColors.royalBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isSelected ? VisionColors.white : VisionColors.royalBlue,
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
                          ? VisionColors.royalBlue
                          : VisionColors.secondaryText.withValues(alpha: 0.15),
                      textColor: isSelected
                          ? VisionColors.white
                          : VisionColors.primaryText,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: VisionColors.secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: isSelected
                ? VisionColors.royalBlue
                : VisionColors.secondaryText,
          ),
        ],
      ),
    ),
  );
}

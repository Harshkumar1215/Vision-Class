import 'package:material_ui/material_ui.dart';

import '../auth/registered_class_guard.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import 'math_chapter_list_screen.dart';
import 'science_chapter_list_screen.dart';
import 'hindi_chapter_list_screen.dart';

class AllSubjectsScreen extends StatelessWidget {
  const AllSubjectsScreen({super.key, required this.selectedClass});

  final int selectedClass;

  @override
  Widget build(BuildContext context) => RegisteredClassGuard(
    requiredClass: selectedClass,
    child: Scaffold(
      appBar: AppBar(title: Text('Class $selectedClass Bihar Board Subjects')),
      body: VisionScreenBody(
        children: [
          VisionPremiumBanner(
            title: 'Class $selectedClass Subject Question Bank',
            description:
                'Select a subject to explore chapters, MCQs and practice sets tailored for Class $selectedClass.',
            icon: Icons.menu_book_rounded,
          ),
          const SizedBox(height: VisionSpacing.section),
          const VisionSectionTitle('Core Subjects'),
          const SizedBox(height: VisionSpacing.item),
          _SubjectRow(
            title: 'Mathematics (गणित)',
            subtitle: 'Chapters & Practice Sets for Class $selectedClass',
            icon: Icons.calculate_outlined,
            color: VisionColors.royalBlue,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    MathChapterListScreen(selectedClass: selectedClass),
              ),
            ),
          ),
          _SubjectRow(
            title: 'Science (विज्ञान)',
            subtitle: 'Chapters & Practice Sets for Class $selectedClass',
            icon: Icons.science_outlined,
            color: VisionColors.emeraldGreen,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    ScienceChapterListScreen(selectedClass: selectedClass),
              ),
            ),
          ),
          _SubjectRow(
            title: 'Social Science (सामाजिक विज्ञान)',
            subtitle: 'History, Civics, Geography & Economics',
            icon: Icons.public_outlined,
            color: VisionColors.orange,
            onTap: () => _showPreparing(context, 'Social Science'),
          ),
          _SubjectRow(
            title: 'Hindi (हिंदी)',
            subtitle: 'Gadh khand, Pad khand & Vyakaran',
            icon: Icons.menu_book_outlined,
            color: VisionColors.crimsonRed,
            onTap: () => selectedClass == 10
                ? Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          HindiChapterListScreen(selectedClass: selectedClass),
                    ),
                  )
                : _showPreparing(context, 'Hindi'),
          ),
          if (selectedClass != 8)
            _SubjectRow(
              title: 'English (अंग्रेजी)',
              subtitle: 'Reader, Prose, Poetry & Grammar',
              icon: Icons.language_outlined,
              color: VisionColors.purple,
              onTap: () => _showPreparing(context, 'English'),
            ),
          _SubjectRow(
            title: 'Sanskrit (संस्कृत)',
            subtitle: 'Pustakam & Vyakaran',
            icon: Icons.auto_stories_outlined,
            color: VisionColors.goldenYellow,
            onTap: () => _showPreparing(context, 'Sanskrit'),
          ),
        ],
      ),
    ),
  );

  static void _showPreparing(BuildContext context, String subject) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Class content for $subject is being prepared.')),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: VisionSpacing.item),
    child: VisionCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: VisionSpacing.item),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: VisionColors.secondaryText),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: VisionColors.secondaryText),
        ],
      ),
    ),
  );
}

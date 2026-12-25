import 'package:material_ui/material_ui.dart';

import '../design_system/vision_feedback.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import 'math_chapter_list_screen.dart';
import 'science_chapter_list_screen.dart';
import 'hindi_chapter_list_screen.dart';
import 'student_home_page.dart' show getSubjectsForClass;
import 'social_science_outline_screen.dart';
import 'practice/grammar_curriculum_screen.dart';

class AllSubjectsScreen extends StatelessWidget {
  const AllSubjectsScreen({super.key, required this.selectedClass});

  final int selectedClass;

  @override
  Widget build(BuildContext context) {
    final subjects = getSubjectsForClass(selectedClass);

    return Scaffold(
        appBar: AppBar(
          title: Text('Class $selectedClass Bihar Board Subjects'),
        ),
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
            for (final subject in subjects)
              _SubjectRow(
                title: '${subject.name} (${subject.hindiName})',
                subtitle: 'Chapters & Practice Sets for Class $selectedClass',
                icon: subject.icon,
                color: subject.color,
                onTap: () {
                  if (subject.id == 'mathematics') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            MathChapterListScreen(selectedClass: selectedClass),
                      ),
                    );
                  } else if (subject.id == 'science') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ScienceChapterListScreen(
                          selectedClass: selectedClass,
                        ),
                      ),
                    );
                  } else if (subject.id == 'hindi') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HindiChapterListScreen(
                          selectedClass: selectedClass,
                        ),
                      ),
                    );
                  } else if (subject.id == 'social_science' &&
                      selectedClass < 10) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SocialScienceOutlineScreen(
                          selectedClass: selectedClass,
                        ),
                      ),
                    );
                  } else if (subject.id == 'english') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GrammarCurriculumScreen(
                          selectedClass: selectedClass,
                          curriculum: GrammarCurriculum.english,
                        ),
                      ),
                    );
                  } else {
                    _showPreparing(context, subject.name);
                  }
                },
              ),
          ],
        ),
      );
  }

  static void _showPreparing(BuildContext context, String subject) {
    showVisionMessage(
      context,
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

import 'package:material_ui/material_ui.dart';

import '../design_system/vision_feedback.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/rewarded_hint_ad_manager.dart';
import '../widgets/settings_ad_placements.dart';
import 'english_chapter_list_screen.dart';
import 'sanskrit_chapter_list_screen.dart';
import 'math_chapter_list_screen.dart';
import 'science_chapter_list_screen.dart';
import 'hindi_chapter_list_screen.dart';
import 'student_home_page.dart' show getSubjectsForClass;
import 'practice/grammar_curriculum_screen.dart';
import 'social_studies_subject_screen.dart';

class AllSubjectsScreen extends StatelessWidget {
  const AllSubjectsScreen({super.key, required this.selectedClass});

  final int selectedClass;

  @override
  Widget build(BuildContext context) {
    final subjects = getSubjectsForClass(selectedClass);

    return Scaffold(
      appBar: AppBar(title: const Text('Bihar Board Subject')),
      body: VisionScreenBody(
        children: [
          VisionPremiumBanner(
            title: 'Subject Question Bank',
            description:
                'Select a subject to explore chapters, MCQs and practice sets.',
            icon: Icons.menu_book_rounded,
          ),
          const SizedBox(height: VisionSpacing.section),
          const VisionSectionTitle('Grammar'),
          const SizedBox(height: VisionSpacing.item),
          _SubjectRow(
            title: 'Hindi Grammar',
            subtitle: 'Chapters & Practice Sets',
            icon: Icons.translate_outlined,
            color: VisionColors.royalBlue,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HindiChapterListScreen(
                  selectedClass: selectedClass,
                  grammarOnly: true,
                ),
              ),
            ),
          ),
          _SubjectRow(
            title: GrammarCurriculum.sanskrit.title,
            subtitle: 'Grammar topics & practice sets',
            icon: Icons.translate_outlined,
            color: VisionColors.royalBlue,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GrammarCurriculumScreen(
                  selectedClass: selectedClass,
                  curriculum: GrammarCurriculum.sanskrit,
                ),
              ),
            ),
          ),
          if (selectedClass == 10)
            _SubjectRow(
              title: GrammarCurriculum.english.title,
              subtitle: 'Chapters & Practice Sets',
              icon: Icons.translate_outlined,
              color: VisionColors.royalBlue,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GrammarCurriculumScreen(
                    selectedClass: selectedClass,
                    curriculum: GrammarCurriculum.english,
                  ),
                ),
              ),
            ),
          const SizedBox(height: VisionSpacing.section),
          InlineBannerAd(
            key: const ValueKey('subject-banner-before-class10'),
            adUnitId: AdMobConfiguration.activeSubjectSectionBannerAdUnitId,
          ),
          const SizedBox(height: VisionSpacing.section),
          const VisionSectionTitle('Class 10 Subjects'),
          const SizedBox(height: VisionSpacing.item),
          for (final subject in subjects) ...[
            _SubjectRow(
              title: '${subject.name} (${subject.hindiName})',
              subtitle: subject.id == 'english'
                  ? 'Prose, Poetry & Supplementary'
                  : 'Chapters & Practice Sets for Class $selectedClass',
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
                      builder: (_) =>
                          HindiChapterListScreen(selectedClass: selectedClass),
                    ),
                  );
                } else if (subject.id == 'english') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EnglishChapterListScreen(),
                    ),
                  );
                } else if (subject.id == 'sanskrit' && selectedClass == 10) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SanskritChapterListScreen(),
                    ),
                  );
                } else if ({
                  'history',
                  'geography',
                  'civics',
                  'economics',
                  'disaster_management',
                }.contains(subject.id)) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SocialStudiesSubjectScreen(
                        title: subject.name,
                        hindiTitle: subject.hindiName,
                      ),
                    ),
                  );
                } else {
                  _showPreparing(context, subject.name);
                }
              },
            ),
            if (subject.id == 'civics')
              InlineBannerAd(
                key: const ValueKey('subject-banner-between-civics-geography'),
                adUnitId: AdMobConfiguration.activeSubjectSectionBannerAdUnitId,
              ),
          ],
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
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    ),
  );
}

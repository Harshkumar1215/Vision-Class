import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../design_system/vision_typography.dart';
import '../design_system/practice_sets_gui.dart';
import '../services/math_question_service.dart';
import '../services/rewarded_hint_ad_manager.dart';
import '../widgets/settings_ad_placements.dart';
import '../data/class_10/math/math_question_bank.dart';
import 'practice/mcq_practice_page.dart';

class MathChapterListScreen extends StatelessWidget {
  const MathChapterListScreen({super.key, required this.selectedClass});

  final int selectedClass;

  @override
  Widget build(BuildContext context) {
    final chapters = MathQuestionService.getMathChapters(selectedClass);
    return Scaffold(
      appBar: AppBar(title: Text('Class $selectedClass Mathematics (गणित)')),
      body: VisionScreenBody(
        children: [
          VisionPremiumBanner(
            title: 'Bihar Board Class $selectedClass Math',
            description:
                '${chapters.fold<int>(0, (total, chapter) => total + (chapter['questionCount'] as int))} MCQs · ${chapters.length} chapters',
            icon: Icons.calculate_outlined,
          ),
          const SizedBox(height: VisionSpacing.section),
          const VisionSectionTitle('All Chapters (अध्याय)'),
          const SizedBox(height: VisionSpacing.item),
          for (final (index, ch) in chapters.indexed) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: VisionSpacing.item),
              child: VisionCard(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MathPracticeSetListScreen(
                        classNumber: selectedClass,
                        chapterNumber: ch['chapterNumber'] as int,
                        chapterName: ch['name'] as String,
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: VisionColors.royalBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          '${ch['chapterNumber']}',
                          style: const TextStyle(
                            color: VisionColors.royalBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: VisionSpacing.item),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ch['name'] as String,
                            style: VisionTypography.chapterTitle(context),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            (ch['questionCount'] as int) == 0
                                ? 'Questions coming soon'
                                : "${ch['questionCount']} MCQs",
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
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
            ),
            if ((index + 1) % 5 == 0)
              InlineNativeAd(
                key: ValueKey('math-chapter-native-ad-${index + 1}'),
                adUnitId:
                    AdMobConfiguration.activeSubjectChapterNativeAdUnitId,
              ),
          ],
        ],
      ),
    );
  }
}

class MathPracticeSetListScreen extends StatelessWidget {
  const MathPracticeSetListScreen({
    super.key,
    required this.classNumber,
    required this.chapterNumber,
    required this.chapterName,
  });

  final int classNumber;
  final int chapterNumber;
  final String chapterName;

  @override
  Widget build(BuildContext context) {
    final sets = MathQuestionService.getPracticeSetsForChapter(
      classNumber,
      chapterNumber,
    );
    return Scaffold(
      appBar: AppBar(title: Text(chapterName)),
      body: VisionScreenBody(
        children: [
          VisionPremiumBanner(
            title: chapterName,
            description: 'Choose a practice set (50 MCQs per set). Untimed mode with instant feedback.',
            icon: Icons.assignment_outlined,
          ),
          const SizedBox(height: VisionSpacing.section),
          const VisionSectionTitle('Practice Sets'),
          const SizedBox(height: VisionSpacing.item),
          PracticeSetsGUI(
            questionCounts: sets
                .where((set) => set.isNotEmpty)
                .map((set) => set.length)
                .toList(),
            classNumber: classNumber,
            subject: 'Mathematics (गणित)',
            chapter: chapterName,
            onSetTap: (setNumber) async {
              final idx = setNumber - 1;
              if (idx >= 0 && idx < sets.length) {
                await Navigator.push(
                  context,
                  PageRouteBuilder<void>(
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                    pageBuilder: (_, _, _) => MathPracticeInterfaceScreen(
                      classNumber: classNumber,
                      setNumber: setNumber,
                      chapterName: chapterName,
                      setTitle:
                          '$chapterName - Set ${setNumber < 10 ? '0$setNumber' : '$setNumber'}',
                      questions: sets[idx],
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class MathPracticeInterfaceScreen extends StatelessWidget {
  const MathPracticeInterfaceScreen({
    super.key,
    required this.classNumber,
    required this.setNumber,
    required this.chapterName,
    required this.setTitle,
    required this.questions,
  });

  final int classNumber;
  final int setNumber;
  final String chapterName;
  final String setTitle;
  final List<MathMcq> questions;

  @override
  Widget build(BuildContext context) {
    return MCQPracticePage(
      subject: 'Mathematics (गणित)',
      chapter: chapterName,
      classNumber: classNumber,
      setNumber: setNumber,
      questions: questions
          .map(
            (q) => MCQQuestion(
              id: q.id,
              question: q.question,
              options: q.options,
              correctIndex: q.correctIndex,
              explanation: q.explanation,
            ),
          )
          .toList(),
    );
  }
}

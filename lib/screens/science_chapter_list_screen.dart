import 'package:material_ui/material_ui.dart';

import '../auth/registered_class_guard.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../design_system/practice_sets_gui.dart';
import '../services/science_question_service.dart';
import '../data/class_10/science/science_question_bank.dart';
import 'practice/mcq_practice_page.dart';

class ScienceChapterListScreen extends StatelessWidget {
  const ScienceChapterListScreen({super.key, required this.selectedClass});

  final int selectedClass;

  @override
  Widget build(BuildContext context) => RegisteredClassGuard(
    requiredClass: selectedClass,
    child: Builder(
      builder: (context) {
        final chapters = ScienceQuestionService.getScienceChapters(
          selectedClass,
        );
        return Scaffold(
          appBar: AppBar(title: Text('Class $selectedClass Science (विज्ञान)')),
          body: VisionScreenBody(
            children: [
              VisionPremiumBanner(
                title: 'Bihar Board Class $selectedClass Science',
                description:
                    '${chapters.fold<int>(0, (total, chapter) => total + (chapter['questionCount'] as int))} MCQs · ${chapters.length} chapters',
                icon: Icons.science_outlined,
              ),
              const SizedBox(height: VisionSpacing.section),
              const VisionSectionTitle('All Chapters (अध्याय)'),
              const SizedBox(height: VisionSpacing.item),
              for (final ch in chapters)
                Padding(
                  padding: const EdgeInsets.only(bottom: VisionSpacing.item),
                  child: VisionCard(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SciencePracticeSetListScreen(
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
                            color: VisionColors.emeraldGreen.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '${ch['chapterNumber']}',
                              style: const TextStyle(
                                color: VisionColors.emeraldGreen,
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
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                (ch['questionCount'] as int) == 0
                                    ? 'Questions coming soon'
                                    : "${ch['questionCount']} MCQs",
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: VisionColors.secondaryText,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: VisionColors.secondaryText,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

class SciencePracticeSetListScreen extends StatelessWidget {
  const SciencePracticeSetListScreen({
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
    final sets = ScienceQuestionService.getPracticeSetsForChapter(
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
            subject: 'Science (विज्ञान)',
            chapter: chapterName,
            onSetTap: (setNumber) async {
              final idx = setNumber - 1;
              if (idx >= 0 && idx < sets.length) {
                await Navigator.push(
                  context,
                  PageRouteBuilder<void>(
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                    pageBuilder: (_, _, _) => SciencePracticeInterfaceScreen(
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

class SciencePracticeInterfaceScreen extends StatelessWidget {
  const SciencePracticeInterfaceScreen({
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
  final List<ScienceMcq> questions;

  @override
  Widget build(BuildContext context) {
    return RegisteredClassGuard(
      requiredClass: classNumber,
      child: MCQPracticePage(
        subject: 'Science (विज्ञान)',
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
        onFinish: (_) => Navigator.pop(context),
      ),
    );
  }
}

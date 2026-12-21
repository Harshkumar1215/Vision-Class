import 'package:material_ui/material_ui.dart';

import '../auth/registered_class_guard.dart';
import '../data/class_10/hindi/question_bank/hindi_question_bank.dart';
import '../design_system/practice_sets_gui.dart';
import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/hindi_question_service.dart';
import 'practice/mcq_practice_page.dart';

class HindiChapterListScreen extends StatelessWidget {
  const HindiChapterListScreen({super.key, required this.selectedClass});

  final int selectedClass;

  @override
  Widget build(BuildContext context) => RegisteredClassGuard(
    requiredClass: selectedClass,
    child: Builder(
      builder: (context) {
        final chapters = HindiQuestionService.getChapters(selectedClass);
        return Scaffold(
          appBar: AppBar(title: const Text('Class 10 Hindi (हिन्दी)')),
          body: VisionScreenBody(
            children: [
              const VisionPremiumBanner(
                title: 'Bihar Board Class 10 Hindi',
                description: '17,000 MCQs · 34 Literature & Grammar Units · 10 Practice Sets per Unit',
                icon: Icons.menu_book_rounded,
              ),
              const SizedBox(height: VisionSpacing.section),
              const VisionSectionTitle('सभी पाठ एवं व्याकरण इकाइयाँ'),
              const SizedBox(height: VisionSpacing.item),
              for (final chapter in chapters)
                Padding(
                  padding: const EdgeInsets.only(bottom: VisionSpacing.item),
                  child: VisionCard(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HindiPracticeSetListScreen(
                          classNumber: selectedClass,
                          chapterNumber: chapter['chapterNumber'] as int,
                          chapterName: chapter['name'] as String,
                          section: chapter['section'] as String,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: VisionColors.crimsonRed.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              '${chapter['chapterNumber']}',
                              style: const TextStyle(
                                color: VisionColors.crimsonRed,
                                fontWeight: FontWeight.bold,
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
                                chapter['name'] as String,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${chapter['section']} · ${chapter['questionCount']} MCQs · 10 Sets',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: VisionColors.secondaryText,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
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

class HindiPracticeSetListScreen extends StatelessWidget {
  const HindiPracticeSetListScreen({
    super.key,
    required this.classNumber,
    required this.chapterNumber,
    required this.chapterName,
    required this.section,
  });

  final int classNumber;
  final int chapterNumber;
  final String chapterName;
  final String section;

  @override
  Widget build(BuildContext context) {
    final sets = HindiQuestionService.getPracticeSetsForChapter(
      classNumber,
      chapterNumber,
    );
    return RegisteredClassGuard(
      requiredClass: classNumber,
      child: Scaffold(
        appBar: AppBar(title: Text(chapterName)),
        body: VisionScreenBody(
          children: [
            VisionPremiumBanner(
              title: chapterName,
              description: '$section · 500 MCQs · 10 practice sets',
              icon: Icons.assignment_outlined,
            ),
            const SizedBox(height: VisionSpacing.section),
            const VisionSectionTitle('Practice Sets (10 Sets)'),
            const SizedBox(height: VisionSpacing.item),
            PracticeSetsGUI(
              classNumber: classNumber,
              subject: 'Hindi (हिन्दी)',
              chapter: chapterName,
              onSetTap: (setNumber) async {
                final index = setNumber - 1;
                if (index < 0 || index >= sets.length) return;
                await Navigator.push(
                  context,
                  PageRouteBuilder<void>(
                    transitionDuration: Duration.zero,
                    reverseTransitionDuration: Duration.zero,
                    pageBuilder: (_, _, _) => HindiPracticeInterfaceScreen(
                      classNumber: classNumber,
                      setNumber: setNumber,
                      chapterName: chapterName,
                      setTitle: '$chapterName - Set $setNumber',
                      questions: sets[index],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class HindiPracticeInterfaceScreen extends StatelessWidget {
  const HindiPracticeInterfaceScreen({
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
  final List<HindiMcq> questions;

  @override
  Widget build(BuildContext context) => RegisteredClassGuard(
    requiredClass: classNumber,
    child: MCQPracticePage(
      subject: 'Hindi (हिन्दी)',
      chapter: chapterName,
      classNumber: classNumber,
      setNumber: setNumber,
      questions: questions
          .map(
            (question) => MCQQuestion(
              id: question.id,
              question: question.question,
              options: question.options,
              correctIndex: question.correctIndex,
              explanation: question.explanation,
            ),
          )
          .toList(growable: false),
      onFinish: (_) => Navigator.pop(context),
    ),
  );
}

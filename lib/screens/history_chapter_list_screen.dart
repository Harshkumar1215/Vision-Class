import 'package:material_ui/material_ui.dart';

import '../data/class_10/history/history_mcq.dart';
import '../design_system/practice_sets_gui.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/history_question_service.dart';
import 'practice/mcq_practice_page.dart';

class HistoryPracticeSetListScreen extends StatelessWidget {
  const HistoryPracticeSetListScreen({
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
    final sets = HistoryQuestionService.getPracticeSetsForChapter(
      classNumber,
      chapterNumber,
    );
    return Scaffold(
      appBar: AppBar(title: Text(chapterName)),
      body: VisionScreenBody(
        children: [
          VisionPremiumBanner(
            title: chapterName,
            description: 'Choose a practice set (50 MCQs per set).',
            icon: Icons.history_edu_outlined,
          ),
          const SizedBox(height: VisionSpacing.section),
          const VisionSectionTitle('Practice Sets'),
          const SizedBox(height: VisionSpacing.item),
          PracticeSetsGUI(
            questionCounts: sets.map((set) => set.length).toList(),
            classNumber: classNumber,
            subject: 'History (इतिहास)',
            chapter: chapterName,
            onSetTap: (setNumber) async {
              final index = setNumber - 1;
              if (index < 0 || index >= sets.length) {
                return;
              }
              await Navigator.push(
                context,
                PageRouteBuilder<void>(
                  transitionDuration: Duration.zero,
                  reverseTransitionDuration: Duration.zero,
                  pageBuilder: (_, _, _) => HistoryPracticeInterfaceScreen(
                    classNumber: classNumber,
                    setNumber: setNumber,
                    chapterName: chapterName,
                    questions: sets[index],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class HistoryPracticeInterfaceScreen extends StatelessWidget {
  const HistoryPracticeInterfaceScreen({
    super.key,
    required this.classNumber,
    required this.setNumber,
    required this.chapterName,
    required this.questions,
  });

  final int classNumber;
  final int setNumber;
  final String chapterName;
  final List<HistoryMcq> questions;

  @override
  Widget build(BuildContext context) => MCQPracticePage(
    subject: 'History (इतिहास)',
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
  );
}

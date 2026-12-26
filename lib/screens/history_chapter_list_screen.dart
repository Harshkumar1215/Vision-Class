import 'package:material_ui/material_ui.dart';

import '../design_system/practice_sets_gui.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import 'practice/mcq_practice_page.dart';

class SocialStudiesPracticeSetListScreen extends StatelessWidget {
  const SocialStudiesPracticeSetListScreen({
    super.key,
    required this.classNumber,
    required this.chapterName,
    required this.subject,
    required this.questions,
    this.showClassLabel = true,
    this.setSize = questionsPerSet,
  });

  static const questionsPerSet = 50;

  final int classNumber;
  final String chapterName;
  final String subject;
  final List<MCQQuestion> questions;
  final bool showClassLabel;
  final int setSize;

  @override
  Widget build(BuildContext context) {
    final sets = [
      for (var start = 0; start < questions.length; start += setSize)
        questions.skip(start).take(setSize).toList(growable: false),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(chapterName)),
      body: VisionScreenBody(
        children: [
          VisionPremiumBanner(
            title: chapterName,
            description: 'Choose a practice set ($setSize MCQs per set).',
            icon: Icons.history_edu_outlined,
          ),
          const SizedBox(height: VisionSpacing.section),
          const VisionSectionTitle('Practice Sets'),
          const SizedBox(height: VisionSpacing.item),
          PracticeSetsGUI(
            questionCounts: sets.map((set) => set.length).toList(),
            classNumber: classNumber,
            subject: subject,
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
                  pageBuilder: (_, _, _) => MCQPracticePage(
                    subject: subject,
                    classNumber: classNumber,
                    setNumber: setNumber,
                    chapter: chapterName,
                    showClassLabel: showClassLabel,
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

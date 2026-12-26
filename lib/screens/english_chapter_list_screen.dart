import 'package:material_ui/material_ui.dart';

import '../data/class_10/english/english_chapters.dart';
import '../data/class_10/english/english_literature_question_bank.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../design_system/vision_typography.dart';
import '../services/rewarded_hint_ad_manager.dart';
import '../widgets/settings_ad_placements.dart';
import 'history_chapter_list_screen.dart';
import 'practice/mcq_practice_page.dart';

class EnglishChapterListScreen extends StatelessWidget {
  const EnglishChapterListScreen({super.key});

  static const _setSize = 20;

  @override
  Widget build(BuildContext context) {
    final titles = class10EnglishChapters.values.expand((titles) => titles).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('English Literature')),
      body: VisionScreenBody(
        children: [
          for (final section in class10EnglishChapters.entries) ...[
            VisionSectionTitle(section.key),
            const SizedBox(height: VisionSpacing.item),
            for (final title in section.value) ...[
              final chapterPosition = titles.indexOf(title) + 1,
              Padding(
                padding: const EdgeInsets.only(bottom: VisionSpacing.item),
                child: VisionCard(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${chapterPosition}'),
                    ),
                    title: Text(
                      title,
                      style: VisionTypography.chapterTitle(context),
                    ),
                    subtitle: Text(
                      '${class10EnglishLiteratureQuestions[title]!.length} MCQs · '
                      '${(class10EnglishLiteratureQuestions[title]!.length + _setSize - 1) ~/ _setSize} Sets',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openPractice(context, title),
                  ),
                ),
              ),
              if (chapterPosition % 5 == 0)
                InlineNativeAd(
                  key: ValueKey(
                    'english-chapter-native-ad-$chapterPosition',
                  ),
                  adUnitId:
                      AdMobConfiguration.activeSubjectChapterNativeAdUnitId,
                ),
            ],
            const SizedBox(height: VisionSpacing.section),
          ],
        ],
      ),
    );
  }

  void _openPractice(BuildContext context, String title) {
    final questions = class10EnglishLiteratureQuestions[title]!;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SocialStudiesPracticeSetListScreen(
          classNumber: 10,
          chapterName: title,
          subject: class10EnglishLiteratureSubject,
          setSize: _setSize,
          questions: [
            for (final question in questions)
              MCQQuestion(
                id: question.id,
                question: question.question,
                options: question.options,
                correctIndex: question.correctIndex,
                explanation: '',
              ),
          ],
        ),
      ),
    );
  }
}

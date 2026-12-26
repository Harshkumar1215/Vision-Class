import 'package:material_ui/material_ui.dart';

import '../data/class_10/sanskrit/sanskrit_question_bank.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../design_system/vision_typography.dart';
import '../services/rewarded_hint_ad_manager.dart';
import '../widgets/settings_ad_placements.dart';
import 'history_chapter_list_screen.dart';
import 'practice/mcq_practice_page.dart';

class SanskritChapterListScreen extends StatelessWidget {
  const SanskritChapterListScreen({super.key});

  static const _setSize = 20;
  static const _subject = 'Sanskrit (संस्कृत)';

  @override
  Widget build(BuildContext context) {
    final chapterList = class10SanskritChapters;
    return Scaffold(
      appBar: AppBar(title: const Text(_subject)),
      body: VisionScreenBody(
        children: [
          for (final book
              in class10SanskritChapters.map((c) => c.book).toSet()) ...[
            VisionSectionTitle(book),
            const SizedBox(height: VisionSpacing.item),
            for (final chapter in class10SanskritChapters.where(
              (c) => c.book == book,
            )) ...[
              final chapterPosition = chapterList.indexOf(chapter) + 1,
              Padding(
                padding: const EdgeInsets.only(bottom: VisionSpacing.item),
                child: VisionCard(
                  child: ListTile(
                    leading: CircleAvatar(child: Text('${chapter.unit}')),
                    title: Text(
                      chapter.title,
                      style: VisionTypography.chapterTitle(context),
                    ),
                    subtitle: Text(
                      '${chapter.questions.length} MCQs · '
                      '${(chapter.questions.length + _setSize - 1) ~/ _setSize} Sets',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => SocialStudiesPracticeSetListScreen(
                          classNumber: 10,
                          chapterName: chapter.title,
                          subject: _subject,
                          setSize: _setSize,
                          questions: [
                            for (final question in chapter.questions)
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
                    ),
                  ),
                ),
              ),
              if (chapterPosition % 5 == 0)
                InlineNativeAd(
                  key: ValueKey(
                    'sanskrit-chapter-native-ad-$chapterPosition',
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
}

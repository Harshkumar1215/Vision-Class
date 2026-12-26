import 'package:material_ui/material_ui.dart';

import '../services/social_studies_question_bank.dart';
import '../services/rewarded_hint_ad_manager.dart';
import '../widgets/settings_ad_placements.dart';
import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../design_system/vision_typography.dart';
import 'history_chapter_list_screen.dart';

class SocialStudiesSubjectScreen extends StatelessWidget {
  const SocialStudiesSubjectScreen({
    super.key,
    required this.title,
    required this.hindiTitle,
  });

  final String title;
  final String hindiTitle;

  @override
  Widget build(BuildContext context) {
    final chapters =
        SocialStudiesQuestionBank.chapters[hindiTitle] ?? const <String>[];
    final questionCounts = List.generate(
      chapters.length,
      (index) => SocialStudiesQuestionBank.questionCount(hindiTitle, index),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text('$title ($hindiTitle)')),
      body: VisionScreenBody(
        children: [
          VisionPremiumBanner(
            title: '$hindiTitle – कक्षा 10',
            description: 'अध्यायसूची और पाठ्यक्रम जानकारी',
            icon: Icons.public_outlined,
          ),
          const SizedBox(height: VisionSpacing.section),
          const VisionSectionTitle('अध्याय'),
          const SizedBox(height: VisionSpacing.item),
          for (var i = 0; i < chapters.length; i++) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: VisionCard(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isDark
                        ? VisionColors.darkSelectedOption
                        : VisionColors.softBlue,
                    foregroundColor: isDark
                        ? VisionColors.darkPrimary
                        : VisionColors.oceanBlue,
                    child: Text('${i + 1}'.padLeft(2, '0')),
                  ),
                  title: Text(
                    chapters[i],
                    style: VisionTypography.chapterTitle(context),
                  ),
                  subtitle: questionCounts[i] > 0
                      ? Text(
                          '${questionCounts[i]} MCQs · '
                          '${(questionCounts[i] / SocialStudiesPracticeSetListScreen.questionsPerSet).ceil()} Sets',
                        )
                      : hindiTitle == 'भूगोल'
                      ? const Text('अभ्यास प्रश्न उपलब्ध नहीं हैं')
                      : null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: questionCounts[i] > 0
                      ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SocialStudiesPracticeSetListScreen(
                              classNumber: 10,
                              chapterName: chapters[i],
                              subject: '$title ($hindiTitle)',
                              questions:
                                  SocialStudiesQuestionBank.questionsForChapter(
                                    hindiTitle,
                                    i,
                                  ),
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ),
            if ((i + 1) % 5 == 0)
              InlineNativeAd(
                key: ValueKey('social-studies-native-ad-${i + 1}'),
                adUnitId:
                    AdMobConfiguration.activeSubjectChapterNativeAdUnitId,
              ),
          ],
        ],
      ),
    );
  }
}

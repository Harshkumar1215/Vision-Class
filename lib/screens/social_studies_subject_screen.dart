import 'package:material_ui/material_ui.dart';

import '../services/history_question_service.dart';
import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import 'history_chapter_list_screen.dart';

class SocialStudiesSubjectScreen extends StatelessWidget {
  const SocialStudiesSubjectScreen({
    super.key,
    required this.title,
    required this.hindiTitle,
  });

  final String title;
  final String hindiTitle;

  static const _chapters = <String, List<String>>{
    'इतिहास': [
      'यूरोप में राष्ट्रवाद',
      'समाजवाद एवं साम्यवाद',
      'हिन्द-चीन में राष्ट्रवादी आंदोलन',
      'भारत में राष्ट्रवाद',
      'अर्थव्यवस्था और आजीविका',
      'शहरीकरण एवं शहरी जीवन',
      'व्यापार और भूमंडलीकरण',
      'प्रेस-संस्कृति एवं राष्ट्रवाद',
    ],
    'भूगोल': [
      'भारत : संसाधन एवं उपयोग',
      'कृषि',
      'निर्माण उद्योग',
      'परिवहन, संचार एवं व्यापार',
      'बिहार : कृषि एवं वन संसाधन',
      'मानचित्र अध्ययन',
    ],
    'राजनीति विज्ञान': [
      'लोकतंत्र में सत्ता की साझेदारी',
      'सत्ता में साझेदारी की कार्यप्रणाली',
      'लोकतंत्र में प्रतिस्पर्धा एवं संघर्ष',
      'लोकतंत्र की उपलब्धियाँ',
      'लोकतंत्र की चुनौतियाँ',
    ],
    'अर्थशास्त्र': [
      'अर्थव्यवस्था एवं इसके विकास का इतिहास',
      'राज्य एवं राष्ट्र की आय',
      'मुद्रा, बचत एवं साख',
      'हमारी वित्तीय संस्थाएँ',
      'रोजगार एवं सेवाएँ',
      'वैश्वीकरण',
      'उपभोक्ता जागरण एवं संरक्षण',
    ],
    'आपदा प्रबंधन': [
      'प्राकृतिक आपदा : एक परिचय',
      'प्राकृतिक आपदा एवं प्रबंधन – बाढ़ और सुखाड़',
      'प्राकृतिक आपदा एवं प्रबंधन – भूकंप एवं सुनामी',
      'जीवन रक्षक आकस्मिक प्रबंधन',
      'आपदा काल में वैकल्पिक संचार व्यवस्था',
      'आपदा और सह-अस्तित्व',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final chapters = _chapters[hindiTitle] ?? const <String>[];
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
          for (var i = 0; i < chapters.length; i++)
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
                  title: Text(chapters[i]),
                  subtitle: hindiTitle == 'इतिहास'
                      ? Text(
                          '${HistoryQuestionService.getQuestionsForChapter(10, i + 1).length} MCQs · '
                          '${HistoryQuestionService.getPracticeSetsForChapter(10, i + 1).length} Sets',
                        )
                      : null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: hindiTitle == 'इतिहास'
                      ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => HistoryPracticeSetListScreen(
                              classNumber: 10,
                              chapterNumber: i + 1,
                              chapterName: chapters[i],
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

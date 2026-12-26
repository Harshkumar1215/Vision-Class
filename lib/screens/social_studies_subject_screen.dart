import 'package:material_ui/material_ui.dart';

import '../data/class_10/disaster_management/chapter_01.dart' as disaster01;
import '../data/class_10/disaster_management/chapter_02.dart' as disaster02;
import '../data/class_10/disaster_management/chapter_03.dart' as disaster03;
import '../data/class_10/disaster_management/chapter_04.dart' as disaster04;
import '../data/class_10/disaster_management/chapter_05.dart' as disaster05;
import '../data/class_10/disaster_management/chapter_06.dart' as disaster06;
import '../data/class_10/economics/chapter_01.dart' as economics01;
import '../data/class_10/economics/chapter_02.dart' as economics02;
import '../data/class_10/economics/chapter_03.dart' as economics03;
import '../data/class_10/economics/chapter_04.dart' as economics04;
import '../data/class_10/economics/chapter_05.dart' as economics05;
import '../data/class_10/economics/chapter_06.dart' as economics06;
import '../data/class_10/economics/chapter_07.dart' as economics07;
import '../data/class_10/geography/chapter_01.dart' as geography01;
import '../data/class_10/geography/chapter_02.dart' as geography02;
import '../data/class_10/geography/chapter_03.dart' as geography03;
import '../data/class_10/geography/chapter_04.dart' as geography04;
import '../data/class_10/geography/chapter_05.dart' as geography05;
import '../data/class_10/geography/chapter_06.dart' as geography06;
import '../data/class_10/political_science/chapter_01.dart' as politics01;
import '../data/class_10/political_science/chapter_02.dart' as politics02;
import '../data/class_10/political_science/chapter_03.dart' as politics03;
import '../data/class_10/political_science/chapter_04.dart' as politics04;
import '../data/class_10/political_science/chapter_05.dart' as politics05;
import '../services/history_question_service.dart';
import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../design_system/vision_typography.dart';
import 'history_chapter_list_screen.dart';
import 'practice/mcq_practice_page.dart';

class SocialStudiesSubjectScreen extends StatelessWidget {
  const SocialStudiesSubjectScreen({
    super.key,
    required this.title,
    required this.hindiTitle,
  });

  final String title;
  final String hindiTitle;

  static const _geographyQuestions = [
    geography01.chapter01Questions,
    geography02.chapter02Questions,
    geography03.chapter03Questions,
    geography04.chapter04Questions,
    geography05.chapter05Questions,
    geography06.chapter06Questions,
  ];

  static const _disasterQuestions = [
    disaster01.chapter01Questions,
    disaster02.chapter02Questions,
    disaster03.chapter03Questions,
    disaster04.chapter04Questions,
    disaster05.chapter05Questions,
    disaster06.chapter06Questions,
  ];

  static const _economicsQuestions = [
    economics01.chapter01Questions,
    economics02.chapter02Questions,
    economics03.chapter03Questions,
    economics04.chapter04Questions,
    economics05.chapter05Questions,
    economics06.chapter06Questions,
    economics07.chapter07Questions,
  ];

  static const _politicalScienceQuestions = [
    politics01.chapter01Questions,
    politics02.chapter02Questions,
    politics03.chapter03Questions,
    politics04.chapter04Questions,
    politics05.chapter05Questions,
  ];

  int _questionCount(int index) => switch (hindiTitle) {
    'इतिहास' => HistoryQuestionService.getQuestionsForChapter(
      10,
      index + 1,
    ).length,
    'भूगोल' => _geographyQuestions[index].length,
    'आपदा प्रबंधन' => _disasterQuestions[index].length,
    'अर्थशास्त्र' => _economicsQuestions[index].length,
    'राजनीति विज्ञान' => _politicalScienceQuestions[index].length,
    _ => 0,
  };

  List<MCQQuestion> _practiceQuestions(int index) => switch (hindiTitle) {
    'इतिहास' => [
      for (final question in HistoryQuestionService.getQuestionsForChapter(
        10,
        index + 1,
      ))
        MCQQuestion(
          id: question.id,
          question: question.question,
          options: question.options,
          correctIndex: question.correctIndex,
          explanation: question.explanation,
        ),
    ],
    'भूगोल' => [
      for (final question in _geographyQuestions[index])
        MCQQuestion(
          id: question.id,
          question: question.question,
          options: question.options,
          correctIndex: question.correctIndex,
          explanation: question.explanation,
        ),
    ],
    'आपदा प्रबंधन' => [
      for (final question in _disasterQuestions[index])
        MCQQuestion(
          id: question.id,
          question: question.question,
          options: question.options,
          correctIndex: question.correctIndex,
          explanation: question.explanation,
        ),
    ],
    'अर्थशास्त्र' => [
      for (final question in _economicsQuestions[index])
        MCQQuestion(
          id: question.id,
          question: question.question,
          options: question.options,
          correctIndex: question.correctIndex,
          explanation: question.explanation,
        ),
    ],
    'राजनीति विज्ञान' => [
      for (final question in _politicalScienceQuestions[index])
        MCQQuestion(
          id: question.id,
          question: question.question,
          options: question.options,
          correctIndex: question.correctIndex,
          explanation: question.explanation,
        ),
    ],
    _ => const [],
  };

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
    final questionCounts = List.generate(chapters.length, _questionCount);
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
                              questions: _practiceQuestions(i),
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

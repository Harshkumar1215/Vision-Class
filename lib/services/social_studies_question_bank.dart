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
import 'history_question_service.dart';
import '../screens/practice/mcq_practice_page.dart';

abstract final class SocialStudiesQuestionBank {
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

  static int questionCount(String hindiTitle, int index) =>
      switch (hindiTitle) {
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

  static List<MCQQuestion> questionsForChapter(String hindiTitle, int index) =>
      switch (hindiTitle) {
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

  static const chapters = <String, List<String>>{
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

  static Iterable<MCQQuestion> questionsForSubject(String hindiTitle) sync* {
    final titles = chapters[hindiTitle] ?? const <String>[];
    for (var index = 0; index < titles.length; index++) {
      yield* questionsForChapter(hindiTitle, index);
    }
  }
}

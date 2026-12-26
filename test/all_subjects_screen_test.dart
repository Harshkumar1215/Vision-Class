import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vision_class/data/class_10/english/english_literature_question_bank.dart';
import 'package:vision_class/data/class_10/sanskrit/sanskrit_question_bank.dart';
import 'package:vision_class/design_system/practice_sets_gui.dart';
import 'package:vision_class/data/class_10/english_grammar/english_grammar_question_bank.dart';
import 'package:vision_class/screens/all_subjects_screen.dart';
import 'package:vision_class/screens/history_chapter_list_screen.dart';
import 'package:vision_class/screens/practice/mcq_practice_page.dart';
import 'package:vision_class/screens/social_studies_subject_screen.dart';

void main() {
  test('Sanskrit contains 24 chapters with 100 valid questions each', () {
    expect(class10SanskritChapters, hasLength(24));
    final ids = <String>{};
    for (final chapter in class10SanskritChapters) {
      expect(chapter.questions, hasLength(100));
      for (final question in chapter.questions) {
        expect(ids.add(question.id), isTrue);
        expect(question.options, hasLength(4));
        expect(question.correctIndex, inInclusiveRange(0, 3));
      }
    }
  });

  testWidgets('Sanskrit chapter opens five 20-question sets', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AllSubjectsScreen(selectedClass: 10)),
    );
    final subject = find.text('Sanskrit (संस्कृत)');
    await tester.scrollUntilVisible(subject, 250);
    await tester.tap(subject);
    await tester.pumpAndSettle();
    final chapter = find.text('भूकम्पविभीषिका');
    await tester.scrollUntilVisible(chapter, 250);
    await tester.tap(chapter);
    await tester.pumpAndSettle();

    final sets = tester.widget<PracticeSetsGUI>(find.byType(PracticeSetsGUI));
    expect(sets.questionCounts, [20, 20, 20, 20, 20]);
    await tester.tap(find.text('Start Practice').first);
    await tester.pumpAndSettle();
    final quiz = tester.widget<MCQPracticePage>(find.byType(MCQPracticePage));
    expect(quiz.questions, hasLength(20));
    expect(find.text('पाठस्य प्रमुखः विषयः कः?'), findsOneWidget);
  });

  test('English literature banks contain 2,000 valid questions', () {
    expect(class10EnglishLiteratureQuestions, hasLength(20));
    final ids = <String>{};
    for (final questions in class10EnglishLiteratureQuestions.values) {
      expect(questions, hasLength(100));
      expect(
        questions.map((question) => question.question).toSet(),
        hasLength(100),
      );
      for (final question in questions) {
        expect(ids.add(question.id), isTrue);
        expect(question.options.toSet(), hasLength(4));
        expect(question.correctIndex, inInclusiveRange(0, 3));
      }
    }
    expect(ids, hasLength(2000));
  });

  testWidgets('English subject opens a chapter and its practice set', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AllSubjectsScreen(selectedClass: 10)),
    );
    final english = find.text('English (अंग्रेज़ी)');
    await tester.scrollUntilVisible(english, 250);
    await tester.tap(english);
    await tester.pumpAndSettle();

    expect(find.text('English Literature'), findsOneWidget);
    expect(find.text('English Grammar'), findsNothing);
    expect(find.text('The Pace for Living'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('God Made the Country'), 250);
    expect(find.text('God Made the Country'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('The Last Leaf'), 250);
    await tester.tap(find.text('The Last Leaf'));
    await tester.pumpAndSettle();
    final sets = tester.widget<PracticeSetsGUI>(find.byType(PracticeSetsGUI));
    expect(sets.questionCounts, [20, 20, 20, 20, 20]);
    await tester.tap(find.text('Start Practice').first);
    await tester.pumpAndSettle();
    final quiz = tester.widget<MCQPracticePage>(find.byType(MCQPracticePage));
    expect(quiz.questions, hasLength(20));
    expect(quiz.questions.first.id, 'BSEB-10-ENG-LIT-20-001');
    expect(
      quiz.questions.every((question) => question.explanation.isEmpty),
      isTrue,
    );
  });

  testWidgets('English Grammar opens a chapter and its first practice set', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AllSubjectsScreen(selectedClass: 10)),
    );
    final english = find.text('English Grammar');
    await tester.scrollUntilVisible(english, 150);
    await tester.tap(english);
    await tester.pumpAndSettle();
    expect(find.text('9226 MCQs across 18 chapters'), findsOneWidget);

    await tester.tap(find.text('Tenses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Practice').first);
    await tester.pumpAndSettle();
    expect(find.text('He _____ to school every day.'), findsOneWidget);
    final quiz = tester.widget<MCQPracticePage>(find.byType(MCQPracticePage));
    expect(quiz.questions, hasLength(50));
    expect(quiz.questions.first.correctIndex, 1);
  });

  test('English Grammar records have unique IDs and valid answers', () {
    final questions = class10EnglishGrammarChapters.expand(
      (chapter) => chapter.$2,
    );
    expect(questions, hasLength(9226));
    expect(questions.map((question) => question.id).toSet(), hasLength(9226));
    expect(
      questions.every(
        (question) =>
            question.options.length == 4 &&
            question.correctIndex >= 0 &&
            question.correctIndex < question.options.length,
      ),
      isTrue,
    );
  });

  testWidgets('Political Science opens the available Chapter 1 questions', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SocialStudiesSubjectScreen(
          title: 'Political Science',
          hindiTitle: 'राजनीति विज्ञान',
        ),
      ),
    );
    expect(find.text('400 MCQs · 8 Sets'), findsOneWidget);
    await tester.tap(find.text('लोकतंत्र में सत्ता की साझेदारी'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Practice').first);
    await tester.pumpAndSettle();

    final quiz = tester.widget<MCQPracticePage>(find.byType(MCQPracticePage));
    expect(quiz.questions, hasLength(50));
    expect(quiz.questions.first.id, 'BSEB-10-POL-01-101');
    expect(
      find.text(
        'लोकतंत्र में सामाजिक विभिन्नताओं का समाधान करने का सर्वोत्तम तरीका क्या है?',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Economics chapter opens its first practice set', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SocialStudiesSubjectScreen(
          title: 'Economics',
          hindiTitle: 'अर्थशास्त्र',
        ),
      ),
    );
    expect(find.text('500 MCQs · 10 Sets'), findsWidgets);

    await tester.tap(find.text('अर्थव्यवस्था एवं इसके विकास का इतिहास'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Practice').first);
    await tester.pumpAndSettle();

    final quiz = tester.widget<MCQPracticePage>(find.byType(MCQPracticePage));
    expect(quiz.questions, hasLength(50));
    expect(quiz.questions.first.id, 'BSEB-10-ECO-01-001');
    expect(find.text('भारत को स्वतंत्रता कब प्राप्त हुई?'), findsOneWidget);
  });

  testWidgets('Disaster Management opens chapter practice sets', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SocialStudiesSubjectScreen(
          title: 'Disaster Management',
          hindiTitle: 'आपदा प्रबंधन',
        ),
      ),
    );

    await tester.tap(find.text('प्राकृतिक आपदा : एक परिचय'));
    await tester.pumpAndSettle();

    final practice = tester.widget<SocialStudiesPracticeSetListScreen>(
      find.byType(SocialStudiesPracticeSetListScreen),
    );
    expect(practice.questions, hasLength(500));
    expect(practice.questions.first.id, 'BSEB-10-DM-01-001');
    await tester.tap(find.text('Start Practice').first);
    await tester.pumpAndSettle();

    final quiz = tester.widget<MCQPracticePage>(find.byType(MCQPracticePage));
    expect(quiz.questions, hasLength(50));
    expect(
      find.text('प्राकृतिक आपदाओं का प्रमुख कारण क्या है?'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('subject section includes banners at requested placements', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AllSubjectsScreen(selectedClass: 10)),
    );

    expect(
      find.byKey(const ValueKey('subject-banner-before-class10')),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(find.text('Civics (राजनीति विज्ञान)'), 250);
    expect(
      find.byKey(const ValueKey('subject-banner-between-civics-geography')),
      findsOneWidget,
    );
  });

  testWidgets('all subjects lists Hindi and Sanskrit grammar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AllSubjectsScreen(selectedClass: 10)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hindi Grammar'), findsOneWidget);
    expect(find.text('Sanskrit Grammar'), findsOneWidget);
    expect(find.text('Grammar topics & practice sets'), findsOneWidget);

    await tester.tap(find.text('Hindi Grammar'));
    await tester.pumpAndSettle();

    expect(find.text('Study Topics'), findsNothing);
    expect(find.text('Open practice sets'), findsNothing);
    expect(find.text('2500 MCQs · 5 units'), findsOneWidget);
    await tester.tap(find.text('वर्ण, वर्तनी और संधि'));
    await tester.pumpAndSettle();

    expect(find.text('Start Practice'), findsWidgets);
  });
}

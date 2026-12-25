import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vision_class/screens/exam/exam_ad_section.dart';
import 'package:vision_class/screens/exam/exam_information_screens.dart';

void main() {
  testWidgets('Exam sections choose banner count from item count', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExamAdSection(
            sectionId: 'five-items',
            children: List.generate(5, (index) => Text('Five $index')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('exam-five-items-banner-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('exam-five-items-banner-2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('exam-five-items-banner-3')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('exam-five-items-native')),
      findsOneWidget,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ExamAdSection(
            sectionId: 'six-items',
            children: List.generate(6, (index) => Text('Six $index')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (var index = 1; index <= 3; index++) {
      expect(
        find.byKey(ValueKey('exam-six-items-banner-$index')),
        findsOneWidget,
      );
    }
    expect(find.byKey(const ValueKey('exam-six-items-native')), findsOneWidget);
  });

  testWidgets('inactive Exam screen does not mount banner ads', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ExamDashboardScreen(isSelected: false)),
    );

    expect(find.byKey(const ValueKey('exam-banner-0')), findsNothing);
  });

  testWidgets('Exam subpages place ads in each section', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExamSubjectsScreen()));
    await tester.pumpAndSettle();

    for (final sectionId in [
      'subjects-compulsory',
      'subjects-mother-tongue',
      'subjects-second-language',
      'subjects-elective',
    ]) {
      expect(find.byKey(ValueKey('exam-$sectionId-banner-1')), findsOneWidget);
      expect(find.byKey(ValueKey('exam-$sectionId-banner-2')), findsOneWidget);
      expect(find.byKey(ValueKey('exam-$sectionId-native')), findsOneWidget);
    }

    await tester.pumpWidget(
      const MaterialApp(
        home: ExamInfoScreen(
          title: 'Frequently asked questions',
          items: [
            ('Question 1', 'Answer 1'),
            ('Question 2', 'Answer 2'),
            ('Question 3', 'Answer 3'),
            ('Question 4', 'Answer 4'),
            ('Question 5', 'Answer 5'),
            ('Question 6', 'Answer 6'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(
        const ValueKey('exam-info-Frequently asked questions-banner-1'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('exam-info-Frequently asked questions-banner-2'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('exam-info-Frequently asked questions-banner-3'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('exam-info-Frequently asked questions-native'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Exam screen shows five banner placements after each 3 cards', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [const Size(390, 1000), const Size(900, 1400)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(const MaterialApp(home: ExamDashboardScreen()));
      await tester.pumpAndSettle();

      for (var index = 0; index < 5; index++) {
        expect(find.byKey(ValueKey('exam-banner-$index')), findsOneWidget);
      }

      const cardTitlesAfterGroups = [
        'सम्पूर्ण पाठ्यक्रम',
        'MCQ पैटर्न',
        'लघु उत्तरीय प्रश्न',
        'अन्य एवं ऐच्छिक विषय',
        'परीक्षा की तैयारी',
      ];
      for (var index = 0; index < cardTitlesAfterGroups.length; index++) {
        expect(
          tester.getTopLeft(find.byKey(ValueKey('exam-banner-$index'))).dy,
          greaterThan(
            tester.getBottomLeft(find.text(cardTitlesAfterGroups[index])).dy,
          ),
        );
      }
    }
  });
}

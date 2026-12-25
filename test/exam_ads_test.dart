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

  testWidgets('Exam content uses larger readable text styles', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ExamInfoScreen(
          title: 'Readability',
          items: [('Question', 'Details')],
        ),
      ),
    );

    final scaffoldTheme = Theme.of(tester.element(find.byType(Scaffold)));
    final cardTheme = Theme.of(tester.element(find.text('Question')));
    expect(
      cardTheme.textTheme.bodyMedium!.fontSize!,
      closeTo(scaffoldTheme.textTheme.bodyMedium!.fontSize! * 1.15, 0.01),
    );
  });

  testWidgets('dashboard ads are replaced by the current Exam section ads', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const ExamDashboardScreen(),
        routes: {
          '/exam/परीक्षा परिचय': (_) => const ExamInfoScreen(
            title: 'परीक्षा का परिचय',
            items: [
              ('परीक्षा बोर्ड', 'बिहार विद्यालय परीक्षा समिति'),
              ('परीक्षा', 'मैट्रिक'),
              ('कक्षा', '10वीं'),
              ('परीक्षा माध्यम', 'ऑफलाइन'),
              ('प्रश्न पढ़ने का समय', '15 मिनट'),
              ('वस्तुनिष्ठ प्रश्न', 'OMR शीट'),
              ('विषयनिष्ठ प्रश्न', 'उत्तर पुस्तिका'),
            ],
          ),
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('परीक्षा परिचय'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('exam-banner-0')), findsNothing);
    expect(find.byKey(const ValueKey('exam-dashboard-native')), findsNothing);
    expect(
      find.byKey(const ValueKey('exam-info-परीक्षा का परिचय-banner-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('exam-info-परीक्षा का परिचय-native')),
      findsOneWidget,
    );
  });

  testWidgets('Exam subpages place ads in each section', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExamSubjectsScreen()));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('exam-subjects-compulsory-banner-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('exam-subjects-compulsory-banner-2')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('exam-subjects-compulsory-native')),
      findsOneWidget,
    );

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
      find.byKey(const ValueKey('exam-info-Frequently asked questions-native')),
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

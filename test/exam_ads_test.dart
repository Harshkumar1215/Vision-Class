import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vision_class/screens/exam/exam_information_screens.dart';

void main() {
  testWidgets('inactive Exam screen does not mount banner ads', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ExamDashboardScreen(isSelected: false)),
    );

    expect(find.byKey(const ValueKey('exam-banner-0')), findsNothing);
  });

  testWidgets('Exam screen shows five banner placements after each 3 cards', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [const Size(390, 1000), const Size(900, 1400)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        const MaterialApp(home: ExamDashboardScreen()),
      );
      await tester.pumpAndSettle();

      for (var index = 0; index < 5; index++) {
        expect(
          find.byKey(ValueKey('exam-banner-$index')),
          findsOneWidget,
        );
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
            tester.getBottomLeft(
              find.text(cardTitlesAfterGroups[index]),
            ).dy,
          ),
        );
      }
    }
  });
}

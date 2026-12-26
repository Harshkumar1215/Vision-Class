import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vision_class/screens/all_subjects_screen.dart';
import 'package:vision_class/screens/history_chapter_list_screen.dart';
import 'package:vision_class/screens/social_studies_subject_screen.dart';

void main() {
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
  });

  testWidgets('all subjects lists Hindi and Sanskrit grammar', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AllSubjectsScreen(selectedClass: 10)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hindi Grammar'), findsOneWidget);
    expect(find.text('Sanskrit Grammar'), findsOneWidget);
    expect(find.text('Grammar topics & practice sets'), findsNWidgets(2));
  });
}

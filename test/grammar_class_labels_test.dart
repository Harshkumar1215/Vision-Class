import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/screens/hindi_chapter_list_screen.dart';
import 'package:vision_class/screens/practice/mcq_practice_page.dart';
import 'package:vision_class/screens/practice/practice_collections_screen.dart';

void main() {
  testWidgets('Hindi grammar screens do not show class labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HindiChapterListScreen(selectedClass: 10, grammarOnly: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hindi Grammar'), findsOneWidget);
    expect(find.textContaining('Class'), findsNothing);
  });

  testWidgets('Sanskrit grammar collection does not show class labels', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'selected_class': 10});
    await tester.pumpWidget(
      const MaterialApp(
        home: PracticeCollectionsScreen(
          title: 'Sanskrit Grammar',
          subjectFilter: 'Sanskrit Grammar',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Class'), findsNothing);
  });

  testWidgets('grammar MCQ header omits the class label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MCQPracticePage(
          subject: 'Hindi Grammar',
          chapter: 'संज्ञा',
          classNumber: 10,
          setNumber: 1,
          showClassLabel: false,
          questions: [
            MCQQuestion(
              id: 'grammar-test',
              question: 'संज्ञा किसे कहते हैं?',
              options: ['A', 'B', 'C', 'D'],
              correctIndex: 0,
              explanation: 'Test explanation',
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Class'), findsNothing);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vision_class/screens/all_subjects_screen.dart';
import 'package:vision_class/screens/hindi_chapter_list_screen.dart';
import 'package:vision_class/screens/practice/mcq_practice_page.dart';

void main() {
  testWidgets('Hindi grammar screens do not show class labels', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HindiChapterListScreen(selectedClass: 10, grammarOnly: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hindi Grammar'), findsOneWidget);
    expect(find.textContaining('Class'), findsNothing);
  });

  testWidgets('Sanskrit grammar links every Samas set without class labels', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AllSubjectsScreen(selectedClass: 10)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sanskrit Grammar'));
    await tester.pumpAndSettle();
    expect(find.text('Chapter Practice'), findsOneWidget);
    expect(find.text('3500 MCQs across 7 chapters'), findsOneWidget);
    expect(find.textContaining('Class'), findsNothing);

    expect(find.text('Study Topics'), findsNothing);
    expect(find.text('Set 1'), findsNothing);
    final samasChapter = find.text('समास');
    await tester.tap(samasChapter);
    await tester.pumpAndSettle();
    expect(find.text('11', skipOffstage: false), findsNothing);
    expect(find.text('Practice Sets'), findsOneWidget);
    final lastSet = find.text('10').hitTestable();
    await tester.scrollUntilVisible(
      lastSet,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(lastSet);
    await tester.pumpAndSettle();

    final quiz = tester.widget<MCQPracticePage>(find.byType(MCQPracticePage));
    expect(quiz.classNumber, 10);
    expect(quiz.chapter, 'समास');
    expect(quiz.setNumber, 10);
    expect(quiz.showClassLabel, isFalse);
    expect(quiz.questions.map((question) => question.id), [
      for (var number = 451; number <= 500; number++) 'BSEB-10-SKG-02-$number',
    ]);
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

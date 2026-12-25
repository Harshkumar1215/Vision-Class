import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/screens/practice/mcq_practice_page.dart';

void main() {
  testWidgets('50:50 removes two wrong options and persists per question', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final questions = [
      MCQQuestion(
        id: 'hint-q1',
        question: 'Question one?',
        options: ['Correct one', 'Wrong one A', 'Wrong one B', 'Wrong one C'],
        correctIndex: 0,
        explanation: 'Explanation one.',
      ),
      MCQQuestion(
        id: 'hint-q2',
        question: 'Question two?',
        options: ['Wrong two A', 'Wrong two B', 'Wrong two C', 'Correct two'],
        correctIndex: 3,
        explanation: 'Explanation two.',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: MCQPracticePage(
          subject: 'Mathematics',
          chapter: 'Test',
          classNumber: 10,
          setNumber: 1,
          questions: questions,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('fifty-fifty-hint')));
    await tester.pumpAndSettle();

    final firstEliminated = _eliminatedIndices(tester, 'hint-q1');
    expect(firstEliminated, hasLength(2));
    expect(firstEliminated, isNot(contains(0)));
    expect(find.text('0 attempted'), findsOneWidget);
    expect(find.text('2 incorrect options eliminated.'), findsOneWidget);

    final originalOrder = [
      'Correct one',
      'Wrong one A',
      'Wrong one B',
      'Wrong one C',
    ];
    for (var index = 0; index < originalOrder.length - 1; index++) {
      expect(
        tester.getTopLeft(find.text(originalOrder[index])).dy,
        lessThan(
          tester.getTopLeft(find.text(originalOrder[index + 1])).dy,
        ),
      );
    }

    await tester.tap(
      find.byKey(ValueKey('eliminated-option-hint-q1-${firstEliminated.first}')),
    );
    await tester.pump();
    expect(find.text('0 attempted'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('answer-option-hint-q1-0')));
    await tester.pump();
    expect(find.text('1 attempted'), findsOneWidget);
    expect(find.text('Hint Used'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fifty-fifty-hint')));
    await tester.pumpAndSettle();
    final secondEliminated = _eliminatedIndices(tester, 'hint-q2');
    expect(secondEliminated, hasLength(2));
    expect(secondEliminated, isNot(contains(3)));

    await tester.tap(find.text('Previous'));
    await tester.pumpAndSettle();
    expect(_eliminatedIndices(tester, 'hint-q1'), firstEliminated);
    expect(find.text('Hint Used'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(_eliminatedIndices(tester, 'hint-q2'), secondEliminated);
  });

  testWidgets('hint is disabled when the current answer is evaluated', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        home: MCQPracticePage(
          subject: 'Science',
          chapter: 'Test',
          classNumber: 10,
          setNumber: 1,
          questions: [
            MCQQuestion(
              id: 'answered-question',
              question: 'Already answered?',
              options: ['A', 'B', 'C', 'D'],
              correctIndex: 1,
              explanation: 'Explanation.',
            ),
          ],
          initialAnswers: const {'answered-question': 1},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('fifty-fifty-hint')));
    await tester.pump();

    expect(
      find.byKey(const ValueKey('eliminated-option-answered-question-0')),
      findsNothing,
    );
    expect(find.text('Hint Used'), findsNothing);
  });
}

List<int> _eliminatedIndices(WidgetTester tester, String questionId) => [
  for (var index = 0; index < 4; index++)
    if (find
        .byKey(ValueKey('eliminated-option-$questionId-$index'))
        .evaluate()
        .isNotEmpty)
      index,
];

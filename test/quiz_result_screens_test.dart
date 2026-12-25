import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vision_class/screens/practice/quiz_result_screens.dart';
import 'package:vision_class/widgets/settings_ad_placements.dart';

void main() {
  test('result calculations separate score and accuracy', () {
    final result = _attempt([
      _question('right', 2, 2),
      _question('wrong-one', 1, 0, hintUsed: true),
      _question('unanswered-hint', null, 1, hintUsed: true),
      _question('wrong-two', 0, 3),
    ]);

    expect(result.totalQuestions, 4);
    expect(result.attemptedQuestions, 3);
    expect(result.correctAnswers, 1);
    expect(result.incorrectAnswers, 2);
    expect(result.unattemptedQuestions, 1);
    expect(result.finalScore, 1);
    expect(result.scorePercentage, 25);
    expect(result.accuracyPercentage, closeTo(33.333, 0.01));
    expect(result.hintsUsed, 2);
    expect(result.questionsAnsweredWithHints, 1);
    expect(result.questionsAnsweredWithoutHints, 2);
    expect(result.mistakeQuestions.map((question) => question.questionId), [
      'wrong-one',
      'wrong-two',
    ]);
  });

  test('zero attempts are safe and hint-only questions are not mistakes', () {
    final result = _attempt([_question('hint-only', null, 0, hintUsed: true)]);

    expect(result.accuracyPercentage, 0);
    expect(result.scorePercentage, 0);
    expect(result.incorrectAnswers, 0);
    expect(result.mistakeQuestions, isEmpty);
    expect(result.hintsUsed, 1);
  });

  testWidgets('review navigates only wrong answers and returns to result', (
    tester,
  ) async {
    final result = _attempt([
      _question('correct', 0, 0, number: 2),
      _question(
        'wrong-one',
        1,
        0,
        number: 5,
        question: 'First wrong question?',
        explanation: 'First explanation.',
      ),
      _question(
        'unanswered',
        null,
        1,
        number: 7,
        question: 'Unanswered question?',
        hintUsed: true,
      ),
      _question(
        'wrong-two',
        2,
        3,
        number: 9,
        question: 'Second wrong question?',
        explanation: 'Second explanation.',
      ),
    ]);
    expect(result.incorrectAnswers, 2);
    expect(result.mistakeQuestions, hasLength(2));

    await tester.pumpWidget(
      MaterialApp(home: QuizResultScreen(result: result)),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Review Your Mistakes (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Review Your Mistakes (2)'), findsOneWidget);
    await tester.tap(find.text('Review Your Mistakes (2)'));
    await tester.pumpAndSettle();

    expect(find.text('First wrong question?'), findsOneWidget);
    expect(find.text('B. Option 1'), findsOneWidget);
    expect(find.text('A. Option 0'), findsOneWidget);
    expect(find.text('First explanation.'), findsOneWidget);
    expect(find.text('Unanswered question?'), findsNothing);
    expect(find.textContaining('Question 5'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('mistake-review-banner-wrong-one')),
      findsOneWidget,
    );
    expect(find.byType(InlineBannerAd), findsOneWidget);

    await tester.tap(find.text('Next Mistake'));
    await tester.pumpAndSettle();
    expect(find.text('Second wrong question?'), findsOneWidget);
    expect(find.textContaining('Question 9'), findsOneWidget);
    expect(find.text('Second explanation.'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('mistake-review-banner-wrong-two')),
      findsOneWidget,
    );
    expect(find.byType(InlineBannerAd), findsOneWidget);

    await tester.tap(find.text('Finish Review'));
    await tester.pumpAndSettle();
    expect(find.text('Test Result'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('quiz-result-action-banner')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.byType(InlineBannerAd), findsOneWidget);
  });

  testWidgets(
    'result without mistakes shows banner below the great-work card',
    (tester) async {
      final result = _attempt([_question('right', 0, 0)]);

      await tester.pumpWidget(
        MaterialApp(home: QuizResultScreen(result: result)),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('quiz-result-action-banner')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Great work! There are no incorrect answers to review.'),
        findsOneWidget,
      );
      expect(find.byType(InlineBannerAd), findsOneWidget);
    },
  );
}

QuizAttemptResult _attempt(List<QuizQuestionResult> questions) {
  final startedAt = DateTime(2026);
  return QuizAttemptResult(
    attemptId: 'test-attempt',
    subject: 'Mathematics',
    testName: 'Practice Set',
    startedAt: startedAt,
    submittedAt: startedAt.add(const Duration(minutes: 5)),
    questions: questions,
  );
}

QuizQuestionResult _question(
  String id,
  int? selected,
  int? correct, {
  int number = 1,
  String question = 'Question?',
  String explanation = 'Explanation.',
  bool hintUsed = false,
}) => QuizQuestionResult(
  questionId: id,
  questionNumber: number,
  question: question,
  options: const ['Option 0', 'Option 1', 'Option 2', 'Option 3'],
  selectedIndex: selected,
  correctIndex: correct,
  explanation: explanation,
  hintUsed: hintUsed,
  bookmarked: false,
);

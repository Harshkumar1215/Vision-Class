import 'package:flutter_test/flutter_test.dart';
import 'package:vision_class/services/hindi_question_service.dart';
import 'package:vision_class/services/history_question_service.dart';
import 'package:vision_class/services/math_question_service.dart';
import 'package:vision_class/services/science_question_service.dart';

void main() {
  test('Class 8 and 9 do not receive Class 10 Math or Science questions', () {
    for (final grade in [8, 9]) {
      expect(MathQuestionService.getQuestionsForChapter(grade, 1), isEmpty);
      expect(ScienceQuestionService.getQuestionsForChapter(grade, 1), isEmpty);
    }
    expect(MathQuestionService.getQuestionsForChapter(10, 1), isNotEmpty);
    expect(ScienceQuestionService.getQuestionsForChapter(10, 1), isNotEmpty);
  });

  test('Only Hindi grammar is shared across supported classes', () {
    for (final grade in [8, 9]) {
      final chapters = HindiQuestionService.getChapters(grade);
      expect(chapters, isNotEmpty);
      expect(
        chapters.every((chapter) => chapter['section'] == 'व्याकरण'),
        isTrue,
      );
      expect(HindiQuestionService.getQuestionsForChapter(grade, 1), isEmpty);
      expect(
        HindiQuestionService.getQuestionsForChapter(grade, 30),
        isNotEmpty,
      );
    }
    expect(HindiQuestionService.getQuestionsForChapter(10, 1), isNotEmpty);
  });

  for (var chapter = 1; chapter <= 8; chapter++) {
    test(
      'Class 10 History chapter $chapter provides 500 questions in 10 sets',
      () {
        final questions = HistoryQuestionService.getQuestionsForChapter(
          10,
          chapter,
        );
        final sets = HistoryQuestionService.getPracticeSetsForChapter(
          10,
          chapter,
        );

        expect(questions, hasLength(500));
        expect(sets, hasLength(10));
        expect(sets.every((set) => set.length == 50), isTrue);
        expect(
          questions.every(
            (question) =>
                question.chapterNumber == chapter &&
                question.options.length == 4 &&
                question.correctIndex >= 0 &&
                question.correctIndex < question.options.length &&
                question.answer == question.options[question.correctIndex],
          ),
          isTrue,
        );
        expect(
          questions.map((question) => question.id).toSet(),
          hasLength(500),
        );
        expect(
          HistoryQuestionService.getQuestionsForChapter(9, chapter),
          isEmpty,
        );
        expect(HistoryQuestionService.getQuestionsForChapter(10, 9), isEmpty);
      },
    );
  }
}

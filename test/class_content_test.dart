import 'package:flutter_test/flutter_test.dart';
import 'package:vision_class/services/hindi_question_service.dart';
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
}

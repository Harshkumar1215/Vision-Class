import '../data/class_10/history/chapter_01.dart';
import '../data/class_10/history/history_mcq.dart';

class HistoryQuestionService {
  const HistoryQuestionService._();

  static List<HistoryMcq> getQuestionsForChapter(
    int classNumber,
    int chapterNumber,
  ) {
    if (classNumber != 10 || chapterNumber != 1) {
      return const [];
    }
    return chapter01Questions;
  }

  static List<List<HistoryMcq>> getPracticeSetsForChapter(
    int classNumber,
    int chapterNumber,
  ) {
    final questions = getQuestionsForChapter(classNumber, chapterNumber);
    return [
      for (var start = 0; start < questions.length; start += 50)
        questions.sublist(
          start,
          start + 50 < questions.length ? start + 50 : questions.length,
        ),
    ];
  }
}

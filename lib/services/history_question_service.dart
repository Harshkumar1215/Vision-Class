import '../data/class_10/history/chapter_01.dart';
import '../data/class_10/history/chapter_02.dart';
import '../data/class_10/history/chapter_03.dart';
import '../data/class_10/history/chapter_04.dart';
import '../data/class_10/history/chapter_05.dart';
import '../data/class_10/history/chapter_06.dart';
import '../data/class_10/history/chapter_07.dart';
import '../data/class_10/history/chapter_08.dart';
import '../data/class_10/history/history_mcq.dart';

class HistoryQuestionService {
  const HistoryQuestionService._();

  static List<HistoryMcq> getQuestionsForChapter(
    int classNumber,
    int chapterNumber,
  ) {
    if (classNumber != 10) {
      return const [];
    }
    return switch (chapterNumber) {
      1 => chapter01Questions,
      2 => chapter02Questions,
      3 => chapter03Questions,
      4 => chapter04Questions,
      5 => chapter05Questions,
      6 => chapter06Questions,
      7 => chapter07Questions,
      8 => chapter08Questions,
      _ => const [],
    };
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

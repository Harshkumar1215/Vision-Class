import '../data/class_10/hindi/question_bank/hindi_question_bank.dart';

class HindiQuestionService {
  const HindiQuestionService._();

  static List<Map<String, dynamic>> getChapters(int classNumber) {
    if (classNumber != 10) return const [];
    return chapterTitles.entries
        .map(
          (entry) => {
            'chapterNumber': entry.key,
            'name': entry.value,
            'section': chapterSections[entry.key] ?? '',
            'questionCount': questionsForChapter(entry.key).length,
          },
        )
        .toList(growable: false);
  }

  static List<HindiMcq> getQuestionsForChapter(
    int classNumber,
    int chapterNumber,
  ) {
    if (classNumber != 10) return const [];
    return questionsForChapter(chapterNumber);
  }

  static List<List<HindiMcq>> getPracticeSetsForChapter(
    int classNumber,
    int chapterNumber,
  ) {
    final questions = getQuestionsForChapter(classNumber, chapterNumber);
    return List.generate(10, (index) {
      final start = index * 50;
      if (start >= questions.length) return const <HindiMcq>[];
      final end = (start + 50).clamp(0, questions.length);
      return questions.sublist(start, end);
    }, growable: false);
  }
}

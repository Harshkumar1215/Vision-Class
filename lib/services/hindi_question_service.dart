import '../data/class_10/hindi/question_bank/hindi_question_bank.dart';

class HindiQuestionService {
  const HindiQuestionService._();

  static List<Map<String, dynamic>> getChapters(int classNumber) {
    return chapterTitles.entries
        .where((entry) => _canRead(classNumber, entry.key))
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
    if (!_canRead(classNumber, chapterNumber)) return const [];
    return questionsForChapter(chapterNumber);
  }

  static bool _canRead(int classNumber, int chapterNumber) =>
      classNumber == 10 ||
      ((classNumber == 8 || classNumber == 9) &&
          chapterSections[chapterNumber] == 'व्याकरण');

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

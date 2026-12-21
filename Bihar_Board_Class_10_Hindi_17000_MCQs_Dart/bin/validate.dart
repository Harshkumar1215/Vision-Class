import '../lib/hindi_question_bank.dart';

void main() {
  final ids = <String>{};
  var total = 0;
  for (final entry in questionsByChapter.entries) {
    final questions = entry.value;
    if (questions.length != 500) {
      throw StateError('Incorrect count for unit ${entry.key}');
    }
    final stems = <String>{};
    for (final q in questions) {
      if (!ids.add(q.id) ||
          !stems.add(q.question) ||
          q.chapterNumber != entry.key ||
          q.section != chapterSections[entry.key] ||
          q.options.length != 4 ||
          q.options.toSet().length != 4 ||
          q.correctIndex < 0 ||
          q.correctIndex > 3 ||
          q.options[q.correctIndex] != q.answer ||
          q.explanation.trim().isEmpty) {
        throw StateError('Invalid MCQ: ${q.id}');
      }
    }
    total += questions.length;
    print('Unit ${entry.key}: ${questions.length} valid records');
  }
  if (questionsByChapter.length != 34 || total != 17000) {
    throw StateError('Invalid total');
  }
  print('All $total records passed.');
}

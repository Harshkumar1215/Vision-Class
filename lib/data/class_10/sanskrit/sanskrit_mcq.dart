class SanskritMcq {
  const SanskritMcq({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
}

class SanskritChapter {
  const SanskritChapter({
    required this.book,
    required this.unit,
    required this.title,
    required this.questions,
  });

  final String book;
  final int unit;
  final String title;
  final List<SanskritMcq> questions;
}

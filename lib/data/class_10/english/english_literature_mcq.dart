class EnglishLiteratureMcq {
  const EnglishLiteratureMcq({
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

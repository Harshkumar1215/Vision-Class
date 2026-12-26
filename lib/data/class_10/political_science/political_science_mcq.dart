/// A Class 10 Political Science practice question.
class PoliticalScienceMcq {
  final String id;
  final int chapterNumber;
  final int number;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const PoliticalScienceMcq({
    required this.id,
    required this.chapterNumber,
    required this.number,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  String get answer => options[correctIndex];
}

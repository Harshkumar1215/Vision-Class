/// A Class 10 Geography multiple-choice question.
class GeographyMcq {
  final String id;
  final int chapterNumber;
  final int number;
  final String topic;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String answer;
  final String explanation;
  final String difficulty;
  final String questionType;
  final int marks;
  final String sourceType;

  const GeographyMcq({
    required this.id,
    required this.chapterNumber,
    required this.number,
    required this.topic,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.answer,
    required this.explanation,
    required this.difficulty,
    required this.questionType,
    required this.marks,
    required this.sourceType,
  });

  bool isCorrect(int selectedIndex) => selectedIndex == correctIndex;
}

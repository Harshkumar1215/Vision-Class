/// One mathematics practice question, in Hindi.
class MathMcq {
  final String id;
  final int chapterNumber;
  final String topic;
  final String question;
  final List<String> options;
  /// Zero-based: 0=A, 1=B, 2=C, 3=D.
  final int correctIndex;
  final String answer;
  final String explanation;
  final String kind;

  const MathMcq({
    required this.id,
    required this.chapterNumber,
    required this.topic,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.answer,
    required this.explanation,
    required this.kind,
  });

  bool isCorrect(int selectedIndex) => selectedIndex == correctIndex;

  Map<String, dynamic> toJson() => {
    'id': id,
    'chapterNumber': chapterNumber,
    'topic': topic,
    'question': question,
    'options': options,
    'correctIndex': correctIndex,
    'answer': answer,
    'explanation': explanation,
    'kind': kind,
  };
}

import 'package:material_ui/material_ui.dart';

import '../../design_system/practice_sets_gui.dart';
import '../../design_system/vision_components.dart';

import '../../auth/registered_class_guard.dart';
import '../../services/auth_service.dart';
import '../../services/local_learning_store.dart';
import '../../services/math_question_service.dart';
import '../../services/science_question_service.dart';
import '../../services/hindi_question_service.dart';
import 'mcq_practice_page.dart';

class PracticeCollectionsScreen extends StatefulWidget {
  const PracticeCollectionsScreen({
    super.key,
    required this.title,
    this.record,
    this.subjectFilter,
  });

  final String title;
  final String? record;
  final String? subjectFilter;

  @override
  State<PracticeCollectionsScreen> createState() =>
      _PracticeCollectionsScreenState();
}

class _PracticeCollectionsScreenState extends State<PracticeCollectionsScreen> {
  final _auth = AuthService();
  final _store = LocalLearningStore();
  late Future<int?> _grade = _loadGrade();

  Future<int?> _loadGrade() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final profile = await _auth.loadProfile(user.uid);
    final grade = profile?['selectedClass'];
    return grade is int && const {8, 9, 10}.contains(grade) ? grade : null;
  }

  Map<String, Iterable<MCQQuestion> Function()> _banks(int grade) => {
    'Sanskrit Grammar': () => _sanskritGrammar,
    'Mathematics (गणित)': () sync* {
      for (final chapter in MathQuestionService.getMathChapters(grade)) {
        for (final q in MathQuestionService.getQuestionsForChapter(
          grade,
          chapter['chapterNumber'] as int,
        )) {
          yield MCQQuestion(
            id: q.id,
            question: q.question,
            options: q.options,
            correctIndex: q.correctIndex,
            explanation: q.explanation,
          );
        }
      }
    },
    'Science (विज्ञान)': () sync* {
      for (final chapter in ScienceQuestionService.getScienceChapters(grade)) {
        for (final q in ScienceQuestionService.getQuestionsForChapter(
          grade,
          chapter['chapterNumber'] as int,
        )) {
          yield MCQQuestion(
            id: q.id,
            question: q.question,
            options: q.options,
            correctIndex: q.correctIndex,
            explanation: q.explanation,
          );
        }
      }
    },
    'Hindi (हिन्दी)': () sync* {
      for (final chapter in HindiQuestionService.getChapters(grade)) {
        for (final q in HindiQuestionService.getQuestionsForChapter(
          grade,
          chapter['chapterNumber'] as int,
        )) {
          yield MCQQuestion(
            id: q.id,
            question: q.question,
            options: q.options,
            correctIndex: q.correctIndex,
            explanation: q.explanation,
          );
        }
      }
    },
  };

  Future<void> _open(
    int grade,
    String subject,
    String chapter,
    int set,
    List<MCQQuestion> questions,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RegisteredClassGuard(
          requiredClass: grade,
          child: MCQPracticePage(
            subject: subject,
            chapter: chapter,
            classNumber: grade,
            setNumber: set,
            questions: questions,
          ),
        ),
      ),
    );
    if (mounted && widget.record != null) {
      setState(() => _grade = _loadGrade());
    }
  }

  Future<List<Widget>> _items(int grade) async {
    final record = widget.record;
    final banks = _banks(grade);
    final filter = widget.subjectFilter;
    if (filter != null) banks.removeWhere((name, _) => name != filter);
    if (record == null) {
      return [
        for (final entry in banks.entries)
          if (entry.value().toList() case final questions
              when questions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: VisionCard(
                child: ListTile(
                  leading: const Icon(Icons.library_books_outlined),
                  title: Text(entry.key),
                  subtitle: Text(
                    '${(questions.length + 99) ~/ 100} sets · ${questions.length} MCQs',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showSubject(grade, entry.key, questions),
                ),
              ),
            ),
      ];
    }
    final data = await _store.readRecord(grade, record);
    final mistakeCounts = data['counts'];
    final ids = switch (data[record == 'bookmarks'
        ? 'questionIds'
        : 'counts']) {
      final List values => values.whereType<String>().toSet(),
      final Map values => values.keys.whereType<String>().toSet(),
      _ => <String>{},
    };
    return [
      for (final entry in banks.entries)
        if (entry.value().where((q) => ids.contains(q.id)).toList()
            case final questions when questions.isNotEmpty)
          if (record == 'mistakes')
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: VisionCard(
                child: ListTile(
                  leading: const Icon(Icons.replay_circle_filled_outlined),
                  title: Text(entry.key),
                  subtitle: Text('${questions.length} missed MCQs'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showMistakes(
                    grade,
                    entry.key,
                    questions,
                    mistakeCounts is Map ? mistakeCounts : const {},
                  ),
                ),
              ),
            )
          else
            ExpansionTile(
              title: Text(entry.key),
              subtitle: Text('${questions.length} questions'),
              children: [
                ListTile(
                  title: const Text('Practice all'),
                  onTap: () =>
                      _open(grade, entry.key, widget.title, 1, questions),
                ),
                for (final question in questions)
                  ListTile(
                    title: Text(question.question),
                    onTap: () => _open(
                      grade,
                      entry.key,
                      '${widget.title} / ${question.id}',
                      1,
                      [question],
                    ),
                  ),
              ],
            ),
    ];
  }

  void _showMistakes(
    int grade,
    String subject,
    List<MCQQuestion> questions,
    Map<dynamic, dynamic> counts,
  ) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RegisteredClassGuard(
          requiredClass: grade,
          child: Scaffold(
            appBar: AppBar(title: Text(subject)),
            body: VisionScreenBody(
              children: [
                VisionPremiumBanner(
                  title: widget.title,
                  description: 'Class $grade · ${questions.length} missed MCQs',
                  icon: Icons.replay_circle_filled_outlined,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () =>
                      _open(grade, subject, widget.title, 1, questions),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Practice all mistakes'),
                ),
                const SizedBox(height: 16),
                for (final question in questions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: VisionCard(
                      child: ListTile(
                        title: Text(question.question),
                        subtitle: Text(
                          'Incorrect attempts: ${counts[question.id] ?? 0}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _open(
                          grade,
                          subject,
                          '${widget.title} / ${question.id}',
                          1,
                          [question],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSubject(int grade, String subject, List<MCQQuestion> questions) {
    final sets = [
      for (var start = 0; start < questions.length; start += 100)
        questions.skip(start).take(100).toList(),
    ];
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RegisteredClassGuard(
          requiredClass: grade,
          child: Scaffold(
            appBar: AppBar(title: Text(subject)),
            body: VisionScreenBody(
              children: [
                VisionPremiumBanner(
                  title: widget.subjectFilter ?? 'Subject Practice Sets',
                  description:
                      'Class $grade · ${sets.length} sets · ${questions.length} MCQs',
                  icon: Icons.library_books_outlined,
                ),
                const SizedBox(height: 16),
                PracticeSetsGUI(
                  classNumber: grade,
                  subject: subject,
                  chapter: 'Subject practice',
                  questionCounts: sets.map((set) => set.length).toList(),
                  onSetTap: (set) => _open(
                    grade,
                    subject,
                    'Subject practice',
                    set,
                    sets[set - 1],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: FutureBuilder<int?>(
      future: _grade,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final grade = snapshot.data;
        if (grade == null) {
          return _retry('Could not load your registered class.');
        }
        return FutureBuilder<List<Widget>>(
          future: _items(grade),
          builder: (context, items) {
            if (items.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (items.hasError) {
              return _retry('Could not load practice questions.');
            }
            final rows = items.data ?? [];
            if (rows.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    widget.record == 'mistakes'
                        ? 'No missed questions yet. Incorrect answers from practice will appear here.'
                        : 'No questions available here yet.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return widget.record == null || widget.record == 'mistakes'
                ? VisionScreenBody(children: rows)
                : ListView(children: rows);
          },
        );
      },
    ),
  );

  Widget _retry(String message) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message),
        TextButton(
          onPressed: () => setState(() => _grade = _loadGrade()),
          child: const Text('Retry'),
        ),
      ],
    ),
  );
}

final _sanskritGrammar = [
  MCQQuestion(
    id: 'common-sanskrit-grammar-01',
    question: 'बालकः पठति। इस वाक्य में क्रिया-पद कौन-सा है?',
    options: ['बालकः', 'पठति', 'बालकम्', 'पठन्ति'],
    correctIndex: 1,
    explanation: 'पठति का अर्थ है “पढ़ता है”। यह वाक्य की क्रिया है।',
  ),
  MCQQuestion(
    id: 'common-sanskrit-grammar-02',
    question: '“फलम्” का बहुवचन क्या है?',
    options: ['फलम्', 'फले', 'फलानि', 'फलस्य'],
    correctIndex: 2,
    explanation: 'नपुंसकलिंग “फल” का प्रथमा बहुवचन “फलानि” है।',
  ),
  MCQQuestion(
    id: 'common-sanskrit-grammar-03',
    question: '“गच्छतः” में कौन-सा वचन है?',
    options: ['एकवचन', 'द्विवचन', 'बहुवचन', 'इनमें से कोई नहीं'],
    correctIndex: 1,
    explanation: 'लट् लकार में गच्छति, गच्छतः और गच्छन्ति क्रमशः एकवचन, द्विवचन और बहुवचन हैं।',
  ),
  MCQQuestion(
    id: 'common-sanskrit-grammar-04',
    question: '“रामस्य पुस्तकम्” में “रामस्य” की विभक्ति क्या है?',
    options: ['प्रथमा', 'द्वितीया', 'तृतीया', 'षष्ठी'],
    correctIndex: 3,
    explanation:
        '“रामस्य” का अर्थ है “राम का”। संबंध बताने के लिए षष्ठी विभक्ति है।',
  ),
];

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/class_10/english/english_chapters.dart';
import '../../data/class_10/english/english_literature_question_bank.dart';
import '../../data/class_10/english_grammar/english_grammar_question_bank.dart';
import '../../data/class_10/sanskrit/sanskrit_question_bank.dart';
import '../../data/class_10/sanskrit_grammar/sanskrit_grammar_question_bank.dart';
import '../../design_system/practice_sets_gui.dart';
import '../../design_system/vision_components.dart';
import '../../services/hindi_question_service.dart';
import '../../services/local_learning_store.dart';
import '../../services/math_question_service.dart';
import '../../services/science_question_service.dart';
import '../../services/social_studies_question_bank.dart';
import 'grammar_curriculum_screen.dart';
import 'mcq_practice_page.dart';

class PracticeCollectionsScreen extends StatefulWidget {
  const PracticeCollectionsScreen({
    super.key,
    required this.title,
    this.record,
    this.subjectFilter,
    this.questionsPerSet = 100,
  });

  final String title;
  final String? record;
  final String? subjectFilter;
  final int questionsPerSet;

  @override
  State<PracticeCollectionsScreen> createState() =>
      _PracticeCollectionsScreenState();
}

class _PracticeCollectionsScreenState extends State<PracticeCollectionsScreen> {
  final _store = LocalLearningStore();
  late Future<int?> _grade = _loadGrade();

  bool get _showClassLabel => widget.subjectFilter != 'Sanskrit Grammar';

  Future<int?> _loadGrade() async {
    final prefs = await SharedPreferences.getInstance();
    final grade = prefs.getInt('selected_class');
    return grade is int && const {8, 9, 10}.contains(grade) ? grade : null;
  }

  Map<String, Iterable<MCQQuestion> Function()> _banks(int grade) => {
    if (grade == 10)
      GrammarCurriculum.sanskrit.title: () sync* {
        for (final (_, questions) in class10SanskritGrammarChapters) {
          for (final question in questions) {
            yield MCQQuestion(
              id: question.id,
              question: question.question,
              options: question.options,
              correctIndex: question.correctIndex,
              explanation: question.explanation,
            );
          }
        }
      },
    if (grade == 10) ...{
      class10EnglishLiteratureSubject: () sync* {
        for (final questions in class10EnglishLiteratureQuestions.values) {
          for (final q in questions) {
            yield MCQQuestion(
              id: q.id,
              question: q.question,
              options: q.options,
              correctIndex: q.correctIndex,
              explanation: '',
            );
          }
        }
      },
      GrammarCurriculum.english.title: () sync* {
        for (final (_, questions) in class10EnglishGrammarChapters) {
          for (final q in questions) {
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
      'Sanskrit (संस्कृत)': () sync* {
        for (final chapter in class10SanskritChapters) {
          for (final q in chapter.questions) {
            yield MCQQuestion(
              id: q.id,
              question: q.question,
              options: q.options,
              correctIndex: q.correctIndex,
              explanation: '',
            );
          }
        }
      },
      for (final (title, hindiTitle) in const [
        ('History', 'इतिहास'),
        ('Geography', 'भूगोल'),
        ('Civics', 'राजनीति विज्ञान'),
        ('Economics', 'अर्थशास्त्र'),
        ('Disaster Management', 'आपदा प्रबंधन'),
      ])
        '$title ($hindiTitle)': () =>
            SocialStudiesQuestionBank.questionsForSubject(hindiTitle),
    },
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
    'Hindi (हिन्दी)': () => _hindiQuestions(grade, grammar: false),
    'Hindi Grammar': () => _hindiQuestions(grade, grammar: true),
  };

  Iterable<MCQQuestion> _hindiQuestions(
    int grade, {
    required bool grammar,
  }) sync* {
    for (final chapter in HindiQuestionService.getChapters(grade)) {
      if ((chapter['section'] == 'व्याकरण') == grammar) {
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
    }
  }

  Future<void> _open(
    int grade,
    String subject,
    String chapter,
    int set,
    List<MCQQuestion> questions,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MCQPracticePage(
          subject: subject,
          chapter: chapter,
          classNumber: grade,
          setNumber: set,
          questions: questions,
          showClassLabel: _showClassLabel && !subject.endsWith(' Grammar'),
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
          if (entry.value().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: VisionCard(
                child: ListTile(
                  leading: const Icon(Icons.library_books_outlined),
                  title: Text(entry.key),
                  subtitle: Text('${widget.questionsPerSet} questions per set'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      _showSubject(grade, entry.key, entry.value().toList()),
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
    if (ids.isEmpty) return const [];
    return [
      for (final entry in banks.entries)
        if (entry.value().where((q) => ids.contains(q.id)).toList()
            case final questions when questions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: VisionCard(
              child: ListTile(
                leading: Icon(_collectionIcon),
                title: Text(entry.key),
                subtitle: Text('${questions.length} questions'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showRevision(
                  grade,
                  entry.key,
                  questions,
                  record == 'mistakes' && mistakeCounts is Map
                      ? mistakeCounts
                      : null,
                ),
              ),
            ),
          ),
    ];
  }

  IconData get _collectionIcon => switch (widget.record) {
    'mistakes' => Icons.replay_circle_filled_outlined,
    'bookmarks' => Icons.bookmark_outline,
    _ => Icons.library_books_outlined,
  };

  void _showRevision(
    int grade,
    String subject,
    List<MCQQuestion> questions,
    Map<dynamic, dynamic>? counts,
  ) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(subject)),
          body: VisionScreenBody(
            children: [
              VisionPremiumBanner(
                title: widget.title,
                description: _showClassLabel
                    ? 'Class $grade · ${questions.length} questions'
                    : '${questions.length} questions',
                icon: _collectionIcon,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () =>
                    _open(grade, subject, widget.title, 1, questions),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Practice all questions'),
              ),
              const SizedBox(height: 16),
              for (final question in questions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: VisionCard(
                    child: ListTile(
                      title: Text(question.question),
                      subtitle: counts == null
                          ? null
                          : Text(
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
    );
  }

  void _showSubject(int grade, String subject, List<MCQQuestion> questions) {
    final setSize = widget.questionsPerSet;
    final practiceName = setSize == 100 ? 'Subject practice' : widget.title;
    final sets = [
      for (var start = 0; start < questions.length; start += setSize)
        questions.skip(start).take(setSize).toList(),
    ];
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(subject)),
          body: VisionScreenBody(
            children: [
              VisionPremiumBanner(
                title: widget.subjectFilter ?? 'Subject Practice Sets',
                description: _showClassLabel
                    ? 'Class $grade · ${sets.length} sets · ${questions.length} MCQs'
                    : '${sets.length} sets · ${questions.length} MCQs',
                icon: Icons.library_books_outlined,
              ),
              const SizedBox(height: 16),
              PracticeSetsGUI(
                classNumber: grade,
                subject: subject,
                chapter: practiceName,
                questionCounts: sets.map((set) => set.length).toList(),
                onSetTap: (set) => _open(
                  grade,
                  subject,
                  practiceName,
                  set,
                  sets[set - 1],
                ),
              ),
            ],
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
            return VisionScreenBody(
              children: [
                VisionPremiumBanner(
                  title: widget.title,
                  description: _showClassLabel
                      ? 'Class $grade · Select a subject'
                      : 'Select a subject',
                  icon: _collectionIcon,
                ),
                const SizedBox(height: 16),
                ...rows,
              ],
            );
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

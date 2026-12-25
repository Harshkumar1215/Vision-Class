import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/vision_feedback.dart';

import '../../services/local_learning_store.dart';

// ============================================================
// MCQ MODEL
// ============================================================

class MCQQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const MCQQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  }) : assert(options.length == 4),
       assert(correctIndex >= 0 && correctIndex < 4);
}

// ============================================================
// LIQUID GLASS COLORS
// ============================================================

class MCQColors {
  static const navy = Color(0xFF00264D);
  static const blue = Color(0xFF0074C8);
  static const gold = Color(0xFFFFCA08);

  static const lightBackground = Color(0xFFE8EFF8);
  static const lightGlass = Color(0xFFF8FBFF);

  static const darkBackground = Color(0xFF071B30);
  static const darkGlass = Color(0xFF142F48);

  static const green = Color(0xFF16A34A);
  static const red = Color(0xFFDC2626);

  static const lightCorrect = Color(0xFFE1F7EC);
  static const darkCorrect = Color(0xFF123C35);

  static const lightWrong = Color(0xFFFFE8EB);
  static const darkWrong = Color(0xFF472B3B);

  static const lightText = Color(0xFF173653);
  static const darkText = Color(0xFFF1F7FF);

  static const lightSecondary = Color(0xFF55718F);
  static const darkSecondary = Color(0xFFA7C3DF);
}

// ============================================================
// MAIN MCQ SCREEN
// ============================================================

class MCQPracticePage extends StatefulWidget {
  final String subject;
  final String chapter;
  final int classNumber;
  final int setNumber;
  final bool showClassLabel;

  final List<MCQQuestion> questions;

  final Map<String, int> initialAnswers;
  final Set<String> initialBookmarks;

  final void Function(MCQQuestion question, int selectedIndex, bool isCorrect)?
  onAnswerSelected;

  final void Function(MCQQuestion question, bool isBookmarked)?
  onBookmarkChanged;

  final void Function(Map<String, int> answers)? onFinish;

  const MCQPracticePage({
    super.key,
    required this.subject,
    required this.chapter,
    required this.classNumber,
    required this.setNumber,
    required this.questions,
    this.showClassLabel = true,
    this.initialAnswers = const {},
    this.initialBookmarks = const {},
    this.onAnswerSelected,
    this.onBookmarkChanged,
    this.onFinish,
  });

  @override
  State<MCQPracticePage> createState() => _MCQPracticePageState();
}

class _MCQPracticePageState extends State<MCQPracticePage> {
  int _currentIndex = 0;

  late Map<String, int> _answers;
  late Set<String> _bookmarks;

  final Set<String> _hintedQuestionIds = {};
  final Map<String, Set<int>> _eliminatedOptionIndices = {};
  final Set<String> _skipped = {};
  final Random _random = Random();
  final ScrollController _scrollController = ScrollController();
  final LocalLearningStore _localStore = LocalLearningStore();
  final DateTime _sessionStartedAt = DateTime.now();
  bool _quizCompleted = false;
  bool _stateRestored = false;

  String get _practiceKey => _localStore.practiceKey(
    subject: widget.subject,
    chapter: widget.chapter,
    setNumber: widget.setNumber,
  );

  bool get _dark => Theme.of(context).brightness == Brightness.dark;

  MCQQuestion? get _question =>
      widget.questions.isNotEmpty &&
          _currentIndex >= 0 &&
          _currentIndex < widget.questions.length
      ? widget.questions[_currentIndex]
      : null;

  int? get _selectedIndex => _question != null ? _answers[_question!.id] : null;

  bool get _answered => _selectedIndex != null;

  bool get _isCorrect =>
      _question != null && _selectedIndex == _question!.correctIndex;

  bool get _isBookmarked =>
      _question != null && _bookmarks.contains(_question!.id);

  bool get _isLast => _currentIndex == widget.questions.length - 1;

  bool get _hintUsed =>
      _question != null && _hintedQuestionIds.contains(_question!.id);

  Set<int> get _eliminatedOptions => _question == null
      ? const {}
      : _eliminatedOptionIndices[_question!.id] ?? const {};

  bool get _canUseHint {
    final question = _question;
    return _stateRestored &&
        !_quizCompleted &&
        !_answered &&
        !_hintUsed &&
        question != null &&
        question.options.length == 4 &&
        question.correctIndex >= 0 &&
        question.correctIndex < question.options.length;
  }

  int get _answeredWithHints => _answers.keys
      .where(_hintedQuestionIds.contains)
      .length;

  int get _answeredWithoutHints =>
      _answers.length - _answeredWithHints;

  Color get _textColor => _dark ? MCQColors.darkText : MCQColors.navy;

  Color get _secondaryColor =>
      _dark ? MCQColors.darkSecondary : MCQColors.lightSecondary;

  Color get _glassColor => _dark ? MCQColors.darkGlass : MCQColors.lightGlass;

  int get _correctCount {
    return widget.questions.where((question) {
      return _answers[question.id] == question.correctIndex;
    }).length;
  }

  int get _wrongCount => _answers.length - _correctCount;

  @override
  void initState() {
    super.initState();

    _answers = {};

    for (final question in widget.questions) {
      final answer = widget.initialAnswers[question.id];

      if (answer != null && answer >= 0 && answer < question.options.length) {
        _answers[question.id] = answer;
      }
    }

    _bookmarks = {
      for (final question in widget.questions)
        if (widget.initialBookmarks.contains(question.id)) question.id,
    };
    unawaited(_restoreLocalState());
  }

  Future<void> _restoreLocalState() async {
    Map<String, dynamic> saved = const {};
    Set<String> bookmarks = const {};
    try {
      saved = await _localStore.loadPractice(widget.classNumber, _practiceKey);
      bookmarks = await _localStore.loadBookmarks(widget.classNumber);
    } catch (_) {
      if (!mounted) return;
      setState(() => _stateRestored = true);
      return;
    }
    if (!mounted) return;
    final savedAnswers = saved['answers'] is Map
        ? Map<String, dynamic>.from(saved['answers'] as Map)
        : <String, dynamic>{};
    final savedEliminated = saved['eliminatedOptionIndices'] is Map
        ? Map<String, dynamic>.from(saved['eliminatedOptionIndices'] as Map)
        : <String, dynamic>{};
    final savedHintedIds = (saved['hintedQuestionIds'] as List? ?? const [])
        .whereType<String>()
        .toSet();
    final restoredEliminated = <String, Set<int>>{};
    for (final question in widget.questions) {
      if (question.options.length != 4 ||
          question.correctIndex < 0 ||
          question.correctIndex >= question.options.length) {
        continue;
      }
      if (!savedHintedIds.contains(question.id)) continue;
      final values = savedEliminated[question.id];
      if (values is! List || values.length != 2) continue;
      final indices = values.whereType<int>().toSet();
      if (indices.length != 2 ||
          indices.any(
            (index) =>
                index < 0 ||
                index >= question.options.length ||
                index == question.correctIndex,
          )) {
        continue;
      }
      restoredEliminated[question.id] = indices;
    }

    setState(() {
      _bookmarks.addAll(bookmarks);
      _eliminatedOptionIndices.addAll(restoredEliminated);
      _hintedQuestionIds.addAll(restoredEliminated.keys);
      if (saved['completed'] == true) {
        _quizCompleted = true;
        _stateRestored = true;
        return;
      }
      for (final question in widget.questions) {
        final answer = savedAnswers[question.id];
        if (answer is int && answer >= 0 && answer < question.options.length) {
          _answers[question.id] = answer;
        }
      }
      _skipped.addAll(
        (saved['skipped'] as List? ?? const []).map((item) => '$item'),
      );
      final resumeIndex = saved['resumeIndex'];
      if (resumeIndex is int &&
          resumeIndex >= 0 &&
          resumeIndex < widget.questions.length) {
        _currentIndex = resumeIndex;
      }
      _stateRestored = true;
    });
  }

  Future<void> _pendingSave = Future<void>.value();
  Future<void> _pendingStatistics = Future<void>.value();

  Future<void> _saveLocalState({bool completed = false}) {
    final answers = Map<String, int>.of(_answers);
    final skipped = Set<String>.of(_skipped);
    final index = _currentIndex;
    final score = _correctCount;
    final hintedQuestionIds = Set<String>.of(_hintedQuestionIds);
    final eliminatedOptionIndices = {
      for (final entry in _eliminatedOptionIndices.entries)
        entry.key: entry.value.toList()..sort(),
    };
    final save = _pendingSave.then(
      (_) => _localStore.savePractice(
        classNumber: widget.classNumber,
        key: _practiceKey,
        answers: answers,
        skipped: skipped,
        resumeIndex: index,
        completed: completed,
        correctCount: score,
        hintedQuestionIds: hintedQuestionIds,
        eliminatedOptionIndices: eliminatedOptionIndices,
      ),
    );
    _pendingSave = save.catchError((Object error) {
      if (mounted) {
        showVisionMessage(
          context,
          const SnackBar(
            content: Text('Practice progress could not be saved.'),
          ),
        );
      }
    });
    return completed ? save : _pendingSave;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // ==========================================================
  // ANSWER SELECTION
  // ==========================================================

  void _selectAnswer(int index) {
    if (_answered || _question == null) return;

    final question = _question!;
    unawaited(_playAnswerFeedback());

    setState(() {
      _answers[question.id] = index;
      _skipped.remove(question.id);
    });

    widget.onAnswerSelected?.call(
      question,
      index,
      index == question.correctIndex,
    );
    unawaited(_saveLocalState());
    _pendingStatistics = _pendingStatistics
        .then((_) async {
          await _localStore.recordAnswer(
            classNumber: widget.classNumber,
            subject: widget.subject,
            chapter: widget.chapter,
            correct: index == question.correctIndex,
          );
          if (index != question.correctIndex) {
            await _localStore.recordMistake(widget.classNumber, question.id);
          }
        })
        .catchError((Object error) {
          if (mounted) {
            showVisionMessage(
              context,
              const SnackBar(
                content: Text('Practice statistics could not be saved.'),
              ),
            );
          }
        });
  }

  Future<void> _playAnswerFeedback() async {
    try {
      final settings = await _localStore.loadSettings();
      if (settings['sound'] == true)
        await SystemSound.play(SystemSoundType.click);
      if (settings['vibration'] == true) await HapticFeedback.selectionClick();
    } catch (_) {
      // Feedback is optional and should never interrupt practice.
    }
  }

  // ==========================================================
  // BOOKMARK
  // ==========================================================

  void _toggleBookmark() {
    if (_question == null) return;
    final question = _question!;

    setState(() {
      if (_bookmarks.contains(question.id)) {
        _bookmarks.remove(question.id);
      } else {
        _bookmarks.add(question.id);
      }
    });

    widget.onBookmarkChanged?.call(question, _bookmarks.contains(question.id));
    unawaited(_localStore.saveBookmarks(widget.classNumber, _bookmarks));
  }

  // ==========================================================
  // QUESTION NAVIGATION
  // ==========================================================

  void _goToQuestion(int index) {
    if (index < 0 || index >= widget.questions.length) {
      return;
    }

    setState(() {
      _currentIndex = index;
    });
    unawaited(_saveLocalState());

    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _nextQuestion() {
    if (_isLast) {
      _showFinishDialog();
      return;
    }

    if (!_answered && _question != null) {
      _skipped.add(_question!.id);
    }

    _goToQuestion(_currentIndex + 1);
  }

  void _previousQuestion() {
    _goToQuestion(_currentIndex - 1);
  }

  void _useHint() {
    final question = _question;
    if (!_canUseHint || question == null) return;

    final incorrectIndices = List.generate(
      question.options.length,
      (index) => index,
    )..remove(question.correctIndex);
    incorrectIndices.shuffle(_random);
    final eliminated = incorrectIndices.take(2).toSet();
    if (eliminated.length != 2) return;

    setState(() {
      _hintedQuestionIds.add(question.id);
      _eliminatedOptionIndices[question.id] = eliminated;
      final selected = _answers[question.id];
      if (selected != null && eliminated.contains(selected)) {
        _answers.remove(question.id);
      }
    });

    unawaited(_playAnswerFeedback());
    unawaited(_saveLocalState());
    final isHindi = Localizations.localeOf(context).languageCode == 'hi';
    showVisionMessage(
      context,
      SnackBar(
        content: Text(
          isHindi
              ? '2 गलत विकल्प हटा दिए गए हैं।'
              : '2 incorrect options eliminated.',
        ),
      ),
    );
  }

  Widget _buildAnswerOption(int index) {
    final question = _question;
    if (question == null) return const SizedBox.shrink();

    final eliminated = _eliminatedOptions.contains(index);
    final correct = _answered && index == question.correctIndex;
    final wrong = _answered && _selectedIndex == index && !correct;
    final disabledBackground = _dark
        ? const Color(0xFF344054)
        : const Color(0xFFE0E4ED);
    final disabledText = _dark
        ? const Color(0xFF98A2B3)
        : const Color(0xFFA1A8B7);
    final disabledLetter = _dark
        ? const Color(0xFF475467)
        : const Color(0xFFC7CDDA);
    final optionKey = eliminated
        ? 'eliminated-option-${question.id}-$index'
        : 'answer-option-${question.id}-$index';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        key: ValueKey(optionKey),
        button: true,
        enabled: !_answered && !eliminated,
        selected: _selectedIndex == index,
        child: AnimatedOpacity(
          opacity: eliminated ? 0.62 : 1,
          duration: const Duration(milliseconds: 300),
          child: Card(
            color: eliminated
                ? disabledBackground
                : correct
                ? (_dark ? MCQColors.darkCorrect : MCQColors.lightCorrect)
                : wrong
                ? (_dark ? MCQColors.darkWrong : MCQColors.lightWrong)
                : null,
            child: ListTile(
              minTileHeight: 64,
              onTap: _answered || eliminated
                  ? null
                  : () => _selectAnswer(index),
              leading: CircleAvatar(
                backgroundColor: eliminated ? disabledLetter : null,
                foregroundColor: eliminated ? disabledText : null,
                child: Text(String.fromCharCode(65 + index)),
              ),
              title: Text(
                question.options[index],
                style: eliminated ? TextStyle(color: disabledText) : null,
              ),
              trailing: eliminated
                  ? Icon(Icons.cancel_outlined, color: disabledText)
                  : correct
                  ? const Icon(Icons.check_circle, color: MCQColors.green)
                  : wrong
                  ? const Icon(Icons.cancel, color: MCQColors.red)
                  : const Icon(Icons.radio_button_unchecked),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // MAIN BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty || _question == null) {
      return Scaffold(
        backgroundColor: MCQColors.lightBackground,
        appBar: AppBar(
          title: Text(widget.chapter),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.construction_rounded,
                size: 64,
                color: MCQColors.navy.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              const Text(
                'Questions Coming Soon!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: MCQColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Practice sets for this chapter are currently being added.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Go Back'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MCQColors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _dark
          ? MCQColors.darkBackground
          : MCQColors.lightBackground,
      appBar: AppBar(
        leading: IconButton(
          onPressed: _showExitDialog,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.subject, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (widget.showClassLabel)
              Text(
                'Class ${widget.classNumber} · Set ${widget.setNumber}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Question palette',
            onPressed: _showQuestionPalette,
            icon: const Icon(Icons.grid_view_rounded),
          ),
        ],
      ),
      body: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Text(
                'Question ${_currentIndex + 1} of ${widget.questions.length}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text('${_answers.length} attempted'),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (_currentIndex + 1) / widget.questions.length,
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'QUESTION',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: _toggleBookmark,
                        icon: Icon(
                          _isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _question!.question,
                    style: const TextStyle(
                      fontSize: 19,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(
            _question!.options.length,
            _buildAnswerOption,
          ),
          if (_answered) ...[
            const SizedBox(height: 6),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Explanation\n${_question!.explanation}',
                  style: const TextStyle(height: 1.45),
                ),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _FiftyFiftyHintButton(
                isHindi: Localizations.localeOf(context).languageCode == 'hi',
                used: _hintUsed,
                enabled: _canUseHint,
                onPressed: _useHint,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _currentIndex == 0 ? null : _previousQuestion,
                      icon: const Icon(Icons.chevron_left),
                      label: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _nextQuestion,
                      icon: Icon(
                        _isLast ? Icons.flag_outlined : Icons.chevron_right,
                      ),
                      label: Text(_isLast ? 'Finish' : 'Next'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // HEADER
  // ==========================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      child: Row(
        children: [
          _glassIconButton(
            icon: Icons.arrow_back_rounded,
            onTap: _showExitDialog,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _textColor,
                  ),
                ),

                const SizedBox(height: 3),

                if (widget.showClassLabel)
                  Text(
                    'Class ${widget.classNumber}'
                    ' • Practice Set '
                    '${widget.setNumber.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 11, color: _secondaryColor),
                  ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          _glassIconButton(
            icon: Icons.grid_view_rounded,
            onTap: _showQuestionPalette,
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // PROGRESS CARD
  // ==========================================================

  Widget _buildProgressCard() {
    final progress = _answers.length / widget.questions.length;

    return LiquidGlassContainer(
      dark: _dark,
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                (_currentIndex + 1).toString().padLeft(2, '0'),
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: _textColor,
                ),
              ),

              const SizedBox(width: 4),

              Text(
                '/ ${widget.questions.length}',
                style: TextStyle(fontSize: 14, color: _secondaryColor),
              ),

              const Spacer(),

              Text(
                '${_answers.length} Attempted',
                style: TextStyle(
                  fontSize: 12,
                  color: _secondaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: _dark
                  ? const Color(0xFF29455E)
                  : const Color(0xFFDDE8F4),
              valueColor: const AlwaysStoppedAnimation<Color>(MCQColors.blue),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // QUESTION CARD
  // ==========================================================

  Widget _buildQuestionCard() {
    return LiquidGlassContainer(
      dark: _dark,
      radius: 20,
      padding: const EdgeInsets.all(16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'QUESTION '
                '${(_currentIndex + 1).toString().padLeft(2, '0')}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  color: _secondaryColor,
                ),
              ),

              const Spacer(),

              IconButton(
                tooltip: _isBookmarked
                    ? 'Remove bookmark'
                    : 'Bookmark question',
                onPressed: _toggleBookmark,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  _isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: _isBookmarked ? MCQColors.blue : _secondaryColor,
                  size: 23,
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          Text(
            _question!.question,
            style: TextStyle(
              fontSize: 20,
              height: 1.55,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // OPTION CARD
  // ==========================================================

  Widget _buildOption(int index) {
    if (_question == null) return const SizedBox.shrink();

    final bool correctOption = _answered && index == _question!.correctIndex;

    final bool wrongOption =
        _answered &&
        _selectedIndex == index &&
        index != _question!.correctIndex;

    Color backgroundColor = _glassColor;

    Color borderColor = _dark ? const Color(0xFF34536F) : Colors.white;

    Color iconColor = _dark ? const Color(0xFF6484A3) : const Color(0xFFA4BAD1);

    IconData icon = Icons.radio_button_unchecked;

    if (correctOption) {
      backgroundColor = _dark ? MCQColors.darkCorrect : MCQColors.lightCorrect;

      borderColor = const Color(0xFF39B980);
      iconColor = MCQColors.green;
      icon = Icons.check_circle_rounded;
    }

    if (wrongOption) {
      backgroundColor = _dark ? MCQColors.darkWrong : MCQColors.lightWrong;

      borderColor = const Color(0xFFE46C79);
      iconColor = MCQColors.red;
      icon = Icons.cancel_rounded;
    }

    return Semantics(
      button: true,
      enabled: !_answered,
      selected: _selectedIndex == index,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        constraints: const BoxConstraints(minHeight: 64),

        decoration: BoxDecoration(
          color: backgroundColor.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: correctOption || wrongOption ? 1.4 : 1,
          ),

          boxShadow: [
            BoxShadow(
              color: _dark
                  ? Colors.black.withValues(alpha: 0.08)
                  : MCQColors.navy.withValues(alpha: 0.035),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),

        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),

          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _answered ? null : () => _selectAnswer(index),

            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  _buildOptionLetter(index, correctOption, wrongOption),

                  const SizedBox(width: 13),

                  Expanded(
                    child: Text(
                      _question!.options[index],
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        color: _dark ? MCQColors.darkText : MCQColors.lightText,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  Icon(icon, size: 23, color: iconColor),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // 3D GLASS OPTION LETTER
  // ==========================================================

  Widget _buildOptionLetter(int index, bool correct, bool wrong) {
    List<Color> colors;

    if (correct) {
      colors = const [Color(0xFF8CE6BA), Color(0xFF27AA70)];
    } else if (wrong) {
      colors = const [Color(0xFFFFB0B9), Color(0xFFD95368)];
    } else {
      colors = _dark
          ? const [Color(0xFF345D82), Color(0xFF1B3853)]
          : const [Color(0xFFFFFFFF), Color(0xFFB9D3F0)];
    }

    return Container(
      width: 40,
      height: 40,

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),

        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),

        border: Border.all(color: Colors.white.withValues(alpha: 0.55)),

        boxShadow: [
          BoxShadow(
            color: colors.last.withValues(alpha: 0.20),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),

      child: Stack(
        children: [
          Positioned(
            top: 3,
            left: 3,
            right: 3,
            child: Container(
              height: 14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),
          ),

          Center(
            child: Text(
              String.fromCharCode(65 + index),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: correct || wrong || _dark
                    ? Colors.white
                    : MCQColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // ANSWER & EXPLANATION
  // ==========================================================

  Widget _buildExplanation() {
    if (_question == null) return const SizedBox.shrink();

    final correctIndex = _question!.correctIndex;

    return LiquidGlassContainer(
      key: ValueKey('explanation_${_question!.id}'),
      dark: _dark,
      radius: 18,
      padding: const EdgeInsets.all(15),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: _isCorrect ? MCQColors.green : MCQColors.red,
                size: 23,
              ),

              const SizedBox(width: 8),

              Text(
                _isCorrect ? 'सही उत्तर' : 'गलत उत्तर',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _isCorrect ? MCQColors.green : MCQColors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            'सही उत्तर: '
            '${String.fromCharCode(65 + correctIndex)}. '
            '${_question!.options[correctIndex]}',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w600,
              color: _dark ? const Color(0xFF86EFAC) : const Color(0xFF15803D),
            ),
          ),

          Divider(height: 25, color: _secondaryColor.withValues(alpha: 0.2)),

          Row(
            children: [
              Icon(Icons.menu_book_rounded, size: 19, color: _textColor),

              const SizedBox(width: 8),

              Text(
                'व्याख्या',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _textColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            _question!.explanation,
            style: TextStyle(fontSize: 15, height: 1.65, color: _textColor),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // FIXED BOTTOM NAVIGATION
  // ==========================================================

  Widget _buildBottomNavigation() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: LiquidGlassContainer(
        dark: _dark,
        radius: 22,
        padding: const EdgeInsets.all(8),

        child: Row(
          children: [
            SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: _currentIndex == 0 ? null : _previousQuestion,

                style: OutlinedButton.styleFrom(
                  foregroundColor: _textColor,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  side: BorderSide(
                    color: _secondaryColor.withValues(alpha: 0.25),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),

                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.chevron_left_rounded, size: 20),
                    SizedBox(width: 2),
                    Text('Previous', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 8),

            Expanded(
              child: SizedBox(
                height: 50,

                child: ElevatedButton(
                  onPressed: _nextQuestion,

                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: _dark
                        ? const Color(0xFF245A89)
                        : MCQColors.navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          _isLast
                              ? 'Finish Practice'
                              : _answered
                              ? 'Next Question'
                              : 'Skip Question',

                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      const SizedBox(width: 6),

                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: MCQColors.gold,
                        size: 19,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // GLASS ICON BUTTON
  // ==========================================================

  Widget _glassIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return LiquidGlassContainer(
      dark: _dark,
      radius: 14,
      padding: EdgeInsets.zero,
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 22, color: _textColor),
      ),
    );
  }

  // ==========================================================
  // QUESTION PALETTE
  // ==========================================================

  void _showQuestionPalette() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,

      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetContext).size.height * 0.8,
            ),

            decoration: BoxDecoration(
              color: _dark
                  ? MCQColors.darkBackground
                  : MCQColors.lightBackground,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
              ),
            ),

            padding: const EdgeInsets.all(18),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _secondaryColor.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    Text(
                      'All Questions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: _textColor,
                      ),
                    ),

                    const Spacer(),

                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: Icon(Icons.close_rounded, color: _textColor),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    _buildStat('Correct', _correctCount, MCQColors.green),

                    const SizedBox(width: 8),

                    _buildStat('Wrong', _wrongCount, MCQColors.red),

                    const SizedBox(width: 8),

                    _buildStat(
                      'Remaining',
                      widget.questions.length - _answers.length,
                      MCQColors.blue,
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Flexible(
                  child: GridView.builder(
                    shrinkWrap: true,
                    itemCount: widget.questions.length,

                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 65,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 1,
                        ),

                    itemBuilder: (context, index) {
                      final question = widget.questions[index];

                      final selected = _answers[question.id];

                      final current = index == _currentIndex;

                      Color background = _glassColor;
                      Color foreground = _textColor;

                      Color border = _secondaryColor.withValues(alpha: 0.15);

                      if (selected != null) {
                        final correct = selected == question.correctIndex;

                        background = correct
                            ? (_dark
                                  ? MCQColors.darkCorrect
                                  : MCQColors.lightCorrect)
                            : (_dark
                                  ? MCQColors.darkWrong
                                  : MCQColors.lightWrong);

                        foreground = correct ? MCQColors.green : MCQColors.red;

                        border = foreground.withValues(alpha: 0.5);
                      } else if (_skipped.contains(question.id)) {
                        background = _dark
                            ? const Color(0xFF453B20)
                            : const Color(0xFFFFF3CD);

                        foreground = _dark
                            ? MCQColors.gold
                            : const Color(0xFF926500);
                      }

                      if (current) {
                        border = MCQColors.blue;
                      }

                      return Material(
                        color: background,
                        borderRadius: BorderRadius.circular(12),

                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),

                          onTap: () {
                            Navigator.pop(sheetContext);
                            _goToQuestion(index);
                          },

                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: border,
                                width: current ? 2 : 1,
                              ),
                            ),

                            child: Stack(
                              children: [
                                Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: foreground,
                                    ),
                                  ),
                                ),

                                if (_bookmarks.contains(question.id))
                                  const Positioned(
                                    top: 3,
                                    right: 3,
                                    child: Icon(
                                      Icons.bookmark_rounded,
                                      size: 12,
                                      color: MCQColors.blue,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                Wrap(
                  spacing: 14,
                  runSpacing: 10,
                  children: [
                    _legend(MCQColors.green, 'Correct'),
                    _legend(MCQColors.red, 'Wrong'),
                    _legend(MCQColors.gold, 'Skipped'),
                    _legend(MCQColors.blue, 'Current'),
                    _legend(Colors.grey, 'Not attempted'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStat(String label, int value, Color color) {
    return Expanded(
      child: LiquidGlassContainer(
        dark: _dark,
        radius: 13,
        padding: const EdgeInsets.all(10),

        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),

            const SizedBox(height: 4),

            Text(label, style: TextStyle(fontSize: 11, color: _secondaryColor)),
          ],
        ),
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),

        const SizedBox(width: 5),

        Text(label, style: TextStyle(fontSize: 11, color: _secondaryColor)),
      ],
    );
  }

  // ==========================================================
  // FINISH PRACTICE DIALOG
  // ==========================================================

  Future<void> _showFinishDialog() async {
    final finish = await showVisionDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _glassColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: Text('Finish Practice?', style: TextStyle(color: _textColor)),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _summaryRow(
                'Total Questions',
                widget.questions.length,
                _textColor,
              ),

              _summaryRow('Attempted', _answers.length, MCQColors.blue),

              _summaryRow('Correct', _correctCount, MCQColors.green),

              _summaryRow('Incorrect', _wrongCount, MCQColors.red),

              _summaryRow(
                'Not Attempted',
                widget.questions.length - _answers.length,
                _secondaryColor,
              ),
              if (_hintedQuestionIds.isNotEmpty) ...[
                _summaryRow(
                  'Hints Used',
                  _hintedQuestionIds.length,
                  MCQColors.blue,
                ),
                _summaryRow(
                  'Answered with hints',
                  _answeredWithHints,
                  MCQColors.blue,
                ),
                _summaryRow(
                  'Answered without hints',
                  _answeredWithoutHints,
                  _secondaryColor,
                ),
              ],
            ],
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Continue'),
            ),

            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),

              style: ElevatedButton.styleFrom(
                backgroundColor: MCQColors.navy,
                foregroundColor: Colors.white,
              ),

              child: const Text('Finish'),
            ),
          ],
        );
      },
    );

    if (!mounted || finish != true) return;

    final result = Map<String, int>.unmodifiable(_answers);

    try {
      await _saveLocalState(completed: true);
    } catch (_) {
      return;
    }
    if (!mounted) return;
    setState(() => _quizCompleted = true);
    await _localStore.appendHistory(widget.classNumber, {
      'subject': widget.subject,
      'chapter': widget.chapter,
      'setNumber': widget.setNumber,
      'attempted': _answers.length,
      'correct': _correctCount,
      'incorrect': _wrongCount,
      'total': widget.questions.length,
      'completedAt': DateTime.now().toUtc().toIso8601String(),
      'studySeconds': DateTime.now().difference(_sessionStartedAt).inSeconds,
      if (_hintedQuestionIds.isNotEmpty) ...{
        'hintsUsed': _hintedQuestionIds.length,
        'questionsAnsweredWithHints': _answeredWithHints,
        'questionsAnsweredWithoutHints': _answeredWithoutHints,
      },
    });

    if (!mounted) return;

    if (widget.onFinish != null) {
      widget.onFinish!(result);
    } else {
      Navigator.maybePop(context, result);
    }
  }

  Widget _summaryRow(String label, int value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),

      child: Row(
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: _textColor)),

          const Spacer(),

          Text(
            '$value',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // EXIT DIALOG
  // ==========================================================

  Future<void> _showExitDialog() async {
    final exit = await showVisionDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _glassColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          title: const Text('Exit Practice?'),

          content: Text(
            '${_answers.length} of '
            '${widget.questions.length} questions attempted.',
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Continue'),
            ),

            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Exit'),
            ),
          ],
        );
      },
    );

    if (!mounted || exit != true) return;

    Navigator.maybePop(context, Map<String, int>.unmodifiable(_answers));
  }
}

class _FiftyFiftyHintButton extends StatefulWidget {
  const _FiftyFiftyHintButton({
    required this.isHindi,
    required this.used,
    required this.enabled,
    required this.onPressed,
  });

  final bool isHindi;
  final bool used;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  State<_FiftyFiftyHintButton> createState() => _FiftyFiftyHintButtonState();
}

class _FiftyFiftyHintButtonState extends State<_FiftyFiftyHintButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final usedOrDisabled = widget.used || !widget.enabled;
    final background = usedOrDisabled
        ? isDark
              ? const Color(0xFF344054)
              : const Color(0xFFE0E4ED)
        : isDark
        ? const Color(0xFF3A311A)
        : const Color(0xFFFFF3D1);
    final border = usedOrDisabled
        ? isDark
              ? const Color(0xFF475467)
              : const Color(0xFFC7CDDA)
        : isDark
        ? const Color(0xFF8A6A22)
        : const Color(0xFFE9BF55);
    final foreground = usedOrDisabled
        ? isDark
              ? const Color(0xFF98A2B3)
              : const Color(0xFF64748B)
        : isDark
        ? const Color(0xFFF6D878)
        : const Color(0xFF92630C);
    final label = widget.used
        ? widget.isHindi
              ? 'संकेत इस्तेमाल किया गया।'
              : 'Hint Used'
        : widget.isHindi
        ? 'संकेत (50:50)'
        : '50:50 Hint';
    final icon = widget.used
        ? Icons.check_circle_rounded
        : Icons.lightbulb_outline_rounded;

    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: label,
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1,
        duration: const Duration(milliseconds: 160),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 48,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
            boxShadow: widget.enabled
                ? [
                    BoxShadow(
                      color: MCQColors.gold.withValues(alpha: 0.18),
                      blurRadius: 9,
                      spreadRadius: 1,
                    ),
                  ]
                : const [],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              key: const ValueKey('fifty-fifty-hint'),
              onTap: widget.enabled ? widget.onPressed : null,
              onHighlightChanged: (pressed) {
                if (widget.enabled) setState(() => _pressed = pressed);
              },
              borderRadius: BorderRadius.circular(14),
              splashColor: foreground.withValues(alpha: 0.12),
              highlightColor: foreground.withValues(alpha: 0.06),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) =>
                        RotationTransition(
                          turns: Tween<double>(
                            begin: -0.06,
                            end: 0,
                          ).animate(animation),
                          child: ScaleTransition(
                            scale: animation,
                            child: child,
                          ),
                        ),
                    child: Icon(
                      icon,
                      key: ValueKey(widget.used),
                      size: 20,
                      color: foreground,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// REUSABLE LIQUID GLASS CONTAINER
// ============================================================

class LiquidGlassContainer extends StatelessWidget {
  final Widget child;
  final bool dark;
  final double radius;
  final EdgeInsetsGeometry padding;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    required this.dark,
    this.radius = 18,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),

        boxShadow: [
          BoxShadow(
            color: dark
                ? Colors.black.withValues(alpha: 0.10)
                : const Color(0xFF7899BE).withValues(alpha: 0.09),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? [
                      const Color(0xFF1C3953).withValues(alpha: 0.96),
                      const Color(0xFF142F48).withValues(alpha: 0.92),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.98),
                      const Color(0xFFF0F6FF).withValues(alpha: 0.94),
                    ],
            ),
            border: Border.all(
              width: 1,
              color: dark
                  ? const Color(0xFF34536F)
                  : Colors.white.withValues(alpha: 0.95),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

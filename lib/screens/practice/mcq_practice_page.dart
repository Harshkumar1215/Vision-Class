import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/vision_colors.dart';
import '../../design_system/vision_feedback.dart';

import '../../services/local_learning_store.dart';
import '../../services/result_interstitial_ad_manager.dart';
import '../../services/rewarded_hint_ad_manager.dart';
import '../../widgets/settings_ad_placements.dart';
import 'quiz_result_screens.dart';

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
  });
}

// ============================================================
// LIQUID GLASS COLORS
// ============================================================

class MCQColors {
  static const navy = VisionColors.primaryText;
  static const blue = VisionColors.oceanBlue;
  static const gold = VisionColors.warmGold;

  static const lightBackground = VisionColors.appBackground;
  static const lightGlass = VisionColors.cardBackground;

  static const darkBackground = VisionColors.darkBackground;
  static const darkGlass = VisionColors.darkCard;

  static const green = VisionColors.success;
  static const red = VisionColors.error;

  static const lightCorrect = VisionColors.softMint;
  static const darkCorrect = VisionColors.darkSelectedOption;

  static const lightWrong = VisionColors.softError;
  static const darkWrong = VisionColors.darkErrorSurface;

  static const lightText = VisionColors.primaryText;
  static const darkText = VisionColors.darkPrimaryText;

  static const lightSecondary = VisionColors.secondaryText;
  static const darkSecondary = VisionColors.darkSecondaryText;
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
  final LocalLearningStore? localStore;
  final RewardedHintAdGateway? rewardedHintAdGateway;
  final ResultInterstitialAdGateway? resultInterstitialAdGateway;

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
    this.localStore,
    this.rewardedHintAdGateway,
    this.resultInterstitialAdGateway,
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
  final Set<String> _rewardEarnedQuestionIds = {};
  final Map<String, Set<int>> _eliminatedOptionIndices = {};
  final Set<String> _skipped = {};
  final Random _random = Random();
  final ScrollController _scrollController = ScrollController();
  late final LocalLearningStore _localStore;
  late final RewardedHintAdGateway _rewardedHintAds;
  late final ResultInterstitialAdGateway _resultInterstitialAds;
  DateTime _sessionStartedAt = DateTime.now();
  late String _quizSessionId;
  late final Future<void> _restoreFuture;
  bool _quizCompleted = false;
  bool _didNavigateQuestion = false;
  bool _submissionPending = false;
  bool _hintAdRequestActive = false;
  bool _hintJustUnlocked = false;
  int _hintAdRequestGeneration = 0;
  Timer? _hintGlowTimer;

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
    return !_quizCompleted &&
        !_hintUsed &&
        question != null &&
        question.options.length == 4 &&
        question.correctIndex >= 0 &&
        question.correctIndex < question.options.length;
  }

  Color get _textColor => _dark ? MCQColors.darkText : MCQColors.navy;

  Color get _secondaryColor =>
      _dark ? MCQColors.darkSecondary : MCQColors.lightSecondary;

  Color get _glassColor => _dark ? MCQColors.darkGlass : MCQColors.lightGlass;

  int get _correctCount {
    return widget.questions.where((question) {
      return _answers[question.id] == question.correctIndex;
    }).length;
  }

  @override
  void initState() {
    super.initState();

    _localStore = widget.localStore ?? LocalLearningStore();
    _rewardedHintAds =
        widget.rewardedHintAdGateway ?? RewardedHintAdManager.instance;
    _resultInterstitialAds =
        widget.resultInterstitialAdGateway ??
        ResultInterstitialAdManager.instance;
    _quizSessionId = '$_practiceKey|${DateTime.now().microsecondsSinceEpoch}';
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
    _restoreFuture = _restoreLocalState();
    unawaited(_preloadHintAd());
  }

  Future<void> _preloadHintAd() async {
    try {
      await _rewardedHintAds.preload();
    } catch (error) {
      debugPrint('Could not preload the rewarded Hint ad: $error');
    }
  }

  Future<void> _restoreLocalState() async {
    Map<String, dynamic> saved = const {};
    Set<String> bookmarks = const {};
    try {
      saved = await _localStore.loadPractice(widget.classNumber, _practiceKey);
      bookmarks = await _localStore.loadBookmarks(widget.classNumber);
    } catch (error) {
      debugPrint('Failed to restore practice progress: $error');
      if (mounted) {
        final isHindi = Localizations.localeOf(context).languageCode == 'hi';
        showVisionMessage(
          context,
          SnackBar(
            content: Text(
              isHindi
                  ? 'पिछली प्रगति वापस नहीं लाई जा सकी। आप टेस्ट जारी रख सकते हैं।'
                  : 'Saved progress could not be restored. You can continue the test.',
            ),
          ),
        );
      }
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
    final savedRewardEarnedIds =
        (saved['rewardEarnedQuestionIds'] as List? ?? const [])
            .whereType<String>()
            .toSet();
    final savedStartedAt = saved['startedAt'];
    final restoredStartedAt = savedStartedAt is String
        ? DateTime.tryParse(savedStartedAt)
        : null;
    final restoredSessionId = saved['quizSessionId'];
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
      if (restoredStartedAt != null) {
        _sessionStartedAt = restoredStartedAt;
      }
      if (saved['completed'] == true) {
        return;
      }
      if (restoredSessionId is String && restoredSessionId.isNotEmpty) {
        _quizSessionId = restoredSessionId;
      }
      for (final entry in restoredEliminated.entries) {
        if (_eliminatedOptionIndices.containsKey(entry.key)) continue;
        _eliminatedOptionIndices[entry.key] = entry.value;
        _hintedQuestionIds.add(entry.key);
        _rewardEarnedQuestionIds.add(entry.key);
      }
      _rewardEarnedQuestionIds.addAll(
        savedRewardEarnedIds.where(_hintedQuestionIds.contains),
      );
      for (final question in widget.questions) {
        final answer = savedAnswers[question.id];
        if (!_answers.containsKey(question.id) &&
            answer is int &&
            answer >= 0 &&
            answer < question.options.length) {
          _answers[question.id] = answer;
        }
      }
      for (final entry in _eliminatedOptionIndices.entries) {
        if (entry.value.contains(_answers[entry.key])) {
          _answers.remove(entry.key);
        }
      }
      _skipped.addAll(
        (saved['skipped'] as List? ?? const []).map((item) => '$item'),
      );
      final resumeIndex = saved['resumeIndex'];
      if (resumeIndex is int &&
          !_didNavigateQuestion &&
          resumeIndex >= 0 &&
          resumeIndex < widget.questions.length) {
        _currentIndex = resumeIndex;
      }
    });
  }

  Future<void> _pendingSave = Future<void>.value();

  Future<void> _saveLocalState({
    bool completed = false,
    Map<String, dynamic>? submission,
  }) {
    final save = _pendingSave.then((_) async {
      await _restoreFuture;
      final answers = Map<String, int>.of(_answers);
      final skipped = Set<String>.of(_skipped);
      final hintedQuestionIds = Set<String>.of(_hintedQuestionIds);
      final rewardEarnedQuestionIds = Set<String>.of(_rewardEarnedQuestionIds);
      final eliminatedOptionIndices = {
        for (final entry in _eliminatedOptionIndices.entries)
          entry.key: entry.value.toList()..sort(),
      };
      await _localStore.savePractice(
        classNumber: widget.classNumber,
        key: _practiceKey,
        answers: answers,
        skipped: skipped,
        resumeIndex: _currentIndex,
        completed: completed,
        correctCount: _correctCount,
        quizSessionId: _quizSessionId,
        hintedQuestionIds: hintedQuestionIds,
        rewardEarnedQuestionIds: rewardEarnedQuestionIds,
        eliminatedOptionIndices: eliminatedOptionIndices,
        submission: submission,
        startedAt: _sessionStartedAt,
      );
    });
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
    _hintAdRequestGeneration++;
    _hintGlowTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  // ==========================================================
  // ANSWER SELECTION
  // ==========================================================

  void _selectAnswer(int index) {
    if (_quizCompleted ||
        _question == null ||
        _eliminatedOptions.contains(index)) {
      return;
    }

    final question = _question!;
    if (_answers[question.id] == index) return;

    setState(() {
      _answers[question.id] = index;
      _skipped.remove(question.id);
    });
    unawaited(_saveLocalState());
  }

  // ==========================================================
  // BOOKMARK
  // ==========================================================

  void _toggleBookmark() {
    if (_quizCompleted || _question == null) return;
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
    if (_quizCompleted || index < 0 || index >= widget.questions.length) {
      return;
    }

    _cancelHintAdRequest();
    setState(() {
      _currentIndex = index;
      _didNavigateQuestion = true;
    });
    unawaited(_saveLocalState());

    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _nextQuestion() {
    if (_quizCompleted || _submissionPending) return;
    if (_question != null && !_answers.containsKey(_question!.id)) {
      _skipped.add(_question!.id);
    }
    if (_isLast) {
      _showFinishDialog();
      return;
    }

    _goToQuestion(_currentIndex + 1);
  }

  void _previousQuestion() {
    _goToQuestion(_currentIndex - 1);
  }

  Future<void> _requestHint() async {
    if (!_canUseHint ||
        !_rewardedHintAds.isConfigured ||
        _hintAdRequestActive) {
      return;
    }
    await _restoreFuture;
    if (!mounted ||
        !_canUseHint ||
        !_rewardedHintAds.isConfigured ||
        _hintAdRequestActive) {
      return;
    }

    final question = _question;
    if (question == null) return;
    final requestGeneration = ++_hintAdRequestGeneration;
    final sessionId = _quizSessionId;
    setState(() => _hintAdRequestActive = true);

    RewardedHintAdOutcome outcome;
    try {
      outcome = await _rewardedHintAds.showRewardedAd(
        quizSessionId: sessionId,
        questionId: question.id,
        isRequestActive: () =>
            mounted &&
            _hintAdRequestActive &&
            requestGeneration == _hintAdRequestGeneration &&
            !_quizCompleted &&
            _quizSessionId == sessionId &&
            _question?.id == question.id,
      );
    } catch (error) {
      debugPrint('Rewarded Hint request failed: $error');
      outcome = RewardedHintAdOutcome.failed;
    }

    if (!mounted || requestGeneration != _hintAdRequestGeneration) return;
    setState(() => _hintAdRequestActive = false);

    if (_quizCompleted ||
        _quizSessionId != sessionId ||
        _question?.id != question.id) {
      return;
    }

    if (outcome == RewardedHintAdOutcome.rewarded) {
      _applyHintReward(question, sessionId);
    } else if (outcome == RewardedHintAdOutcome.closedWithoutReward) {
      _showHintMessage(
        'Complete the ad to unlock your 50:50 Hint.',
        '50:50 संकेत पाने के लिए विज्ञापन पूरा देखें।',
      );
    } else if (outcome == RewardedHintAdOutcome.unavailable ||
        outcome == RewardedHintAdOutcome.failed) {
      _showHintMessage(
        'Ad unavailable. Please try again later.',
        'विज्ञापन उपलब्ध नहीं है। कृपया बाद में पुनः प्रयास करें।',
      );
    }
  }

  void _cancelHintAdRequest() {
    if (!_hintAdRequestActive) return;
    _hintAdRequestGeneration++;
    setState(() => _hintAdRequestActive = false);
  }

  void _showHintMessage(String english, String hindi) {
    final isHindi = Localizations.localeOf(context).languageCode == 'hi';
    showVisionMessage(
      context,
      SnackBar(content: Text(isHindi ? hindi : english)),
    );
  }

  void _applyHintReward(MCQQuestion question, String sessionId) {
    if (!_canUseHint ||
        _question?.id != question.id ||
        _quizSessionId != sessionId) {
      return;
    }
    final incorrectIndices = List.generate(
      question.options.length,
      (index) => index,
    )..remove(question.correctIndex);
    incorrectIndices.shuffle(_random);
    final eliminated = incorrectIndices.take(2).toSet();
    if (eliminated.length != 2) return;

    setState(() {
      _hintedQuestionIds.add(question.id);
      _rewardEarnedQuestionIds.add(question.id);
      _eliminatedOptionIndices[question.id] = eliminated;
      _hintJustUnlocked = true;
      final selected = _answers[question.id];
      if (selected != null && eliminated.contains(selected)) {
        _answers.remove(question.id);
      }
    });
    _hintGlowTimer?.cancel();
    _hintGlowTimer = Timer(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _hintJustUnlocked = false);
    });

    unawaited(_playHintFeedback());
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

  Future<void> _playHintFeedback() async {
    try {
      final settings = await _localStore.loadSettings();
      if (settings['vibration'] == true) {
        await HapticFeedback.selectionClick();
      }
    } catch (_) {
      // Haptics are optional and must not interrupt practice.
    }
  }

  Widget _buildAnswerOption(int index) {
    final question = _question;
    if (question == null) return const SizedBox.shrink();

    final eliminated = _eliminatedOptions.contains(index);
    final selected = _selectedIndex == index;
    final disabledBackground = _dark
        ? VisionColors.darkSecondarySurface
        : VisionColors.secondarySurface;
    final disabledText = _dark
        ? VisionColors.darkSecondaryText
        : VisionColors.secondaryText;
    final disabledLetter = _dark
        ? VisionColors.darkBorder
        : VisionColors.cardBorder;
    final optionKey = eliminated
        ? 'eliminated-option-${question.id}-$index'
        : selected
        ? 'selected-option-${question.id}-$index'
        : 'answer-option-${question.id}-$index';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        key: ValueKey(optionKey),
        button: true,
        enabled: !_quizCompleted && !eliminated,
        selected: selected,
        child: AnimatedOpacity(
          opacity: eliminated ? 0.62 : 1,
          duration: const Duration(milliseconds: 300),
          child: Card(
            color: eliminated
                ? disabledBackground
                : selected
                ? _dark
                      ? VisionColors.darkSelectedOption
                      : VisionColors.selectedOption
                : null,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: eliminated
                    ? disabledLetter
                    : selected
                    ? VisionColors.oceanBlue
                    : Colors.transparent,
              ),
            ),
            child: ListTile(
              minTileHeight: 64,
              selected: selected,
              onTap: _quizCompleted || eliminated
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
                  : selected
                  ? const Icon(
                      Icons.radio_button_checked,
                      color: VisionColors.oceanBlue,
                    )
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
                      fontSize: 18,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(_question!.options.length, _buildAnswerOption),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InlineBannerAd(
                key: const ValueKey('mcq-hint-banner'),
                adUnitId: AdMobConfiguration.activeMcqHintBannerAdUnitId,
                margin: const EdgeInsets.only(bottom: 8),
              ),
              _FiftyFiftyHintButton(
                isHindi: Localizations.localeOf(context).languageCode == 'hi',
                used: _hintUsed,
                enabled: _canUseHint && _rewardedHintAds.isConfigured,
                configured: _rewardedHintAds.isConfigured,
                loading: _hintAdRequestActive,
                glowing: _hintJustUnlocked,
                onPressed: _requestHint,
                onCancel: _cancelHintAdRequest,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _quizCompleted || _currentIndex == 0
                          ? null
                          : _previousQuestion,
                      icon: const Icon(Icons.chevron_left),
                      label: const Text('Previous'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _nextQuestion,
                      icon: Icon(
                        _isLast ? Icons.upload_rounded : Icons.chevron_right,
                      ),
                      label: Text(
                        _isLast
                            ? Localizations.localeOf(context).languageCode ==
                                      'hi'
                                  ? 'टेस्ट जमा करें'
                                  : 'Submit Test'
                            : 'Next',
                      ),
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
                  ? VisionColors.darkSecondarySurface
                  : VisionColors.secondarySurface,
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
              fontSize: 18,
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
    return _buildAnswerOption(index);
  }

  // ==========================================================
  // 3D GLASS OPTION LETTER
  // ==========================================================

  Widget _buildOptionLetter(int index, bool correct, bool wrong) {
    List<Color> colors;

    if (correct) {
      colors = const [VisionColors.sageGreen, VisionColors.success];
    } else if (wrong) {
      colors = const [VisionColors.error, Color(0xFFA94F4A)];
    } else {
      colors = _dark
          ? const [VisionColors.darkSecondarySurface, VisionColors.darkCard]
          : const [VisionColors.softBlue, Color(0xFFC7DDE8)];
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
                fontSize: 16,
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
              color: _dark ? VisionColors.darkSuccess : VisionColors.success,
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
                        ? VisionColors.darkPrimary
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
                    _buildStat('Attempt', _answers.length, MCQColors.blue),
                    const SizedBox(width: 8),
                    _buildStat(
                      'Remaining',
                      widget.questions.length - _answers.length,
                      MCQColors.blue,
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                InlineBannerAd(
                  key: const ValueKey('mcq-question-palette-banner'),
                  adUnitId: AdMobConfiguration.activeMcqHintBannerAdUnitId,
                  margin: const EdgeInsets.only(bottom: 12),
                ),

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

                      Color background = _dark
                          ? VisionColors.darkSecondarySurface
                          : VisionColors.secondarySurface;
                      Color foreground = _textColor;
                      Color border = _secondaryColor.withValues(alpha: 0.15);

                      if (selected != null) {
                        background = _dark
                            ? VisionColors.darkSelectedOption
                            : VisionColors.selectedOption;
                        foreground = _dark
                            ? VisionColors.darkPrimary
                            : VisionColors.oceanBlue;
                        border = VisionColors.oceanBlue;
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
                                      color: VisionColors.purple,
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
                    _legend(
                      _dark
                          ? VisionColors.darkSelectedOption
                          : VisionColors.selectedOption,
                      'Attempted',
                    ),
                    _legend(MCQColors.blue, 'Current'),
                    _legend(Colors.grey, 'Not attempted'),
                    _legend(VisionColors.purple, 'Bookmarked'),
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
    if (_quizCompleted || _submissionPending) return;
    _submissionPending = true;
    final isHindi = Localizations.localeOf(context).languageCode == 'hi';
    final finish = await showVisionDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _glassColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            isHindi ? 'टेस्ट जमा करें?' : 'Submit Test?',
            style: TextStyle(color: _textColor),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isHindi
                    ? 'क्या आप अपना टेस्ट जमा करना चाहते हैं? टेस्ट जमा करने के बाद आप अपने उत्तर बदल नहीं सकेंगे।'
                    : 'Are you sure you want to submit? You will not be able to change your answers afterward.',
                style: TextStyle(color: _textColor),
              ),
              const SizedBox(height: 14),
              _summaryRow(
                isHindi ? 'कुल प्रश्न' : 'Total questions',
                widget.questions.length,
                _textColor,
              ),
              _summaryRow(
                isHindi ? 'प्रयास किए' : 'Attempted',
                _answers.length,
                MCQColors.blue,
              ),
              _summaryRow(
                isHindi ? 'अनुत्तरित' : 'Unattempted',
                widget.questions.length - _answers.length,
                _secondaryColor,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(isHindi ? 'टेस्ट जारी रखें' : 'Continue Test'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: MCQColors.navy,
                foregroundColor: Colors.white,
              ),
              child: Text(isHindi ? 'टेस्ट जमा करें' : 'Submit Test'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    _submissionPending = false;
    if (finish != true || _quizCompleted) return;
    await _submitTest();
  }

  Future<void> _submitTest() async {
    if (_quizCompleted) return;
    _cancelHintAdRequest();
    if (widget.onFinish == null) {
      unawaited(_preloadResultInterstitialAd());
    }
    setState(() => _quizCompleted = true);

    final isHindi = Localizations.localeOf(context).languageCode == 'hi';
    final submittedAt = DateTime.now();
    final questions = [
      for (var index = 0; index < widget.questions.length; index++)
        QuizQuestionResult(
          questionId: widget.questions[index].id,
          questionNumber: index + 1,
          question: widget.questions[index].question,
          options: List.unmodifiable(widget.questions[index].options),
          selectedIndex: _answers[widget.questions[index].id],
          correctIndex:
              widget.questions[index].correctIndex >= 0 &&
                  widget.questions[index].correctIndex <
                      widget.questions[index].options.length
              ? widget.questions[index].correctIndex
              : null,
          explanation: widget.questions[index].explanation,
          hintUsed: _hintedQuestionIds.contains(widget.questions[index].id),
          bookmarked: _bookmarks.contains(widget.questions[index].id),
        ),
    ];
    final attempt = QuizAttemptResult(
      attemptId:
          '${widget.subject}|${widget.chapter}|${widget.setNumber}|'
          '${submittedAt.microsecondsSinceEpoch}',
      subject: widget.subject,
      testName: widget.chapter,
      startedAt: _sessionStartedAt,
      submittedAt: submittedAt,
      questions: questions,
    );
    String? persistenceWarning;
    try {
      await _saveLocalState(completed: true, submission: attempt.toJson());
    } catch (error) {
      persistenceWarning = isHindi
          ? 'टेस्ट का परिणाम डिवाइस पर सेव नहीं हो सका।'
          : 'The test result could not be saved on this device.';
    }

    if (persistenceWarning == null) {
      try {
        for (final question in widget.questions) {
          final selected = _answers[question.id];
          if (selected == null) continue;
          final correct =
              question.correctIndex >= 0 &&
              question.correctIndex < question.options.length &&
              selected == question.correctIndex;
          widget.onAnswerSelected?.call(question, selected, correct);
          await _localStore.recordAnswer(
            classNumber: widget.classNumber,
            subject: widget.subject,
            chapter: widget.chapter,
            correct: correct,
          );
          if (!correct) {
            await _localStore.recordMistake(widget.classNumber, question.id);
          }
        }
      } catch (error) {
        persistenceWarning = isHindi
            ? 'कुछ अभ्यास आँकड़े सेव नहीं हो सके।'
            : 'Some practice statistics could not be saved.';
      }
    }

    try {
      await _localStore.appendHistory(widget.classNumber, {
        'type': 'quiz_attempt',
        ...attempt.toJson(),
      });
    } catch (error) {
      persistenceWarning ??= isHindi
          ? 'टेस्ट का इतिहास सेव नहीं हो सका।'
          : 'The test history could not be saved.';
    }

    if (!mounted) return;

    if (widget.onFinish != null) {
      widget.onFinish!(Map<String, int>.unmodifiable(_answers));
    } else {
      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute(
          builder: (_) => QuizResultScreen(
            result: attempt,
            persistenceWarning: persistenceWarning,
            onExit: _resultInterstitialAds.show,
          ),
        ),
      );
    }
  }

  Future<void> _preloadResultInterstitialAd() async {
    try {
      await _resultInterstitialAds.preload();
    } catch (error) {
      debugPrint('Could not preload the result interstitial ad: $error');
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
    required this.configured,
    required this.loading,
    required this.glowing,
    required this.onPressed,
    required this.onCancel,
  });

  final bool isHindi;
  final bool used;
  final bool enabled;
  final bool configured;
  final bool loading;
  final bool glowing;
  final Future<void> Function() onPressed;
  final VoidCallback onCancel;

  @override
  State<_FiftyFiftyHintButton> createState() => _FiftyFiftyHintButtonState();
}

class _FiftyFiftyHintButtonState extends State<_FiftyFiftyHintButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final usedOrDisabled = widget.used || !widget.enabled;
    final tappable = widget.enabled && !widget.used && !widget.loading;
    final background = usedOrDisabled
        ? isDark
              ? VisionColors.darkSecondarySurface
              : VisionColors.secondarySurface
        : isDark
        ? VisionColors.darkHintBackground
        : VisionColors.hintBackground;
    final border = usedOrDisabled
        ? isDark
              ? VisionColors.darkBorder
              : VisionColors.cardBorder
        : isDark
        ? VisionColors.darkHintText
        : VisionColors.warmGold;
    final foreground = usedOrDisabled
        ? isDark
              ? VisionColors.darkSecondaryText
              : VisionColors.secondaryText
        : isDark
        ? VisionColors.darkHintText
        : VisionColors.hintText;
    final title = widget.used
        ? widget.isHindi
              ? 'संकेत इस्तेमाल किया गया।'
              : 'Hint Used'
        : widget.loading
        ? widget.isHindi
              ? 'विज्ञापन लोड हो रहा है...'
              : 'Loading Ad...'
        : widget.isHindi
        ? 'संकेत (50:50)'
        : '50:50 Hint';
    final subtitle = widget.used
        ? null
        : !widget.configured
        ? widget.isHindi
              ? 'विज्ञापन उपलब्ध नहीं है'
              : 'Rewarded ad unavailable'
        : !widget.enabled && !widget.loading
        ? widget.isHindi
              ? 'इस प्रश्न के लिए उपलब्ध नहीं'
              : 'Unavailable for this question'
        : widget.loading
        ? widget.isHindi
              ? 'कृपया प्रतीक्षा करें'
              : 'Please wait'
        : null;
    final icon = widget.used
        ? Icons.check_circle_rounded
        : Icons.lightbulb_outline_rounded;

    return Semantics(
      button: true,
      enabled: tappable,
      label: subtitle == null ? title : '$title. $subtitle',
      child: AnimatedScale(
        scale: _pressed && tappable ? 0.985 : 1,
        duration: const Duration(milliseconds: 160),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 58,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
            boxShadow: tappable || widget.glowing
                ? [
                    BoxShadow(
                      color: MCQColors.gold.withValues(
                        alpha: widget.glowing ? 0.35 : 0.18,
                      ),
                      blurRadius: widget.glowing ? 14 : 9,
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
              onTap: tappable ? widget.onPressed : null,
              onHighlightChanged: (pressed) {
                if (tappable) setState(() => _pressed = pressed);
              },
              borderRadius: BorderRadius.circular(14),
              splashColor: foreground.withValues(alpha: 0.12),
              highlightColor: foreground.withValues(alpha: 0.06),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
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
                          child: widget.loading
                              ? SizedBox(
                                  key: const ValueKey('hint-ad-progress'),
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(
                                      foreground,
                                    ),
                                  ),
                                )
                              : Icon(
                                  icon,
                                  key: ValueKey(widget.used),
                                  size: 22,
                                  color: foreground,
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: foreground,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (subtitle != null)
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: foreground.withValues(alpha: 0.88),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (widget.loading)
                      IconButton(
                        key: const ValueKey('hint-ad-cancel'),
                        tooltip: widget.isHindi ? 'रद्द करें' : 'Cancel',
                        onPressed: widget.onCancel,
                        icon: Icon(Icons.close_rounded, color: foreground),
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                      )
                    else if (!widget.used)
                      Icon(
                        Icons.play_circle_outline_rounded,
                        size: 20,
                        color: foreground,
                      ),
                  ],
                ),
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
                : VisionColors.primaryText.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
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
                  ? [VisionColors.darkCard, VisionColors.darkSecondarySurface]
                  : [
                      VisionColors.cardBackground,
                      VisionColors.secondarySurface,
                    ],
            ),
            border: Border.all(
              width: 1,
              color: dark ? VisionColors.darkBorder : VisionColors.cardBorder,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

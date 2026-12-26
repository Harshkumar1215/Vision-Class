import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/class_10/english/english_chapters.dart';
import '../../design_system/vision_colors.dart';
import '../../design_system/vision_spacing.dart';
import '../../services/rewarded_hint_ad_manager.dart';
import '../../widgets/settings_ad_placements.dart';

class QuizQuestionResult {
  const QuizQuestionResult({
    required this.questionId,
    required this.questionNumber,
    required this.question,
    required this.options,
    required this.selectedIndex,
    required this.correctIndex,
    required this.explanation,
    required this.hintUsed,
    required this.bookmarked,
  });

  final String questionId;
  final int questionNumber;
  final String question;
  final List<String> options;
  final int? selectedIndex;
  final int? correctIndex;
  final String explanation;
  final bool hintUsed;
  final bool bookmarked;

  bool get isIncorrect =>
      selectedIndex != null &&
      (correctIndex == null || selectedIndex != correctIndex);

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'questionNumber': questionNumber,
    'question': question,
    'options': options,
    'selectedIndex': selectedIndex,
    'correctIndex': correctIndex,
    'explanation': explanation,
    'hintUsed': hintUsed,
    'bookmarked': bookmarked,
  };
}

class QuizAttemptResult {
  QuizAttemptResult({
    required this.attemptId,
    required this.subject,
    required this.testName,
    required this.startedAt,
    required this.submittedAt,
    required List<QuizQuestionResult> questions,
  }) : questions = List.unmodifiable(questions) {
    totalQuestions = questions.length;
    attemptedQuestions = questions
        .where((question) => question.selectedIndex != null)
        .length;
    correctAnswers = questions
        .where(
          (question) =>
              question.selectedIndex != null &&
              question.correctIndex != null &&
              question.selectedIndex == question.correctIndex,
        )
        .length;
    incorrectAnswers = attemptedQuestions - correctAnswers;
    unattemptedQuestions = totalQuestions - attemptedQuestions;
    finalScore = correctAnswers;
    scorePercentage = totalQuestions == 0
        ? 0
        : correctAnswers * 100 / totalQuestions;
    accuracyPercentage = attemptedQuestions == 0
        ? 0
        : correctAnswers * 100 / attemptedQuestions;
    totalTimeSeconds = submittedAt.difference(startedAt).inSeconds;
    hintsUsed = questions.where((question) => question.hintUsed).length;
    questionsAnsweredWithHints = questions
        .where(
          (question) => question.selectedIndex != null && question.hintUsed,
        )
        .length;
    questionsAnsweredWithoutHints =
        attemptedQuestions - questionsAnsweredWithHints;
  }

  final String attemptId;
  final String subject;
  final String testName;
  final DateTime startedAt;
  final DateTime submittedAt;
  final List<QuizQuestionResult> questions;

  late final int totalQuestions;
  late final int attemptedQuestions;
  late final int correctAnswers;
  late final int incorrectAnswers;
  late final int unattemptedQuestions;
  late final int finalScore;
  late final double scorePercentage;
  late final double accuracyPercentage;
  late final int totalTimeSeconds;
  late final int hintsUsed;
  late final int questionsAnsweredWithHints;
  late final int questionsAnsweredWithoutHints;

  List<QuizQuestionResult> get mistakeQuestions => questions
      .where((question) => question.isIncorrect)
      .toList(growable: false);

  Map<String, dynamic> toJson() => {
    'attemptId': attemptId,
    'subject': subject,
    'testName': testName,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'submittedAt': submittedAt.toUtc().toIso8601String(),
    'totalQuestions': totalQuestions,
    'attemptedQuestions': attemptedQuestions,
    'correctAnswers': correctAnswers,
    'incorrectAnswers': incorrectAnswers,
    'unattemptedQuestions': unattemptedQuestions,
    'finalScore': finalScore,
    'scorePercentage': scorePercentage,
    'accuracyPercentage': accuracyPercentage,
    'totalTimeSeconds': totalTimeSeconds,
    'hintsUsed': hintsUsed,
    'questionsAnsweredWithHints': questionsAnsweredWithHints,
    'questionsAnsweredWithoutHints': questionsAnsweredWithoutHints,
    'questions': questions.map((question) => question.toJson()).toList(),
  };
}

class QuizResultScreen extends StatelessWidget {
  const QuizResultScreen({
    super.key,
    required this.result,
    this.persistenceWarning,
    this.onExit,
  });

  final QuizAttemptResult result;
  final String? persistenceWarning;
  final Future<void> Function()? onExit;

  @override
  Widget build(BuildContext context) {
    final isHindi = Localizations.localeOf(context).languageCode == 'hi';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? VisionColors.darkBackground
        : VisionColors.appBackground;
    final card = isDark ? VisionColors.darkCard : VisionColors.cardBackground;
    final primaryText = isDark
        ? VisionColors.darkPrimaryText
        : VisionColors.primaryText;
    final secondaryText = isDark
        ? VisionColors.darkSecondaryText
        : VisionColors.secondaryText;
    final scoreColor = isDark
        ? VisionColors.darkPrimary
        : VisionColors.oceanBlue;

    return PopScope<void>(
      onPopInvokedWithResult: (didPop, _) {
        final onExit = this.onExit;
        if (!didPop || onExit == null) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          unawaited(onExit());
        });
      },
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: Text(isHindi ? 'टेस्ट का परिणाम' : 'Test Result'),
          backgroundColor: background,
          surfaceTintColor: Colors.transparent,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? const [
                          VisionColors.darkSecondarySurface,
                          VisionColors.darkCard,
                        ]
                      : const [VisionColors.softMint, VisionColors.softBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDark
                      ? VisionColors.darkBorder
                      : VisionColors.cardBorder,
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.emoji_events_rounded,
                    size: 42,
                    color: VisionColors.warmGold,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isHindi ? 'टेस्ट पूरा हुआ' : 'Test Completed',
                    style: TextStyle(
                      color: primaryText,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${result.subject} · ${result.testName}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: secondaryText, fontSize: 13),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: 148,
                    height: 148,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                            begin: 0,
                            end: result.scorePercentage / 100,
                          ),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) => SizedBox.expand(
                            child: CircularProgressIndicator(
                              value: value,
                              strokeWidth: 10,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.18,
                              ),
                              valueColor: const AlwaysStoppedAnimation(
                                VisionColors.warmGold,
                              ),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${result.scorePercentage.toStringAsFixed(0)}%',
                              style: TextStyle(
                                color: primaryText,
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${result.finalScore}/${result.totalQuestions}',
                              style: TextStyle(
                                color: secondaryText,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (persistenceWarning != null) ...[
              const SizedBox(height: 12),
              _ResultCard(
                color: card,
                child: Text(
                  persistenceWarning!,
                  style: TextStyle(color: secondaryText),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _ResultMetric(
                  title: isHindi ? 'सही' : 'Correct',
                  value: result.correctAnswers,
                  color: isDark
                      ? VisionColors.darkSuccess
                      : VisionColors.success,
                  background: card,
                ),
                _ResultMetric(
                  title: isHindi ? 'गलत' : 'Incorrect',
                  value: result.incorrectAnswers,
                  color: isDark ? VisionColors.darkError : VisionColors.error,
                  background: card,
                ),
                _ResultMetric(
                  title: isHindi ? 'छोड़े गए' : 'Unattempted',
                  value: result.unattemptedQuestions,
                  color: secondaryText,
                  background: card,
                ),
                _ResultMetric(
                  title: isHindi ? 'प्रयास किए' : 'Attempted',
                  value: result.attemptedQuestions,
                  color: scoreColor,
                  background: card,
                ),
                _ResultMetric(
                  title: isHindi ? 'कुल प्रश्न' : 'Total Questions',
                  value: result.totalQuestions,
                  color: scoreColor,
                  background: card,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ResultCard(
              color: card,
              child: Column(
                children: [
                  _ResultLine(
                    label: isHindi ? 'अंतिम अंक' : 'Final Score',
                    value: '${result.finalScore}/${result.totalQuestions}',
                    textColor: primaryText,
                  ),
                  _ResultLine(
                    label: isHindi ? 'सटीकता' : 'Accuracy',
                    value: '${result.accuracyPercentage.toStringAsFixed(1)}%',
                    textColor: primaryText,
                  ),
                  _ResultLine(
                    label: isHindi ? 'अंक प्रतिशत' : 'Score Percentage',
                    value: '${result.scorePercentage.toStringAsFixed(1)}%',
                    textColor: primaryText,
                  ),
                  _ResultLine(
                    label: isHindi ? 'समय' : 'Time Taken',
                    value: _formatDuration(result.totalTimeSeconds),
                    textColor: primaryText,
                  ),
                  _ResultLine(
                    label: isHindi ? 'संकेत इस्तेमाल' : 'Hints Used',
                    value: '${result.hintsUsed}',
                    textColor: primaryText,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (result.mistakeQuestions.isNotEmpty)
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => MistakeReviewScreen(result: result),
                  ),
                ),
                icon: const Icon(Icons.menu_book_rounded),
                label: Text(
                  isHindi
                      ? '${result.incorrectAnswers} गलत प्रश्नों के समाधान देखें'
                      : 'Review Your Mistakes (${result.incorrectAnswers})',
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: scoreColor,
                  foregroundColor: isDark
                      ? VisionColors.darkBackground
                      : VisionColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              )
            else
              _ResultCard(
                color: card,
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: isDark
                          ? VisionColors.darkSuccess
                          : VisionColors.success,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isHindi
                            ? 'बहुत बढ़िया! समीक्षा के लिए कोई गलत उत्तर नहीं है।'
                            : 'Great work! There are no incorrect answers to review.',
                        style: TextStyle(
                          color: primaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            InlineBannerAd(
              key: const ValueKey('quiz-result-action-banner'),
              adUnitId: AdMobConfiguration.activeQuizResultBannerAdUnitId,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  static String _formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    final minutes = duration.inMinutes;
    final remainingSeconds = duration.inSeconds.remainder(60);
    return '${minutes}m ${remainingSeconds}s';
  }
}

class MistakeReviewScreen extends StatefulWidget {
  const MistakeReviewScreen({super.key, required this.result});

  final QuizAttemptResult result;

  @override
  State<MistakeReviewScreen> createState() => _MistakeReviewScreenState();
}

class _MistakeReviewScreenState extends State<MistakeReviewScreen> {
  int _currentMistakeIndex = 0;

  List<QuizQuestionResult> get _mistakes => widget.result.mistakeQuestions;
  QuizQuestionResult? get _current =>
      _mistakes.isEmpty ? null : _mistakes[_currentMistakeIndex];

  @override
  Widget build(BuildContext context) {
    final isHindi = Localizations.localeOf(context).languageCode == 'hi';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? VisionColors.darkBackground
        : VisionColors.appBackground;
    final card = isDark ? VisionColors.darkCard : VisionColors.cardBackground;
    final textColor = isDark
        ? VisionColors.darkPrimaryText
        : VisionColors.primaryText;
    final secondary = isDark
        ? VisionColors.darkSecondaryText
        : VisionColors.secondaryText;
    final question = _current;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(isHindi ? 'गलत प्रश्नों की समीक्षा' : 'Mistake Review'),
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
      ),
      body: question == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(
                  '${isHindi ? 'गलत प्रश्न' : 'Mistake'} '
                  '${_currentMistakeIndex + 1} ${isHindi ? 'में से' : 'of'} '
                  '${_mistakes.length} · '
                  '${isHindi ? 'मूल प्रश्न' : 'Question'} '
                  '${question.questionNumber}',
                  style: TextStyle(
                    color: secondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _ResultCard(
                  color: card,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${isHindi ? 'प्रश्न' : 'Question'} '
                              '#${question.questionNumber}',
                              style: TextStyle(
                                color: secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Icon(
                            question.bookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: question.bookmarked
                                ? VisionColors.purple
                                : secondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        question.question,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 18,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _AnswerReviewCard(
                  label: isHindi ? 'आपका उत्तर' : 'Your Answer',
                  optionIndex: question.selectedIndex,
                  options: question.options,
                  background: isDark
                      ? VisionColors.darkErrorSurface
                      : VisionColors.softError,
                  foreground: isDark
                      ? VisionColors.darkError
                      : VisionColors.error,
                  icon: Icons.cancel_rounded,
                  missingText: isHindi
                      ? 'उत्तर उपलब्ध नहीं है।'
                      : 'Answer unavailable.',
                ),
                const SizedBox(height: 10),
                _AnswerReviewCard(
                  label: isHindi ? 'सही उत्तर' : 'Correct Answer',
                  optionIndex: question.correctIndex,
                  options: question.options,
                  background: isDark
                      ? VisionColors.darkSelectedOption
                      : VisionColors.softMint,
                  foreground: isDark
                      ? VisionColors.darkSuccess
                      : VisionColors.success,
                  icon: Icons.check_circle_rounded,
                  missingText: isHindi
                      ? 'सही उत्तर उपलब्ध नहीं है।'
                      : 'Correct answer unavailable.',
                ),
                if (widget.result.subject != class10EnglishLiteratureSubject ||
                    question.explanation.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _ResultCard(
                    color: card,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHindi
                              ? 'सही उत्तर क्यों है?'
                              : 'Why is this correct?',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          question.explanation.trim().isEmpty
                              ? isHindi
                                    ? 'इस प्रश्न का विस्तृत समाधान अभी उपलब्ध नहीं है।'
                                    : 'A detailed explanation is not available yet.'
                              : question.explanation,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                InlineBannerAd(
                  key: ValueKey('mistake-review-banner-${question.questionId}'),
                  adUnitId:
                      AdMobConfiguration.activeMistakeReviewBannerAdUnitId,
                ),
              ],
            ),
      bottomNavigationBar: question == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _currentMistakeIndex == 0
                            ? null
                            : () => setState(() => _currentMistakeIndex--),
                        icon: const Icon(Icons.chevron_left_rounded),
                        label: Text(
                          isHindi ? 'पिछला गलत प्रश्न' : 'Previous Mistake',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _currentMistakeIndex == _mistakes.length - 1
                            ? () => Navigator.of(context).pop()
                            : () => setState(() => _currentMistakeIndex++),
                        icon: Icon(
                          _currentMistakeIndex == _mistakes.length - 1
                              ? Icons.check_rounded
                              : Icons.chevron_right_rounded,
                        ),
                        label: Text(
                          _currentMistakeIndex == _mistakes.length - 1
                              ? isHindi
                                    ? 'समीक्षा पूरी करें'
                                    : 'Finish Review'
                              : isHindi
                              ? 'अगला गलत प्रश्न'
                              : 'Next Mistake',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _AnswerReviewCard extends StatelessWidget {
  const _AnswerReviewCard({
    required this.label,
    required this.optionIndex,
    required this.options,
    required this.background,
    required this.foreground,
    required this.icon,
    required this.missingText,
  });

  final String label;
  final int? optionIndex;
  final List<String> options;
  final Color background;
  final Color foreground;
  final IconData icon;
  final String missingText;

  @override
  Widget build(BuildContext context) {
    final validIndex =
        optionIndex != null &&
            optionIndex! >= 0 &&
            optionIndex! < options.length
        ? optionIndex
        : null;
    return _ResultCard(
      color: background,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  validIndex == null
                      ? missingText
                      : '${String.fromCharCode(65 + validIndex)}. '
                            '${options[validIndex]}',
                  style: TextStyle(
                    color: foreground,
                    fontSize: 15,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({
    required this.title,
    required this.value,
    required this.color,
    required this.background,
  });

  final String title;
  final int value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: (MediaQuery.sizeOf(context).width - 42) / 2,
    child: _ResultCard(
      color: background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? VisionColors.darkSecondaryText
                  : VisionColors.secondaryText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
      border: Border.all(
        color: Theme.of(context).brightness == Brightness.dark
            ? VisionColors.darkBorder
            : VisionColors.cardBorder,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.025),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

class _ResultLine extends StatelessWidget {
  const _ResultLine({
    required this.label,
    required this.value,
    required this.textColor,
  });

  final String label;
  final String value;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: textColor)),
        ),
        Text(
          value,
          style: TextStyle(color: textColor, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

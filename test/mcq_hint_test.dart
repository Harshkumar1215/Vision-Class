import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/screens/practice/mcq_practice_page.dart';
import 'package:vision_class/services/local_learning_store.dart';
import 'package:vision_class/services/result_interstitial_ad_manager.dart';
import 'package:vision_class/services/rewarded_hint_ad_manager.dart';

void main() {
  testWidgets('practice store persists hint state', (tester) async {
    final directory = await _configureLocalStorage(tester);
    final store = LocalLearningStore();
    await tester.runAsync(
      () => store.savePractice(
        classNumber: 10,
        key: 'subject|chapter|1',
        answers: const {'q1': 2},
        skipped: const {},
        resumeIndex: 1,
        completed: false,
        correctCount: 0,
        startedAt: DateTime(2026),
        quizSessionId: 'session-one',
        hintedQuestionIds: const {'q1'},
        rewardEarnedQuestionIds: const {'q1'},
        eliminatedOptionIndices: const {
          'q1': [1, 3],
        },
      ),
    );
    final files =
        await tester.runAsync(() => directory.list(recursive: true).toList()) ??
        const [];
    expect(files, isNotEmpty);
    final progress =
        await tester.runAsync(
          () => store.loadPractice(10, 'subject|chapter|1'),
        ) ??
        const <String, dynamic>{};
    expect(progress['resumeIndex'], 1);
    expect(progress['quizSessionId'], 'session-one');
    expect(progress['hintedQuestionIds'], ['q1']);
    expect(progress['rewardEarnedQuestionIds'], ['q1']);
    expect(progress['eliminatedOptionIndices'], {
      'q1': [1, 3],
    });
  });

  testWidgets('question palette shows attempt stats and banner ad', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: MCQPracticePage(
          subject: 'Mathematics',
          chapter: 'Test',
          classNumber: 10,
          setNumber: 1,
          questions: [
            MCQQuestion(
              id: 'palette-q1',
              question: 'Palette question?',
              options: ['A', 'B', 'C', 'D'],
              correctIndex: 0,
              explanation: '',
            ),
            MCQQuestion(
              id: 'palette-q2',
              question: 'Another palette question?',
              options: ['A', 'B', 'C', 'D'],
              correctIndex: 1,
              explanation: '',
            ),
          ],
          initialAnswers: const {'palette-q1': 2},
          localStore: _MemoryLearningStore(),
          rewardedHintAdGateway: _FakeRewardedHintAdGateway(),
        ),
      ),
    );
    await _waitForLocalState(tester);

    await tester.tap(find.byTooltip('Question palette'));
    await tester.pumpAndSettle();

    expect(find.text('Correct'), findsNothing);
    expect(find.text('Wrong'), findsNothing);
    expect(find.text('Attempt'), findsOneWidget);
    expect(find.text('Remaining'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('mcq-question-palette-banner')),
      findsOneWidget,
    );
  });

  testWidgets('50:50 removes two wrong options and persists per question', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = _MemoryLearningStore();
    final questions = [
      MCQQuestion(
        id: 'hint-q1',
        question: 'Question one?',
        options: ['Correct one', 'Wrong one A', 'Wrong one B', 'Wrong one C'],
        correctIndex: 0,
        explanation: 'Explanation one.',
      ),
      MCQQuestion(
        id: 'hint-q2',
        question: 'Question two?',
        options: ['Wrong two A', 'Wrong two B', 'Wrong two C', 'Correct two'],
        correctIndex: 3,
        explanation: 'Explanation two.',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: MCQPracticePage(
          subject: 'Mathematics',
          chapter: 'Test',
          classNumber: 10,
          setNumber: 1,
          questions: questions,
          localStore: store,
          rewardedHintAdGateway: _FakeRewardedHintAdGateway(),
        ),
      ),
    );
    await _waitForLocalState(tester);

    expect(find.byKey(const ValueKey('mcq-hint-banner')), findsOneWidget);
    expect(find.text('Watch Ad to Unlock'), findsNothing);
    expect(tester.widget<Text>(find.text('50:50 Hint')).style?.fontSize, 16);
    final hintContainer = tester.widget<AnimatedContainer>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('fifty-fifty-hint')),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );
    expect(hintContainer.constraints?.maxHeight, 58);

    expect(
      tester
          .widget<InkWell>(find.byKey(const ValueKey('fifty-fifty-hint')))
          .onTap,
      isNotNull,
    );
    await tester.tap(find.byKey(const ValueKey('fifty-fifty-hint')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final firstEliminated = _eliminatedIndices(tester, 'hint-q1');
    expect(firstEliminated, hasLength(2));
    expect(firstEliminated, isNot(contains(0)));
    expect(find.text('0 attempted'), findsOneWidget);
    expect(find.text('2 incorrect options eliminated.'), findsOneWidget);

    final originalOrder = [
      'Correct one',
      'Wrong one A',
      'Wrong one B',
      'Wrong one C',
    ];
    for (var index = 0; index < originalOrder.length - 1; index++) {
      expect(
        tester.getTopLeft(find.text(originalOrder[index])).dy,
        lessThan(tester.getTopLeft(find.text(originalOrder[index + 1])).dy),
      );
    }

    await tester.tap(
      find.byKey(
        ValueKey('eliminated-option-hint-q1-${firstEliminated.first}'),
      ),
    );
    await tester.pump();
    expect(find.text('0 attempted'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('answer-option-hint-q1-0')));
    await tester.pump();
    expect(find.text('1 attempted'), findsOneWidget);
    expect(find.text('Hint Used'), findsOneWidget);
    expect(find.text('Explanation one.'), findsNothing);

    final remainingWrong = [
      1,
      2,
      3,
    ].firstWhere((index) => !firstEliminated.contains(index));
    await tester.tap(
      find.byKey(ValueKey('answer-option-hint-q1-$remainingWrong')),
    );
    await tester.pump();
    expect(
      find.byKey(ValueKey('selected-option-hint-q1-$remainingWrong')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('selected-option-hint-q1-0')),
      findsNothing,
    );
    expect(find.text('1 attempted'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fifty-fifty-hint')));
    await tester.pumpAndSettle();
    final secondEliminated = _eliminatedIndices(tester, 'hint-q2');
    expect(secondEliminated, hasLength(2));
    expect(secondEliminated, isNot(contains(3)));

    await tester.tap(find.text('Previous'));
    await tester.pumpAndSettle();
    expect(_eliminatedIndices(tester, 'hint-q1'), firstEliminated);
    expect(find.text('Hint Used'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(_eliminatedIndices(tester, 'hint-q2'), secondEliminated);
    await _waitForLocalState(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(
      MaterialApp(
        home: MCQPracticePage(
          subject: 'Mathematics',
          chapter: 'Test',
          classNumber: 10,
          setNumber: 1,
          questions: questions,
          localStore: store,
          rewardedHintAdGateway: _FakeRewardedHintAdGateway(),
        ),
      ),
    );
    await _waitForLocalState(tester);
    expect(find.text('Question 2 of 2'), findsOneWidget);
    expect(_eliminatedIndices(tester, 'hint-q2'), secondEliminated);
    expect(find.text('Hint Used'), findsOneWidget);
  });

  testWidgets('hint works with an unsubmitted selected answer', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = _MemoryLearningStore();
    await tester.pumpWidget(
      MaterialApp(
        home: MCQPracticePage(
          subject: 'Science',
          chapter: 'Test',
          classNumber: 10,
          setNumber: 1,
          questions: [
            MCQQuestion(
              id: 'answered-question',
              question: 'Already answered?',
              options: ['A', 'B', 'C', 'D'],
              correctIndex: 1,
              explanation: 'Explanation.',
            ),
          ],
          initialAnswers: const {'answered-question': 0},
          localStore: store,
          rewardedHintAdGateway: _FakeRewardedHintAdGateway(),
        ),
      ),
    );
    await _waitForLocalState(tester);

    await tester.tap(find.byKey(const ValueKey('fifty-fifty-hint')));
    await tester.pumpAndSettle();

    final eliminated = _eliminatedIndices(tester, 'answered-question');
    expect(eliminated, hasLength(2));
    expect(eliminated, isNot(contains(1)));
    expect(find.text('Hint Used'), findsOneWidget);
    expect(find.text('Explanation.'), findsNothing);
    expect(
      find.byKey(const ValueKey('selected-option-answered-question-0')),
      eliminated.contains(0) ? findsNothing : findsOneWidget,
    );
    expect(
      find.text(eliminated.contains(0) ? '0 attempted' : '1 attempted'),
      findsOneWidget,
    );
  });

  testWidgets('hint stays locked when the rewarded ad closes without reward', (
    tester,
  ) async {
    final gateway = _FakeRewardedHintAdGateway(
      outcome: RewardedHintAdOutcome.closedWithoutReward,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: MCQPracticePage(
          subject: 'Science',
          chapter: 'Test',
          classNumber: 10,
          setNumber: 1,
          questions: [
            MCQQuestion(
              id: 'no-reward-question',
              question: 'No reward?',
              options: ['A', 'B', 'C', 'D'],
              correctIndex: 2,
              explanation: '',
            ),
          ],
          localStore: _MemoryLearningStore(),
          rewardedHintAdGateway: gateway,
        ),
      ),
    );
    await _waitForLocalState(tester);

    await tester.tap(find.byKey(const ValueKey('fifty-fifty-hint')));
    await tester.pumpAndSettle();

    expect(_eliminatedIndices(tester, 'no-reward-question'), isEmpty);
    expect(find.text('Hint Used'), findsNothing);
    expect(
      tester
          .widget<InkWell>(find.byKey(const ValueKey('fifty-fifty-hint')))
          .onTap,
      isNotNull,
    );
    expect(
      find.text('Complete the ad to unlock your 50:50 Hint.'),
      findsOneWidget,
    );
    expect(gateway.requestedQuestionIds, ['no-reward-question']);
  });

  testWidgets('navigating away cancels a pending reward for that question', (
    tester,
  ) async {
    final gateway = _FakeRewardedHintAdGateway();
    final pendingResult = Completer<RewardedHintAdOutcome>();
    gateway.pendingResult = pendingResult;
    await tester.pumpWidget(
      MaterialApp(
        home: MCQPracticePage(
          subject: 'Science',
          chapter: 'Test',
          classNumber: 10,
          setNumber: 1,
          questions: [
            MCQQuestion(
              id: 'pending-question',
              question: 'Pending?',
              options: ['A', 'B', 'C', 'D'],
              correctIndex: 1,
              explanation: '',
            ),
            MCQQuestion(
              id: 'next-question',
              question: 'Next?',
              options: ['A', 'B', 'C', 'D'],
              correctIndex: 3,
              explanation: '',
            ),
          ],
          localStore: _MemoryLearningStore(),
          rewardedHintAdGateway: gateway,
        ),
      ),
    );
    await _waitForLocalState(tester);

    await tester.tap(find.byKey(const ValueKey('fifty-fifty-hint')));
    await tester.pump();
    expect(find.text('Loading Ad...'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    pendingResult.complete(RewardedHintAdOutcome.rewarded);
    await tester.pumpAndSettle();

    expect(find.text('Question 2 of 2'), findsOneWidget);
    expect(_eliminatedIndices(tester, 'pending-question'), isEmpty);
    expect(find.text('Hint Used'), findsNothing);
    expect(gateway.requestedQuestionIds, ['pending-question']);
  });

  testWidgets('hint is disabled for unsupported question formats', (
    tester,
  ) async {
    final store = _MemoryLearningStore();
    await tester.pumpWidget(
      MaterialApp(
        home: MCQPracticePage(
          subject: 'Science',
          chapter: 'Test',
          classNumber: 10,
          setNumber: 2,
          questions: [
            MCQQuestion(
              id: 'unsupported-question',
              question: 'Three options?',
              options: ['A', 'B', 'C'],
              correctIndex: 1,
              explanation: '',
            ),
            MCQQuestion(
              id: 'invalid-answer-question',
              question: 'Invalid correct answer?',
              options: ['A', 'B', 'C', 'D'],
              correctIndex: 4,
              explanation: '',
            ),
          ],
          localStore: store,
          rewardedHintAdGateway: _FakeRewardedHintAdGateway(),
        ),
      ),
    );
    await _waitForLocalState(tester);

    expect(
      tester
          .widget<InkWell>(find.byKey(const ValueKey('fifty-fifty-hint')))
          .onTap,
      isNull,
    );
    expect(
      find.byKey(const ValueKey('eliminated-option-unsupported-question-0')),
      findsNothing,
    );
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<InkWell>(find.byKey(const ValueKey('fifty-fifty-hint')))
          .onTap,
      isNull,
    );
    expect(
      find.byKey(const ValueKey('eliminated-option-invalid-answer-question-0')),
      findsNothing,
    );
  });

  testWidgets('hint stays disabled when no rewarded ad unit is configured', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MCQPracticePage(
          subject: 'Science',
          chapter: 'Test',
          classNumber: 10,
          setNumber: 4,
          questions: [
            MCQQuestion(
              id: 'unconfigured-ad-question',
              question: 'Ad unavailable?',
              options: ['A', 'B', 'C', 'D'],
              correctIndex: 1,
              explanation: '',
            ),
          ],
          localStore: _MemoryLearningStore(),
          rewardedHintAdGateway: _FakeRewardedHintAdGateway(configured: false),
        ),
      ),
    );
    await _waitForLocalState(tester);

    expect(find.text('Rewarded ad unavailable'), findsOneWidget);
    expect(
      tester
          .widget<InkWell>(find.byKey(const ValueKey('fifty-fifty-hint')))
          .onTap,
      isNull,
    );
  });

  testWidgets('answer feedback stays hidden until confirmed submission', (
    tester,
  ) async {
    final store = _MemoryLearningStore();
    await tester.pumpWidget(
      MaterialApp(
        home: MCQPracticePage(
          subject: 'Science',
          chapter: 'Exam Test',
          classNumber: 10,
          setNumber: 3,
          questions: [
            MCQQuestion(
              id: 'exam-question',
              question: 'Exam question?',
              options: ['Correct answer', 'Selected wrong', 'Other', 'Other'],
              correctIndex: 0,
              explanation: 'Actual explanation.',
            ),
          ],
          localStore: store,
          rewardedHintAdGateway: _FakeRewardedHintAdGateway(),
        ),
      ),
    );
    await _waitForLocalState(tester);

    await tester.tap(
      find.byKey(const ValueKey('answer-option-exam-question-1')),
    );
    await tester.pump();
    expect(
      find.byKey(const ValueKey('selected-option-exam-question-1')),
      findsOneWidget,
    );
    expect(find.text('Actual explanation.'), findsNothing);
    expect(find.text('Correct answer'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Submit Test'));
    await tester.pumpAndSettle();
    expect(find.text('Submit Test?'), findsOneWidget);
    expect(find.text('Attempted'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Submit Test'));
    await _waitForLocalState(tester);

    expect(find.text('Test Completed'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Review Your Mistakes (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Review Your Mistakes (1)'), findsOneWidget);
    await tester.tap(find.text('Review Your Mistakes (1)'));
    await tester.pumpAndSettle();
    expect(find.text('B. Selected wrong'), findsOneWidget);
    expect(find.text('A. Correct answer'), findsOneWidget);
    expect(find.text('Actual explanation.'), findsOneWidget);
  });

  testWidgets('shows the result interstitial after leaving the result screen', (
    tester,
  ) async {
    final interstitialAds = _FakeResultInterstitialAdGateway();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => MCQPracticePage(
                      subject: 'Science',
                      chapter: 'Interstitial Test',
                      classNumber: 10,
                      setNumber: 4,
                      questions: const [
                        MCQQuestion(
                          id: 'interstitial-question',
                          question: 'Interstitial test question?',
                          options: ['A', 'B', 'C', 'D'],
                          correctIndex: 0,
                          explanation: '',
                        ),
                      ],
                      localStore: _MemoryLearningStore(),
                      rewardedHintAdGateway: _FakeRewardedHintAdGateway(),
                      resultInterstitialAdGateway: interstitialAds,
                    ),
                  ),
                ),
                child: const Text('Start test'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Start test'));
    await tester.pumpAndSettle();
    await _waitForLocalState(tester);

    await tester.tap(
      find.byKey(const ValueKey('answer-option-interstitial-question-1')),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Submit Test'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Submit Test'));
    await _waitForLocalState(tester);

    expect(find.text('Test Completed'), findsOneWidget);
    expect(interstitialAds.preloadCalls, 1);
    expect(interstitialAds.showCalls, 0);

    await tester.ensureVisible(find.text('Review Your Mistakes (1)'));
    await tester.tap(find.text('Review Your Mistakes (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Interstitial test question?'), findsOneWidget);
    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    expect(find.text('Test Completed'), findsOneWidget);
    expect(interstitialAds.showCalls, 0);

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();

    expect(find.text('Start test'), findsOneWidget);
    expect(interstitialAds.showCalls, 1);
  });
}

Future<Directory> _configureLocalStorage(WidgetTester tester) async {
  final userId = 'mcq-hint-${DateTime.now().microsecondsSinceEpoch}';
  final directory = await tester.runAsync(
    () => Directory.systemTemp.createTemp(userId),
  );
  if (directory == null) throw StateError('Test storage could not be created.');
  SharedPreferences.setMockInitialValues({'offline_uid': userId});

  const channel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (call) async {
    if (call.method == 'getApplicationSupportDirectory') {
      return directory.path;
    }
    throw MissingPluginException('Unsupported method: ${call.method}');
  });

  addTearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    await tester.runAsync(() => directory.delete(recursive: true));
  });
  return directory;
}

Future<void> _waitForLocalState(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pumpAndSettle();
}

List<int> _eliminatedIndices(WidgetTester tester, String questionId) => [
  for (var index = 0; index < 4; index++)
    if (find
        .byKey(ValueKey('eliminated-option-$questionId-$index'))
        .evaluate()
        .isNotEmpty)
      index,
];

class _MemoryLearningStore extends LocalLearningStore {
  Map<String, dynamic> savedPractice = {};
  Set<String> savedBookmarks = {};

  @override
  Future<Map<String, dynamic>> loadPractice(
    int classNumber,
    String key,
  ) async => savedPractice;

  @override
  Future<Set<String>> loadBookmarks(int classNumber) async => savedBookmarks;

  @override
  Future<void> savePractice({
    required int classNumber,
    required String key,
    required Map<String, int> answers,
    required Set<String> skipped,
    required int resumeIndex,
    required bool completed,
    required int correctCount,
    required DateTime startedAt,
    required String quizSessionId,
    Set<String> hintedQuestionIds = const {},
    Set<String> rewardEarnedQuestionIds = const {},
    Map<String, List<int>> eliminatedOptionIndices = const {},
    Map<String, dynamic>? submission,
  }) async {
    savedPractice = {
      'answers': answers,
      'skipped': skipped.toList(),
      'resumeIndex': resumeIndex,
      'completed': completed,
      'quizSessionId': quizSessionId,
      'hintedQuestionIds': hintedQuestionIds.toList(),
      'rewardEarnedQuestionIds': rewardEarnedQuestionIds.toList(),
      'eliminatedOptionIndices': eliminatedOptionIndices,
      'startedAt': startedAt.toUtc().toIso8601String(),
      if (submission case final submissionValue?) 'submission': submissionValue,
    };
  }

  @override
  Future<void> saveBookmarks(int classNumber, Set<String> ids) async {
    savedBookmarks = ids;
  }

  @override
  Future<Map<String, dynamic>> loadSettings() async => const {
    'vibration': false,
  };

  @override
  Future<void> recordAnswer({
    required int classNumber,
    required String subject,
    required String chapter,
    required bool correct,
  }) async {}

  @override
  Future<void> recordMistake(int classNumber, String questionId) async {}

  @override
  Future<void> appendHistory(
    int classNumber,
    Map<String, dynamic> entry,
  ) async {}
}

class _FakeRewardedHintAdGateway implements RewardedHintAdGateway {
  _FakeRewardedHintAdGateway({
    this.outcome = RewardedHintAdOutcome.rewarded,
    this.configured = true,
  });

  RewardedHintAdOutcome outcome;
  Completer<RewardedHintAdOutcome>? pendingResult;
  final List<String> requestedQuestionIds = [];
  final bool configured;

  @override
  bool get isConfigured => configured;

  @override
  Future<void> preload() async {}

  @override
  Future<RewardedHintAdOutcome> showRewardedAd({
    required String quizSessionId,
    required String questionId,
    required bool Function() isRequestActive,
  }) async {
    requestedQuestionIds.add(questionId);
    if (!isRequestActive()) return RewardedHintAdOutcome.canceled;
    final pending = pendingResult;
    if (pending != null) return pending.future;
    return outcome;
  }
}

class _FakeResultInterstitialAdGateway implements ResultInterstitialAdGateway {
  int preloadCalls = 0;
  int showCalls = 0;

  @override
  Future<void> preload() async {
    preloadCalls++;
  }

  @override
  Future<void> show() async {
    showCalls++;
  }
}

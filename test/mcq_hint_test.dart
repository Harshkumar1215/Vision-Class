import 'dart:io';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/screens/practice/mcq_practice_page.dart';
import 'package:vision_class/services/local_learning_store.dart';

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
        hintedQuestionIds: const {'q1'},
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
        await tester.runAsync(() => store.loadPractice(10, 'subject|chapter|1')) ??
        const <String, dynamic>{};
    expect(progress['resumeIndex'], 1);
    expect(progress['hintedQuestionIds'], ['q1']);
    expect(progress['eliminatedOptionIndices'], {'q1': [1, 3]});
  });

  testWidgets('50:50 removes two wrong options and persists per question', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final storageDirectory = await _configureLocalStorage(tester);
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
        ),
      ),
    );
    await _waitForLocalState(tester);

    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('fifty-fifty-hint')))
          .hasFlag(SemanticsFlag.isEnabled),
      isTrue,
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

    final remainingWrong = [1, 2, 3].firstWhere(
      (index) => !firstEliminated.contains(index),
    );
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
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    print(
      'Before recreate: ${tester.widgetList<Text>(find.byType(Text)).map((text) => text.data).where((text) => text != null).join('|')}',
    );
    final savedFiles = await tester.runAsync(() async {
      final files = await storageDirectory
          .list(recursive: true)
          .where((entry) => entry is File)
          .cast<File>()
          .toList();
      return Future.wait(
        files.map((file) async => '${file.path}: ${await file.readAsString()}'),
      );
    });
    print('Saved practice files: $savedFiles');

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
        ),
      ),
    );
    await _waitForLocalState(tester);
    print(
      'Restored quiz header: ${tester.widgetList<Text>(find.byType(Text)).map((text) => text.data).where((text) => text != null).join('|')}',
    );
    expect(find.text('Question 2 of 2'), findsOneWidget);
    expect(_eliminatedIndices(tester, 'hint-q2'), secondEliminated);
    expect(find.text('Hint Used'), findsOneWidget);
  });

  testWidgets('hint works with an unsubmitted selected answer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _configureLocalStorage(tester);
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
          initialAnswers: const {'answered-question': 1},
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
      find.byKey(const ValueKey('selected-option-answered-question-1')),
      findsOneWidget,
    );
    expect(find.text(eliminated.contains(1) ? '0 attempted' : '1 attempted'), findsOneWidget);
  });

  testWidgets('hint is disabled for unsupported question formats', (
    tester,
  ) async {
    await _configureLocalStorage(tester);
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
          ],
        ),
      ),
    );
    await _waitForLocalState(tester);

    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('fifty-fifty-hint')))
          .hasFlag(SemanticsFlag.isEnabled),
      isFalse,
    );
    expect(
      find.byKey(const ValueKey('eliminated-option-unsupported-question-0')),
      findsNothing,
    );
  });

  testWidgets('answer feedback stays hidden until confirmed submission', (
    tester,
  ) async {
    await _configureLocalStorage(tester);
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

    print(
      'After submit: ${tester.widgetList<Text>(find.byType(Text)).map((text) => text.data).where((text) => text != null).join('|')}',
    );
    expect(find.text('Test Completed'), findsOneWidget);
    await tester.ensureVisible(find.text('Review Your Mistakes (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Review Your Mistakes (1)'), findsOneWidget);
    await tester.tap(find.text('Review Your Mistakes (1)'));
    await tester.pumpAndSettle();
    expect(find.text('B. Selected wrong'), findsOneWidget);
    expect(find.text('A. Correct answer'), findsOneWidget);
    expect(find.text('Actual explanation.'), findsOneWidget);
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
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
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

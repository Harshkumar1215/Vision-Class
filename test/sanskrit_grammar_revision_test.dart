import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/data/class_10/english/english_chapters.dart';
import 'package:vision_class/data/class_10/english/english_literature_question_bank.dart';
import 'package:vision_class/data/class_10/english_grammar/english_grammar_question_bank.dart';
import 'package:vision_class/data/class_10/sanskrit/sanskrit_question_bank.dart';
import 'package:vision_class/data/class_10/sanskrit_grammar/chapter_02.dart';
import 'package:vision_class/screens/practice/practice_collections_screen.dart';
import 'package:vision_class/services/local_learning_store.dart';
import 'package:vision_class/services/hindi_question_service.dart';
import 'package:vision_class/services/social_studies_question_bank.dart';

void main() {
  for (final record in ['bookmarks', 'mistakes']) {
    testWidgets('All newly linked subject banks appear in $record', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(900, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({
        'offline_uid': 'sanskrit-revision-test',
        'selected_class': 10,
      });
      final directory = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('sanskrit-revision-'),
      ))!;
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => directory.path);
      addTearDown(() async {
        messenger.setMockMethodCallHandler(channel, null);
        await tester.runAsync(() => directory.delete(recursive: true));
      });

      final question = Class10SanskritGrammarCh02.questions.last;
      final seeds = {
        'Sanskrit Grammar': question.id,
        'Hindi Grammar': HindiQuestionService.getQuestionsForChapter(
          10,
          30,
        ).first.id,
        class10EnglishLiteratureSubject:
            class10EnglishLiteratureQuestions.values.first.first.id,
        'English Grammar': class10EnglishGrammarChapters.first.$2.first.id,
        'Sanskrit (संस्कृत)': class10SanskritChapters.first.questions.first.id,
        for (final (name, hindi) in const [
          ('History', 'इतिहास'),
          ('Geography', 'भूगोल'),
          ('Civics', 'राजनीति विज्ञान'),
          ('Economics', 'अर्थशास्त्र'),
          ('Disaster Management', 'आपदा प्रबंधन'),
        ])
          '$name ($hindi)': SocialStudiesQuestionBank.questionsForSubject(hindi)
              .first
              .id,
      };
      final store = LocalLearningStore();
      await tester.runAsync(() async {
        if (record == 'bookmarks') {
          await store.saveBookmarks(10, seeds.values.toSet());
        } else {
          await store.recordMistakes(10, seeds.values.toList());
        }
        await tester.pumpWidget(
          MaterialApp(
            home: PracticeCollectionsScreen(title: 'Revision', record: record),
          ),
        );
        for (
          var attempt = 0;
          attempt < 100 && find.text('Sanskrit Grammar').evaluate().isEmpty;
          attempt++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          await tester.pump();
        }
      });

      final sanskrit = find.text('Sanskrit Grammar');
      for (final subject in seeds.keys) {
        expect(find.text(subject), findsOneWidget);
      }
      await tester.tap(sanskrit);
      await tester.pumpAndSettle();
      expect(find.text(question.question), findsOneWidget);
    });
  }
}

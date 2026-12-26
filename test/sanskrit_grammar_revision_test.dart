import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/data/class_10/sanskrit_grammar/chapter_01.dart';
import 'package:vision_class/screens/practice/practice_collections_screen.dart';
import 'package:vision_class/services/local_learning_store.dart';

void main() {
  for (final record in ['bookmarks', 'mistakes']) {
    testWidgets('Sanskrit chapter questions appear in $record', (tester) async {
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

      final question = Class10SanskritGrammarCh01.questions.last;
      final store = LocalLearningStore();
      await tester.runAsync(() async {
        if (record == 'bookmarks') {
          await store.saveBookmarks(10, {question.id});
        } else {
          await store.recordMistake(10, question.id);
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
      expect(sanskrit, findsOneWidget);
      await tester.tap(sanskrit);
      await tester.pumpAndSettle();
      expect(find.text(question.question), findsOneWidget);
    });
  }
}

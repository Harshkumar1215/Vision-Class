import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/services/local_learning_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'offline data can be recorded, cleared individually, and reset',
    () async {
      SharedPreferences.setMockInitialValues({'selected_class': 10});
      final directory = await Directory.systemTemp.createTemp(
        'vision-settings-test-',
      );
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => directory.path);
      addTearDown(() async {
        messenger.setMockMethodCallHandler(channel, null);
        await directory.delete(recursive: true);
      });

      final store = LocalLearningStore();
      final grade = await store.loadSelectedClass();
      await store.recordAnswerCounts(
        classNumber: grade,
        subject: 'Math',
        chapter: 'Real Numbers',
        correctCount: 3,
        incorrectCount: 2,
      );
      await store.recordMistakes(grade, ['q1', 'q2']);
      await store.saveBookmarks(grade, {'q1'});
      await store.writeRecord(grade, 'progress', {'test': true});
      await store.appendHistory(grade, {'type': 'quiz_attempt'});

      expect(
        (await store.readRecord(grade, 'statistics'))['totalAttempted'],
        5,
      );
      expect((await store.readRecord(grade, 'mistakes'))['counts'], {
        'q1': 1,
        'q2': 1,
      });
      final bytesBefore = await store.storageBytes(grade);
      for (final record in [
        'practice_history',
        'bookmarks',
        'progress',
        'mistakes',
      ]) {
        expect(await store.readRecord(grade, record), isNotEmpty);
        await store.clearRecord(grade, record);
        expect(await store.readRecord(grade, record), isEmpty);
      }
      expect(await store.storageBytes(grade), lessThan(bytesBefore));
      expect(await store.readRecord(grade, 'statistics'), isNotEmpty);

      await store.resetLearningData(grade);
      expect(await store.storageBytes(grade), 0);
    },
  );

  test(
    'legacy account preferences remain readable and new saves use the UID',
    () async {
      const uid = 'vision_class_offline';
      const legacyKeySuffix = "Instance of 'Future<String>'";
      SharedPreferences.setMockInitialValues({
        'offline_uid': uid,
        'settings.$legacyKeySuffix': '{"theme":"dark"}',
        'account.$legacyKeySuffix': '{"displayName":"Legacy Student"}',
      });
      final store = LocalLearningStore();
      final prefs = await SharedPreferences.getInstance();

      expect((await store.loadSettings())['theme'], 'dark');
      expect(
        (await store.loadCachedAccountProfile())?['displayName'],
        'Legacy Student',
      );

      await store.saveSettings({'theme': 'light'});
      await store.cacheAccountProfile({'displayName': 'Updated Student'});

      expect(prefs.getString('settings.$uid'), '{"theme":"light"}');
      expect(
        prefs.getString('account.$uid'),
        '{"displayName":"Updated Student"}',
      );
      expect((await store.loadSettings())['theme'], 'light');
      expect(
        (await store.loadCachedAccountProfile())?['displayName'],
        'Updated Student',
      );

      await prefs.setString('offline_uid', 'another-user');
      expect((await store.loadSettings())['theme'], 'system');
      expect(await store.loadCachedAccountProfile(), isNull);
    },
  );
}

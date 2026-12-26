import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vision_class/services/local_learning_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

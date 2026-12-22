import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'design_system/theme_controller.dart';
import 'services/local_learning_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseAuth.instance.authStateChanges().listen((user) async {
    final controller = VisionThemeController.instance;
    if (user == null) {
      controller.applyPreferences(LocalLearningStore.defaultSettings);
      return;
    }
    try {
      final settings = await LocalLearningStore().loadSettings();
      if (FirebaseAuth.instance.currentUser?.uid == user.uid) {
        controller.applyPreferences(settings);
      }
    } catch (_) {
      // Keep the active theme if local preferences cannot be read.
    }
  });
  runApp(const VisionClassApp());
}

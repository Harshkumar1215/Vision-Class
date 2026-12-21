import 'package:material_ui/material_ui.dart';

import 'auth/auth_gate.dart';
import 'design_system/theme_controller.dart';
import 'design_system/vision_theme.dart';
import 'layout/blueprint_screen.dart';
import 'layout/screen_catalog.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/teacher_login_screen.dart';
import 'screens/local_learning_records_screen.dart';
import 'connectivity/mandatory_connectivity_gate.dart';

class VisionClassApp extends StatelessWidget {
  const VisionClassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: VisionThemeController.instance,
      builder: (context, themeMode, _) => MaterialApp(
        title: 'Vision Class',
        debugShowCheckedModeBanner: false,
        theme: VisionTheme.light,
        darkTheme: VisionTheme.dark,
        themeMode: themeMode,
        builder: (context, child) =>
            MandatoryConnectivityGate(child: child ?? const SizedBox.shrink()),
        home: AuthGate(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/forgot-password': (_) => const ForgotPasswordScreen(),
          '/teacher-login': (_) => const TeacherLoginScreen(),
          '/profile': (_) => ProfileScreen(),
          '/edit-profile': (_) => const EditProfileScreen(),
          '/settings': (_) => const SettingsScreen(),
          for (final screen in allScreens)
            screen.route: (_) => BlueprintScreen(spec: screen),
          '/student/bookmarks': (_) => const LocalLearningRecordsScreen(
            title: 'Bookmarked Questions',
            recordName: 'bookmarks',
          ),
          '/student/incorrect-practice': (_) =>
              const LocalLearningRecordsScreen(
                title: 'Mistake Revision',
                recordName: 'mistakes',
              ),
          '/student/practice-history': (_) => const LocalLearningRecordsScreen(
            title: 'Practice History',
            recordName: 'practice_history',
          ),
          '/student/progress': (_) => const LocalLearningRecordsScreen(
            title: 'Offline Progress',
            recordName: 'statistics',
          ),
          '/student/subject-performance': (_) =>
              const LocalLearningRecordsScreen(
                title: 'Subject Performance',
                recordName: 'statistics',
              ),
        },
      ),
    );
  }
}

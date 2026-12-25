import 'package:material_ui/material_ui.dart';

import 'design_system/theme_controller.dart';
import 'design_system/vision_theme.dart';
import 'layout/blueprint_screen.dart';
import 'layout/screen_catalog.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/local_learning_records_screen.dart';
import 'screens/practice/practice_collections_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/all_subjects_screen.dart';
import 'screens/offline_feature_screens.dart';
import 'navigation/student_navigation_shell.dart';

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
        builder: (context, child) => ValueListenableBuilder<bool>(
          valueListenable: VisionThemeController.instance.reducedMotion,
          child: child ?? const SizedBox.shrink(),
          builder: (context, reduced, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                disableAnimations: reduced || media.disableAnimations,
              ),
              child: child!,
            );
          },
        ),
        home: const SplashScreen(),
        routes: {
          '/home': (_) => const StudentNavigationShell(
            selectedClass: 10,
            displayName: 'Student',
          ),
          '/class-selection': (_) => const StudentNavigationShell(
            selectedClass: 10,
            displayName: 'Student',
          ),
          '/student/home': (_) => const StudentNavigationShell(
            selectedClass: 10,
            displayName: 'Student',
          ),
          '/student/subjects': (_) =>
              const AllSubjectsScreen(selectedClass: 10),
          '/student/daily-challenge': (_) => const DailyChallengeScreen(),
          '/student/exam-pattern': (_) => const ExamPatternScreen(),
          '/student/mock-tests': (_) => const MockTestScreen(),
          '/profile': (_) => ProfileScreen(),
          '/edit-profile': (_) => const EditProfileScreen(),
          '/settings': (_) => const SettingsScreen(),
          for (final screen in allScreens)
            screen.route: (_) => BlueprintScreen(spec: screen),
          '/student/subject-sets': (_) =>
              const PracticeCollectionsScreen(title: 'Subject Practice Sets'),
          '/student/bookmarks': (_) => const PracticeCollectionsScreen(
            title: 'Bookmarked Questions',
            record: 'bookmarks',
          ),
          '/student/incorrect-practice': (_) => const PracticeCollectionsScreen(
            title: 'Mistake Revision',
            record: 'mistakes',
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
                bySubject: true,
              ),
          '/student/exam-history': (_) => const LocalLearningRecordsScreen(
            title: 'Examination History',
            recordName: 'exam_history',
          ),
        },
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../design_system/vision_feedback.dart';

import 'student_home_page.dart';
import 'math_chapter_list_screen.dart';
import 'science_chapter_list_screen.dart';
import 'hindi_chapter_list_screen.dart';
import 'english_chapter_list_screen.dart';
import 'sanskrit_chapter_list_screen.dart';
import 'social_studies_subject_screen.dart';

class StudentHomeScreen extends StatelessWidget {
  const StudentHomeScreen({
    super.key,
    required this.selectedClass,
    required this.displayName,
    this.onTabSelected,
  });

  final int selectedClass;
  final String displayName;
  final ValueChanged<String>? onTabSelected;

  @override
  Widget build(BuildContext context) {
    return StudentHomePage(
      studentName: displayName,
      initialClass: selectedClass,
      onSubjectTap: (classNum, subject) {
        if (subject.id == 'mathematics') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MathChapterListScreen(selectedClass: classNum),
            ),
          );
        } else if (subject.id == 'science') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ScienceChapterListScreen(selectedClass: classNum),
            ),
          );
        } else if (subject.id == 'hindi') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HindiChapterListScreen(selectedClass: classNum),
            ),
          );
        } else if (subject.id == 'english') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EnglishChapterListScreen()),
          );
        } else if (subject.id == 'sanskrit' && classNum == 10) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const SanskritChapterListScreen(),
            ),
          );
        } else if ({
          'history',
          'geography',
          'civics',
          'economics',
          'disaster_management',
        }.contains(subject.id)) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SocialStudiesSubjectScreen(
                title: subject.name,
                hindiTitle: subject.hindiName,
              ),
            ),
          );
        } else {
          showVisionMessage(
            context,
            SnackBar(
              content: Text(
                'Class $classNum ${subject.name} practice is being prepared.',
              ),
            ),
          );
        }
      },
      onNavigationTap: (tabId) {
        if (onTabSelected != null) {
          onTabSelected!(tabId);
        } else {
          if (tabId == 'settings') {
            Navigator.pushNamed(context, '/settings');
          } else if (tabId == 'practice') {
            Navigator.pushNamed(context, '/student/subjects');
          }
        }
      },
      onNotificationTap: () {
        showVisionMessage(
          context,
          const SnackBar(content: Text('No new notifications.')),
        );
      },
    );
  }
}

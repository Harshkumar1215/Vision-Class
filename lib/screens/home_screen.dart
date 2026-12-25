import 'package:material_ui/material_ui.dart';

import '../design_system/vision_feedback.dart';

import 'student_home_page.dart';
import 'math_chapter_list_screen.dart';
import 'science_chapter_list_screen.dart';
import 'hindi_chapter_list_screen.dart';
import 'social_science_outline_screen.dart';
import 'practice/grammar_curriculum_screen.dart';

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
        } else if (subject.id == 'social_science' && classNum < 10) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  SocialScienceOutlineScreen(selectedClass: classNum),
            ),
          );
        } else if (subject.id == 'english') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => GrammarCurriculumScreen(
                selectedClass: classNum,
                curriculum: GrammarCurriculum.english,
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
          if (tabId == 'profile') {
            Navigator.pushNamed(context, '/profile');
          } else if (tabId == 'practice') {
            Navigator.pushNamed(context, '/student/subjects');
          } else if (tabId == 'test') {
            Navigator.pushNamed(context, '/student/exams');
          } else if (tabId == 'progress') {
            Navigator.pushNamed(context, '/student/progress');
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

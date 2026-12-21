import 'package:material_ui/material_ui.dart';

abstract final class VisionIcons {
  static IconData forSubject(String subjectId) {
    return switch (subjectId.toLowerCase()) {
      'mathematics' || 'math' => Icons.calculate_outlined,
      'science' => Icons.science_outlined,
      'social_science' || 'social science' => Icons.public_outlined,
      'hindi' => Icons.menu_book_outlined,
      'english' => Icons.translate_outlined,
      'sanskrit' => Icons.auto_stories_outlined,
      _ => Icons.school_outlined,
    };
  }

  static const examination = Icons.assignment_outlined;
  static const leaderboard = Icons.emoji_events_outlined;
  static const progress = Icons.insights_outlined;
}

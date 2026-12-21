import 'package:material_ui/material_ui.dart';

import 'math_chapter_list_screen.dart';
import 'science_chapter_list_screen.dart';
import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';

class SubjectDetailRouter extends StatelessWidget {
  const SubjectDetailRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    String subjectId = 'math';
    String subjectName = 'Mathematics';
    int selectedClass = 0;

    if (args is Map) {
      subjectId =
          (args['id'] as String? ?? args['subjectId'] as String? ?? 'math')
              .toLowerCase();
      subjectName = args['name'] as String? ?? 'Subject';
      selectedClass = args['selectedClass'] as int? ?? 0;
    } else if (args is String) {
      subjectId = args.toLowerCase();
    }

    if (subjectId.contains('science') ||
        subjectName.toLowerCase().contains('science') ||
        subjectName.contains('विज्ञान')) {
      return ScienceChapterListScreen(selectedClass: selectedClass);
    } else if (subjectId.contains('math') ||
        subjectName.toLowerCase().contains('math') ||
        subjectName.contains('गणित')) {
      return MathChapterListScreen(selectedClass: selectedClass);
    }

    // Default or fallback to Math / Science selection if generic
    return Scaffold(
      appBar: AppBar(title: Text(subjectName)),
      body: VisionScreenBody(
        children: [
          VisionPremiumBanner(
            title: subjectName,
            description: 'Explore chapters and practice sets for Bihar Board.',
            icon: Icons.menu_book_rounded,
          ),
          const SizedBox(height: VisionSpacing.section),
          VisionCard(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MathChapterListScreen(selectedClass: selectedClass),
                ),
              );
            },
            child: const Row(
              children: [
                Icon(
                  Icons.calculate_outlined,
                  color: VisionColors.royalBlue,
                  size: 32,
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Open Mathematics (7,500 MCQs)',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '15 Chapters · 10 Sets per chapter',
                        style: TextStyle(
                          color: VisionColors.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right),
              ],
            ),
          ),
          const SizedBox(height: VisionSpacing.item),
          VisionCard(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ScienceChapterListScreen(selectedClass: selectedClass),
                ),
              );
            },
            child: const Row(
              children: [
                Icon(
                  Icons.science_outlined,
                  color: VisionColors.emeraldGreen,
                  size: 32,
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Open Science (8,000 MCQs)',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '16 Chapters · 10 Sets per chapter',
                        style: TextStyle(
                          color: VisionColors.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

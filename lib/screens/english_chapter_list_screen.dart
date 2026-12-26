import 'package:material_ui/material_ui.dart';

import '../data/class_10/english/english_chapters.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';

class EnglishChapterListScreen extends StatelessWidget {
  const EnglishChapterListScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('English Literature')),
    body: VisionScreenBody(
      children: [
        for (final section in class10EnglishChapters.entries) ...[
          VisionSectionTitle(section.key),
          const SizedBox(height: VisionSpacing.item),
          for (final (index, title) in section.value.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: VisionSpacing.item),
              child: VisionCard(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text(title),
                ),
              ),
            ),
          const SizedBox(height: VisionSpacing.section),
        ],
      ],
    ),
  );
}

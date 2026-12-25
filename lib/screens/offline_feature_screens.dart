import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';

class DailyChallengeScreen extends StatelessWidget {
  const DailyChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('दैनिक चुनौती')),
    body: VisionScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'हर दिन 20 प्रश्न',
          description: 'रोज़ अभ्यास करें और अपनी तैयारी मजबूत बनाएं।',
          icon: Icons.bolt_rounded,
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('इस सप्ताह की चुनौती'),
        const SizedBox(height: VisionSpacing.item),
        for (final day in const ['सो', 'मं', 'बु', 'गु', 'शु', 'श', 'र'])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: VisionCard(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: day == 'मं'
                      ? VisionColors.goldenYellow
                      : VisionColors.lightBlue,
                  foregroundColor: VisionColors.royalBlue,
                  child: Text(day),
                ),
                title: Text(day == 'मं' ? 'आज की चुनौती' : '$day की चुनौती'),
                subtitle: const Text('20 मिश्रित प्रश्न'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.pushNamed(context, '/student/subject-sets'),
              ),
            ),
          ),
      ],
    ),
  );
}

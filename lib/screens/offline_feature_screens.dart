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
                onTap: () => Navigator.pushNamed(
                  context,
                  '/student/subject-sets',
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class ExamPatternScreen extends StatelessWidget {
  const ExamPatternScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('बिहार बोर्ड परीक्षा पैटर्न')),
    body: VisionScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'कक्षा 10वीं परीक्षा पैटर्न',
          description: 'बिहार बोर्ड की परीक्षा संरचना और विषयवार अंक योजना।',
          icon: Icons.article_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('परीक्षा की मुख्य जानकारी'),
        const SizedBox(height: VisionSpacing.item),
        const VisionCard(
          child: Column(
            crossAxisSpacing: 0,
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.quiz_outlined),
                title: Text('वस्तुनिष्ठ प्रश्न'),
                subtitle: Text('प्रत्येक विषय का मॉडल पैटर्न'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.timer_outlined),
                title: Text('निर्धारित समय'),
                subtitle: Text('आधिकारिक प्रश्नपत्र के अनुसार'),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.offline_bolt_outlined),
                title: Text('पूर्णतः ऑफलाइन अभ्यास'),
                subtitle: Text('इंटरनेट के बिना भी अभ्यास उपलब्ध'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

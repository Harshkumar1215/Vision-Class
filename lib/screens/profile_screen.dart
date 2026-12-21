import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/auth_service.dart';
import '../services/local_learning_store.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});
  final LocalLearningStore local = LocalLearningStore();
  final AuthService auth = AuthService();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Student Profile')),
    body: FutureBuilder<Map<String, dynamic>?>(
      future: local.loadCachedAccountProfile(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final profile = snapshot.data ?? <String, dynamic>{};
        final displayName = profile['displayName'] as String? ?? 'Student';
        final selectedClass = profile['selectedClass'] ?? '-';
        final email =
            profile['email'] as String? ?? auth.currentUser?.email ?? '';
        final isVerified = auth.currentUser?.emailVerified ?? false;

        return ListView(
          padding: const EdgeInsets.all(VisionSpacing.screen),
          children: [
            Container(
              padding: const EdgeInsets.all(VisionSpacing.card),
              decoration: BoxDecoration(
                gradient: VisionColors.premiumGradient,
                borderRadius: BorderRadius.circular(VisionSpacing.bannerRadius),
                boxShadow: [
                  BoxShadow(
                    color: VisionColors.deepNavy.withValues(alpha: 0.15),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: VisionColors.white,
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: VisionColors.royalBlue,
                      child: Icon(
                        Icons.person,
                        size: 44,
                        color: VisionColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: VisionSpacing.item),
                  Text(
                    displayName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: VisionColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      VisionBadge(
                        label: 'Class $selectedClass · Bihar Board',
                        color: VisionColors.goldenYellow,
                        textColor: VisionColors.deepNavy,
                      ),
                      if (isVerified) ...[
                        const SizedBox(width: 8),
                        const VisionBadge(
                          label: 'Verified',
                          color: VisionColors.emeraldGreen,
                          textColor: VisionColors.white,
                          icon: Icons.check_circle_outline,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    email,
                    style: TextStyle(
                      color: VisionColors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: VisionSpacing.section),
            const VisionSectionTitle('Account & Management'),
            const SizedBox(height: VisionSpacing.item),
            _ProfileOptionTile(
              icon: Icons.edit_outlined,
              title: 'Edit Profile',
              subtitle: 'Update your display name and school details',
              onTap: () => Navigator.pushNamed(context, '/edit-profile'),
            ),
            _ProfileOptionTile(
              icon: Icons.bookmark_border_outlined,
              title: 'Bookmarked Questions',
              subtitle: 'Access your saved revision questions',
              onTap: () => Navigator.pushNamed(context, '/student/bookmarks'),
            ),
            _ProfileOptionTile(
              icon: Icons.history_outlined,
              title: 'Practice History',
              subtitle: 'Review past chapter and subject practice sessions',
              onTap: () =>
                  Navigator.pushNamed(context, '/student/practice-history'),
            ),
            _ProfileOptionTile(
              icon: Icons.assessment_outlined,
              title: 'Examination History',
              subtitle: 'View scores, ranks and test certificates',
              onTap: () =>
                  Navigator.pushNamed(context, '/student/exam-history'),
            ),
            _ProfileOptionTile(
              icon: Icons.emoji_events_outlined,
              title: 'Achievements & Badges',
              subtitle: 'Track your streaks and unlockable badges',
              onTap: () =>
                  Navigator.pushNamed(context, '/student/achievements'),
            ),
            _ProfileOptionTile(
              icon: Icons.settings_outlined,
              title: 'Application Settings',
              subtitle: 'Appearance, sound, vibration & language',
              onTap: () => Navigator.pushNamed(context, '/settings'),
            ),
            _ProfileOptionTile(
              icon: Icons.help_outline,
              title: 'Help & Support',
              subtitle: 'FAQs, examination codes & contact options',
              onTap: () => Navigator.pushNamed(context, '/student/help'),
            ),
            const SizedBox(height: VisionSpacing.section),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: VisionColors.crimsonRed,
                side: const BorderSide(color: VisionColors.crimsonRed),
              ),
              onPressed: auth.logout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout Account'),
            ),
            const SizedBox(height: VisionSpacing.item),
          ],
        );
      },
    ),
  );
}

class _ProfileOptionTile extends StatelessWidget {
  const _ProfileOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: VisionSpacing.small),
    child: VisionCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: VisionColors.royalBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: VisionColors.royalBlue, size: 22),
          ),
          const SizedBox(width: VisionSpacing.item),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: VisionColors.secondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: VisionColors.secondaryText),
        ],
      ),
    ),
  );
}

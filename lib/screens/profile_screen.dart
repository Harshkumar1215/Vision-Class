import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/local_learning_store.dart';

import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});
  final LocalLearningStore local = LocalLearningStore();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final primary = dark ? VisionColors.darkPrimary : VisionColors.oceanBlue;
    final textColor = dark
        ? VisionColors.darkPrimaryText
        : VisionColors.primaryText;
    final secondaryText = dark
        ? VisionColors.darkSecondaryText
        : VisionColors.secondaryText;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: local.loadCachedAccountProfile(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = snapshot.data ?? <String, dynamic>{};
          final displayName = profile['displayName'] as String? ?? 'Student';
          final selectedClass = profile['selectedClass'] ?? '-';
          final email = profile['email'] as String? ?? '';

          return ListView(
            padding: const EdgeInsets.all(VisionSpacing.screen),
            children: [
              Container(
                padding: const EdgeInsets.all(VisionSpacing.card),
                decoration: BoxDecoration(
                  gradient: dark
                      ? const LinearGradient(
                          colors: [
                            VisionColors.darkSecondarySurface,
                            VisionColors.darkCard,
                          ],
                        )
                      : VisionColors.premiumGradient,
                  borderRadius: BorderRadius.circular(
                    VisionSpacing.bannerRadius,
                  ),
                  border: Border.all(
                    color: dark
                        ? VisionColors.darkBorder
                        : VisionColors.cardBorder,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: VisionColors.primaryText.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: dark
                          ? VisionColors.darkSecondarySurface
                          : VisionColors.cardBackground,
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: primary,
                        child: Icon(
                          Icons.person,
                          size: 44,
                          color: dark
                              ? VisionColors.darkBackground
                              : VisionColors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: VisionSpacing.item),
                    Text(
                      displayName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: textColor,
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
                          color: VisionColors.warmGold,
                          textColor: VisionColors.primaryText,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      email,
                      style: TextStyle(color: secondaryText, fontSize: 13),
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
              const SizedBox(height: VisionSpacing.section),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: VisionColors.crimsonRed,
                  side: const BorderSide(color: VisionColors.crimsonRed),
                ),
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove('selected_class');
                  await prefs.remove('class_selected');
                  await prefs.remove('account.offline_user');
                  if (context.mounted) {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  }
                },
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
              color: Theme.of(context).colorScheme.primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
              size: 22,
            ),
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
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    ),
  );
}

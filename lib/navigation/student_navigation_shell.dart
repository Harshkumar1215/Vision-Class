import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../screens/home_screen.dart';
import '../screens/student_home_page.dart';
import '../screens/all_subjects_screen.dart';
import '../screens/exam/exam_information_screens.dart';
import '../services/rewarded_hint_ad_manager.dart';
import '../widgets/settings_ad_placements.dart';

class StudentNavigationShell extends StatefulWidget {
  const StudentNavigationShell({
    super.key,
    required this.selectedClass,
    required this.displayName,
    this.initialIndex = 0,
  });

  final int selectedClass;
  final String displayName;
  final int initialIndex;

  @override
  State<StudentNavigationShell> createState() => _StudentNavigationShellState();
}

class _StudentNavigationShellState extends State<StudentNavigationShell> {
  late int _index = widget.initialIndex.clamp(0, 3);
  late final _visitedTabs = <int>{_index};
  bool _applicationSettingsOpen = false;

  List<Widget> get _pages => [
    StudentHomeScreen(
      selectedClass: widget.selectedClass,
      displayName: widget.displayName,
      onTabSelected: _selectTab,
    ),
    AllSubjectsScreen(selectedClass: widget.selectedClass),
    ExamDashboardScreen(isSelected: _index == 2),
    _ProfileNavigationPage(
      isSelected: _index == 3 && !_applicationSettingsOpen,
      onApplicationSettingsTap: _openApplicationSettings,
    ),
  ];

  Future<void> _openApplicationSettings() async {
    setState(() => _applicationSettingsOpen = true);
    try {
      await Navigator.pushNamed(context, '/settings');
    } finally {
      if (mounted) setState(() => _applicationSettingsOpen = false);
    }
  }

  void _selectTab(String tabId) {
    setState(() {
      _index = switch (tabId) {
        'home' => 0,
        'subjects' => 1,
        'exam' => 2,
        'settings' => 3,
        _ => _index,
      };
      _visitedTabs.add(_index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String currentTabId = 'home';
    if (_index == 1) {
      currentTabId = 'subjects';
    } else if (_index == 2) {
      currentTabId = 'exam';
    } else if (_index == 3) {
      currentTabId = 'settings';
    }

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _index != 0) {
          setState(() {
            _index = 0;
            _visitedTabs.add(0);
          });
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            for (final (index, page) in pages.indexed)
              if (_visitedTabs.contains(index))
                TickerMode(enabled: _index == index, child: page)
              else
                const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: GlassBottomNavigation(
          isDark: isDark,
          isSubjectsVisible: true,
          isTestVisible: true,
          currentTabId: currentTabId,
          onNavigationTap: _selectTab,
        ),
      ),
    );
  }
}

class _ProfileNavigationPage extends StatelessWidget {
  const _ProfileNavigationPage({
    required this.isSelected,
    required this.onApplicationSettingsTap,
  });

  final bool isSelected;
  final VoidCallback onApplicationSettingsTap;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: VisionScreenBody(
      children: [
        _NavigationCardTile(
          title: 'Application Settings',
          subtitle: 'Theme, practice feedback & local data',
          icon: Icons.tune_rounded,
          onTap: onApplicationSettingsTap,
          accentColor: VisionColors.purple,
        ),
        if (isSelected)
          SettingsAdPlacements(
            bannerAdUnitId: AdMobConfiguration.activeSettingsBannerAdUnitId,
            nativeAdUnitId: AdMobConfiguration.activeSettingsNativeAdUnitId,
          ),
      ],
    ),
  );
}

class _NavigationCardTile extends StatelessWidget {
  const _NavigationCardTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    required this.accentColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Color accentColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: VisionSpacing.item),
    child: VisionCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accentColor, size: 24),
          ),
          const SizedBox(width: VisionSpacing.item),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: VisionColors.secondaryText),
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

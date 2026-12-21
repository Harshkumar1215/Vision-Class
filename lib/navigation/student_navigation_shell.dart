import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../screens/home_screen.dart';
import '../screens/student_home_page.dart';
import '../screens/all_subjects_screen.dart';
import '../screens/math_chapter_list_screen.dart';
import '../services/online_test_service.dart';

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
  late int _index = widget.initialIndex;
  bool _showTestTab = false;

  @override
  void initState() {
    super.initState();
    _loadTestVisibility();
  }

  Future<void> _loadTestVisibility() async {
    final visible = await OnlineTestService().hasEligibleVisibleTest(
      widget.selectedClass,
    );
    if (mounted) setState(() => _showTestTab = visible);
  }

  List<Widget> get _pages => [
    StudentHomeScreen(
      selectedClass: widget.selectedClass,
      displayName: widget.displayName,
      onTabSelected: _selectTab,
    ),
    _PracticeNavigationPage(selectedClass: widget.selectedClass),
    if (_showTestTab) const _TestNavigationPage(),
    const _ProgressNavigationPage(),
    _ProfileNavigationPage(
      displayName: widget.displayName,
      selectedClass: widget.selectedClass,
    ),
  ];

  void _selectTab(String tabId) {
    setState(() {
      _index = switch (tabId) {
        'home' => 0,
        'practice' => 1,
        'test' => _showTestTab ? 2 : 1,
        'progress' => _showTestTab ? 3 : 2,
        'profile' => _showTestTab ? 4 : 3,
        _ => _index,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    if (_index >= pages.length) _index = 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String currentTabId = 'home';
    if (_index == 1) {
      currentTabId = 'practice';
    } else if (_index == 2) {
      currentTabId = _showTestTab ? 'test' : 'progress';
    } else if (_index == 3) {
      currentTabId = _showTestTab ? 'progress' : 'profile';
    } else if (_index == 4) {
      currentTabId = 'profile';
    }

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _index != 0) setState(() => _index = 0);
      },
      child: Scaffold(
        body: IndexedStack(index: _index, children: pages),
        bottomNavigationBar: GlassBottomNavigation(
          isDark: isDark,
          isTestVisible: _showTestTab,
          currentTabId: currentTabId,
          onNavigationTap: _selectTab,
        ),
      ),
    );
  }
}

class _PracticeNavigationPage extends StatelessWidget {
  const _PracticeNavigationPage({required this.selectedClass});

  final int selectedClass;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('MCQ Practice Hub'),
      actions: [
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/student/bookmarks'),
          icon: const Icon(Icons.bookmark_outline),
          tooltip: 'Bookmarks',
        ),
      ],
    ),
    body: VisionScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'Chapter & Subject Practice',
          description: 'Untimed practice mode with instant answers, detailed explanations, and offline availability.',
          icon: Icons.menu_book_rounded,
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('Practice Modes'),
        const SizedBox(height: VisionSpacing.item),
        _NavigationCardTile(
          title: 'All Subjects',
          subtitle:
              'Browse Mathematics, Science, Social Science, Hindi & English',
          icon: Icons.grid_view_rounded,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AllSubjectsScreen(selectedClass: selectedClass),
            ),
          ),
          accentColor: VisionColors.royalBlue,
        ),
        _NavigationCardTile(
          title: 'Chapter Practice Sets',
          subtitle: '10 sets per chapter with 50 questions each',
          icon: Icons.auto_stories_outlined,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  MathChapterListScreen(selectedClass: selectedClass),
            ),
          ),
          accentColor: VisionColors.emeraldGreen,
        ),
        const _NavigationCardTile(
          title: 'Subject Practice Sets',
          subtitle: '50 full subject sets with 100 questions per set',
          icon: Icons.library_books_outlined,
          route: '/student/subject-sets',
          accentColor: VisionColors.purple,
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('Revision & Review'),
        const SizedBox(height: VisionSpacing.item),
        const _NavigationCardTile(
          title: 'Incorrect Questions Practice',
          subtitle: 'Target weak areas and practice past missed questions',
          icon: Icons.build_circle_outlined,
          route: '/student/incorrect-practice',
          accentColor: VisionColors.orange,
        ),
        const _NavigationCardTile(
          title: 'Bookmarked Questions',
          subtitle: 'Saved important questions for quick revision',
          icon: Icons.bookmark_added_outlined,
          route: '/student/bookmarks',
          accentColor: VisionColors.goldenYellow,
        ),
        const _NavigationCardTile(
          title: 'Practice History',
          subtitle: 'Review accuracy, attempt counts & completion logs',
          icon: Icons.history_rounded,
          route: '/student/practice-history',
          accentColor: VisionColors.royalBlue,
        ),
      ],
    ),
  );
}

class _TestNavigationPage extends StatelessWidget {
  const _TestNavigationPage();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Examinations')),
    body: VisionScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'Online Examinations',
          description: 'Participate in teacher-created tests using your 6-digit test code with live rankings.',
          icon: Icons.assignment_turned_in_outlined,
        ),
        const SizedBox(height: VisionSpacing.section),
        VisionLiveExamBanner(
          title: 'Join Teacher Test',
          subtitle: 'Enter entry code to start examination',
          onJoin: () => Navigator.pushNamed(context, '/student/test-code'),
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('Test Modules'),
        const SizedBox(height: VisionSpacing.item),
        const _NavigationCardTile(
          title: 'Available Examinations',
          subtitle: 'View active teacher-allocated tests',
          icon: Icons.playlist_add_check_rounded,
          route: '/student/exams',
          accentColor: VisionColors.royalBlue,
        ),
        const _NavigationCardTile(
          title: 'Enter Test Code',
          subtitle: '6-digit examination entry code',
          icon: Icons.pin_outlined,
          route: '/student/test-code',
          accentColor: VisionColors.orange,
        ),
        const _NavigationCardTile(
          title: 'Examination History',
          subtitle: 'Past test scores, ranks & detailed solutions',
          icon: Icons.manage_history_rounded,
          route: '/student/exam-history',
          accentColor: VisionColors.purple,
        ),
        const _NavigationCardTile(
          title: 'Latest Test Result',
          subtitle: 'Score calculation & percentile breakdown',
          icon: Icons.analytics_outlined,
          route: '/student/exam-result',
          accentColor: VisionColors.emeraldGreen,
        ),
        const _NavigationCardTile(
          title: 'Examination Leaderboard',
          subtitle: 'Top rankers & peer comparisons',
          icon: Icons.emoji_events_outlined,
          route: '/student/leaderboard',
          accentColor: VisionColors.goldenYellow,
        ),
      ],
    ),
  );
}

class _ProgressNavigationPage extends StatelessWidget {
  const _ProgressNavigationPage();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Progress Analytics')),
    body: VisionScreenBody(
      children: const [
        VisionPremiumBanner(
          title: 'Academic Analytics',
          description: 'Track learning velocity, accuracy percentage, streak stats, and subject strengths.',
          icon: Icons.insights_rounded,
        ),
        SizedBox(height: VisionSpacing.section),
        VisionSectionTitle('Performance Reports'),
        SizedBox(height: VisionSpacing.item),
        _NavigationCardTile(
          title: 'Progress Dashboard',
          subtitle: 'Overall accuracy, weekly trends & total questions',
          icon: Icons.dashboard_customize_outlined,
          route: '/student/progress',
          accentColor: VisionColors.royalBlue,
        ),
        _NavigationCardTile(
          title: 'Subject Performance',
          subtitle:
              'Detailed breakdown by Mathematics, Science & Social Science',
          icon: Icons.pie_chart_outline_rounded,
          route: '/student/subject-performance',
          accentColor: VisionColors.emeraldGreen,
        ),
        _NavigationCardTile(
          title: 'Practice History',
          subtitle: 'Logs of completed practice sets & accuracy',
          icon: Icons.history_toggle_off_rounded,
          route: '/student/practice-history',
          accentColor: VisionColors.purple,
        ),
        _NavigationCardTile(
          title: 'Examination History',
          subtitle: 'Verified test performance records',
          icon: Icons.assignment_late_outlined,
          route: '/student/exam-history',
          accentColor: VisionColors.orange,
        ),
        _NavigationCardTile(
          title: 'Badges & Achievements',
          subtitle: 'Unlocked milestones and learning streak medals',
          icon: Icons.stars_rounded,
          route: '/student/achievements',
          accentColor: VisionColors.goldenYellow,
        ),
      ],
    ),
  );
}

class _ProfileNavigationPage extends StatelessWidget {
  const _ProfileNavigationPage({
    required this.displayName,
    required this.selectedClass,
  });

  final String displayName;
  final int selectedClass;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profile Overview')),
    body: VisionScreenBody(
      children: [
        Container(
          padding: const EdgeInsets.all(VisionSpacing.card),
          decoration: BoxDecoration(
            gradient: VisionColors.premiumGradient,
            borderRadius: BorderRadius.circular(VisionSpacing.bannerRadius),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: VisionColors.white,
                child: Icon(
                  Icons.person,
                  size: 36,
                  color: VisionColors.royalBlue,
                ),
              ),
              const SizedBox(width: VisionSpacing.item),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: VisionColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    VisionBadge(
                      label: 'Class $selectedClass · Bihar Board',
                      color: VisionColors.goldenYellow,
                      textColor: VisionColors.deepNavy,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('Account Controls'),
        const SizedBox(height: VisionSpacing.item),
        const _NavigationCardTile(
          title: 'Open Full Profile',
          subtitle: 'View email, stats & account management options',
          icon: Icons.account_circle_outlined,
          route: '/profile',
          accentColor: VisionColors.royalBlue,
        ),
        const _NavigationCardTile(
          title: 'Application Settings',
          subtitle: 'Themes, sound, vibration & language preferences',
          icon: Icons.tune_rounded,
          route: '/settings',
          accentColor: VisionColors.purple,
        ),
        const _NavigationCardTile(
          title: 'Help & Support',
          subtitle: 'FAQs, examination code issues & app support',
          icon: Icons.help_outline_rounded,
          route: '/student/help',
          accentColor: VisionColors.emeraldGreen,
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
    this.route,
    this.onTap,
    required this.accentColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? route;
  final VoidCallback? onTap;
  final Color accentColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: VisionSpacing.item),
    child: VisionCard(
      onTap: onTap ?? () => Navigator.pushNamed(context, route!),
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

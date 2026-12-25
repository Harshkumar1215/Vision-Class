import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../screens/home_screen.dart';
import '../screens/student_home_page.dart';
import '../screens/all_subjects_screen.dart';
import '../screens/practice/grammar_curriculum_screen.dart';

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

  @override
  void initState() {
    super.initState();
  }

  List<Widget> get _pages => [
    StudentHomeScreen(
      selectedClass: widget.selectedClass,
      displayName: widget.displayName,
      onTabSelected: _selectTab,
    ),
    AllSubjectsScreen(selectedClass: widget.selectedClass),
    const _TestNavigationPage(),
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
        'subjects' => 1,
        'test' => 2,
        'practice' => 2,
        'progress' => 3,
        'profile' => 4,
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
      currentTabId = 'subjects';
    } else if (_index == 2) {
      currentTabId = 'test';
    } else if (_index == 3) {
      currentTabId = 'progress';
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
          isTestVisible: true,
          isSubjectsVisible: true,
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
              'Browse subjects and chapter practice for Class $selectedClass',
          icon: Icons.grid_view_rounded,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AllSubjectsScreen(selectedClass: selectedClass),
            ),
          ),
          accentColor: VisionColors.royalBlue,
        ),
        const SizedBox(height: VisionSpacing.section),
        const _NavigationCardTile(
          title: 'Subject Practice Sets',
          subtitle: 'Practice questions across chapters in one subject',
          icon: Icons.library_books_outlined,
          route: '/student/subject-sets',
          accentColor: VisionColors.purple,
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('Grammar'),
        const SizedBox(height: VisionSpacing.item),
        for (final curriculum in GrammarCurriculum.values)
          _NavigationCardTile(
            title: curriculum.title,
            subtitle: 'Shared topics for Classes 8, 9 and 10',
            icon: Icons.translate_outlined,
            accentColor: VisionColors.royalBlue,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GrammarCurriculumScreen(
                  selectedClass: selectedClass,
                  curriculum: curriculum,
                ),
              ),
            ),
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
    appBar: AppBar(title: const Text('बोर्ड परीक्षा')),
    body: VisionScreenBody(
      children: [
        const VisionPremiumBanner(
          title: 'बोर्ड परीक्षा की तैयारी',
          description:
              'विषयवार पूर्ण पाठ्यक्रम मॉक टेस्ट, परीक्षा पैटर्न और परिणाम समीक्षा - पूरी तरह ऑफलाइन।',
          icon: Icons.assignment_turned_in_rounded,
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('विषयवार मॉक टेस्ट'),
        const SizedBox(height: VisionSpacing.item),
        const _NavigationCardTile(
          title: 'गणित — संपूर्ण मॉक टेस्ट',
          subtitle: 'पूरे पाठ्यक्रम के 100 प्रश्न • 90 मिनट',
          icon: Icons.calculate_rounded,
          route: '/student/mock-tests',
          accentColor: VisionColors.royalBlue,
        ),
        const _NavigationCardTile(
          title: 'विज्ञान — संपूर्ण मॉक टेस्ट',
          subtitle: 'बोर्ड परीक्षा पैटर्न के अनुसार',
          icon: Icons.science_rounded,
          route: '/student/mock-tests',
          accentColor: VisionColors.emeraldGreen,
        ),
        const _NavigationCardTile(
          title: 'सामाजिक विज्ञान — मॉक टेस्ट',
          subtitle: 'इतिहास, भूगोल, नागरिक शास्त्र और अर्थशास्त्र',
          icon: Icons.public_rounded,
          route: '/student/mock-tests',
          accentColor: VisionColors.goldenYellow,
        ),
        const _NavigationCardTile(
          title: 'हिंदी — संपूर्ण मॉक टेस्ट',
          subtitle: 'व्याकरण और पाठ्यक्रम आधारित प्रश्न',
          icon: Icons.translate_rounded,
          route: '/student/mock-tests',
          accentColor: VisionColors.crimsonRed,
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('परीक्षा सुविधाएं'),
        const SizedBox(height: VisionSpacing.item),
        const _NavigationCardTile(
          title: 'परीक्षा इतिहास',
          subtitle: 'पिछले मॉक टेस्ट के अंक और समीक्षा',
          icon: Icons.manage_history_rounded,
          route: '/student/exam-history',
          accentColor: VisionColors.purple,
        ),
        const _NavigationCardTile(
          title: 'परीक्षा पैटर्न',
          subtitle: 'विषयवार परीक्षा संरचना और अंक योजना',
          icon: Icons.article_outlined,
          route: '/student/exam-pattern',
          accentColor: VisionColors.orange,
        ),
        const _NavigationCardTile(
          title: 'नवीनतम परिणाम',
          subtitle: 'अंक, प्रतिशत और उत्तर समीक्षा',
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
          description: 'Track practice accuracy and review your results.',
          icon: Icons.insights_rounded,
        ),
        SizedBox(height: VisionSpacing.section),
        VisionSectionTitle('Performance Reports'),
        SizedBox(height: VisionSpacing.item),
        _NavigationCardTile(
          title: 'Progress Dashboard',
          subtitle: 'Overall accuracy and answer totals',
          icon: Icons.dashboard_customize_outlined,
          route: '/student/progress',
          accentColor: VisionColors.royalBlue,
        ),
        _NavigationCardTile(
          title: 'Subject Performance',
          subtitle: 'Accuracy and answer totals for each practiced subject',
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
    appBar: AppBar(title: const Text('Settings')),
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
          title: 'Profile',
          subtitle: 'View and edit your account details',
          icon: Icons.account_circle_outlined,
          route: '/profile',
          accentColor: VisionColors.royalBlue,
        ),
        const _NavigationCardTile(
          title: 'Application Settings',
          subtitle: 'Theme, practice feedback & local data',
          icon: Icons.tune_rounded,
          route: '/settings',
          accentColor: VisionColors.purple,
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

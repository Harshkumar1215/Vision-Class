import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/auth_service.dart';

class AdminNavigationShell extends StatefulWidget {
  const AdminNavigationShell({super.key});

  @override
  State<AdminNavigationShell> createState() => _AdminNavigationShellState();
}

class _AdminNavigationShellState extends State<AdminNavigationShell> {
  int _index = 0;
  final _auth = AuthService();

  static const _items = [
    _AdminItem('Dashboard', Icons.dashboard_outlined, Icons.dashboard, '/admin/dashboard'),
    _AdminItem('Create Test', Icons.add_box_outlined, Icons.add_box, '/admin/test-basic'),
    _AdminItem('My Tests', Icons.assignment_outlined, Icons.assignment, '/admin/tests'),
    _AdminItem('Results', Icons.analytics_outlined, Icons.analytics, '/admin/results'),
    _AdminItem('Question Bank', Icons.menu_book_outlined, Icons.menu_book, '/admin/question-bank'),
    _AdminItem('Settings', Icons.settings_outlined, Icons.settings, '/admin/settings'),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 850;
      final page = _AdminSection(item: _items[_index]);
      if (wide) {
        return Scaffold(
          body: Row(
            children: [
              Container(
                width: 240,
                color: VisionColors.deepNavy,
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.admin_panel_settings, color: VisionColors.goldenYellow, size: 32),
                        SizedBox(width: 8),
                        Text(
                          'Vision Admin',
                          style: TextStyle(
                            color: VisionColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const VisionBadge(
                      label: 'Educator Portal',
                      color: VisionColors.purple,
                      textColor: VisionColors.white,
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        children: [
                          for (var i = 0; i < _items.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                tileColor: _index == i ? VisionColors.royalBlue : Colors.transparent,
                                leading: Icon(
                                  _index == i ? _items[i].selectedIcon : _items[i].icon,
                                  color: VisionColors.white,
                                ),
                                title: Text(
                                  _items[i].label,
                                  style: const TextStyle(
                                    color: VisionColors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                onTap: () => setState(() => _index = i),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: VisionColors.white,
                          side: const BorderSide(color: Colors.white54),
                        ),
                        onPressed: () {
                          _auth.logout();
                          Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
                        },
                        icon: const Icon(Icons.logout, size: 16),
                        label: const Text('Logout'),
                      ),
                    ),
                  ],
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: page),
            ],
          ),
        );
      }
      return Scaffold(
        appBar: AppBar(
          title: Text(_items[_index].label),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                _auth.logout();
                Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
              },
            ),
          ],
        ),
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(gradient: VisionColors.premiumGradient),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: const [
                    Icon(Icons.admin_panel_settings, color: VisionColors.goldenYellow, size: 36),
                    SizedBox(height: 8),
                    Text(
                      'Vision Class Admin',
                      style: TextStyle(color: VisionColors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Teacher Portal & Examination Builder',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              for (var i = 0; i < _items.length; i++)
                ListTile(
                  leading: Icon(_items[i].icon),
                  title: Text(_items[i].label),
                  selected: i == _index,
                  onTap: () {
                    setState(() => _index = i);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
        body: page,
      );
    },
  );
}

class _AdminSection extends StatelessWidget {
  const _AdminSection({required this.item});
  final _AdminItem item;

  @override
  Widget build(BuildContext context) => VisionScreenBody(
    children: [
      VisionPremiumBanner(
        title: '${item.label} Module',
        description: 'Manage Bihar Board Class 8, 9, 10 examinations and student performance analytics.',
        icon: item.icon,
      ),
      const SizedBox(height: VisionSpacing.section),
      if (item.label == 'Dashboard') ...[
        const VisionSectionTitle('Overview Statistics'),
        const SizedBox(height: VisionSpacing.item),
        const Row(
          children: [
            VisionStatCard(value: '12', label: 'Total Tests', icon: Icons.assignment, accentColor: VisionColors.royalBlue),
            SizedBox(width: VisionSpacing.small),
            VisionStatCard(value: '3', label: 'Active Tests', icon: Icons.sensors, accentColor: VisionColors.orange),
            SizedBox(width: VisionSpacing.small),
            VisionStatCard(value: '450', label: 'Participants', icon: Icons.group, accentColor: VisionColors.emeraldGreen),
          ],
        ),
        const SizedBox(height: VisionSpacing.section),
        const VisionSectionTitle('Quick Actions'),
        const SizedBox(height: VisionSpacing.item),
        VisionCard(
          onTap: () => Navigator.pushNamed(context, '/admin/test-basic'),
          child: const Row(
            children: [
              Icon(Icons.add_box_outlined, color: VisionColors.royalBlue, size: 28),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Create Custom Examination', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('Select from 15,000+ inbuilt MCQs and generate unique test code', style: TextStyle(fontSize: 12, color: VisionColors.secondaryText)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right),
            ],
          ),
        ),
      ] else ...[
        VisionSectionTitle(item.label),
        const SizedBox(height: VisionSpacing.item),
        VisionCard(
          onTap: () => Navigator.pushNamed(context, item.route),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: VisionColors.purple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, color: VisionColors.purple, size: 28),
              ),
              const SizedBox(width: VisionSpacing.item),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Open ${item.label} Manager',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Access full screen view and management panel',
                      style: TextStyle(color: VisionColors.secondaryText, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ],
    ],
  );
}

class _AdminItem {
  const _AdminItem(this.label, this.icon, this.selectedIcon, this.route);
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;
}


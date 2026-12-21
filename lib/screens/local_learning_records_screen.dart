import 'package:material_ui/material_ui.dart';

import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/local_learning_store.dart';

class LocalLearningRecordsScreen extends StatelessWidget {
  const LocalLearningRecordsScreen({
    super.key,
    required this.title,
    required this.recordName,
  });

  final String title;
  final String recordName;

  @override
  Widget build(BuildContext context) {
    final store = LocalLearningStore();
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: store.loadCachedAccountProfile(),
        builder: (context, profileSnapshot) {
          final classNumber = profileSnapshot.data?['selectedClass'];
          if (profileSnapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (classNumber is! int) {
            return const Center(child: Text('Registered class unavailable.'));
          }
          return FutureBuilder<Map<String, dynamic>>(
            future: store.readRecord(classNumber, recordName),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = snapshot.data ?? const <String, dynamic>{};
              return VisionScreenBody(
                children: [
                  VisionPremiumBanner(
                    title: title,
                    description:
                        'Class $classNumber · Stored privately on this device',
                    icon: _icon,
                  ),
                  const SizedBox(height: VisionSpacing.section),
                  if (data.isEmpty)
                    const VisionCard(
                      child: ListTile(
                        leading: Icon(Icons.inbox_outlined),
                        title: Text('No local records yet'),
                        subtitle: Text(
                          'Your offline learning activity will appear here.',
                        ),
                      ),
                    )
                  else
                    ..._buildItems(data),
                ],
              );
            },
          );
        },
      ),
    );
  }

  IconData get _icon => switch (recordName) {
    'bookmarks' => Icons.bookmark_outline,
    'mistakes' => Icons.replay_circle_filled_outlined,
    'practice_history' => Icons.history_rounded,
    'statistics' => Icons.insights_rounded,
    _ => Icons.auto_graph_rounded,
  };

  List<Widget> _buildItems(Map<String, dynamic> data) {
    if (recordName == 'bookmarks') {
      final ids = (data['questionIds'] as List? ?? const []);
      return ids
          .map(
            (id) => _tile(
              title: '$id',
              subtitle: 'Bookmarked question ID',
              icon: Icons.bookmark,
            ),
          )
          .toList();
    }
    if (recordName == 'practice_history') {
      final items = data['items'] as List? ?? const [];
      return items.map((raw) {
        final item = Map<String, dynamic>.from(raw as Map);
        return _tile(
          title: '${item['subject']} · Set ${item['setNumber']}',
          subtitle:
              '${item['correct']}/${item['total']} correct · ${item['completedAt'] ?? ''}',
          icon: Icons.checklist_rounded,
        );
      }).toList();
    }
    if (recordName == 'mistakes') {
      final counts = data['counts'] is Map
          ? Map<String, dynamic>.from(data['counts'] as Map)
          : const <String, dynamic>{};
      return counts.entries
          .map(
            (entry) => _tile(
              title: entry.key,
              subtitle: '${entry.value} incorrect attempt(s)',
              icon: Icons.error_outline,
            ),
          )
          .toList();
    }
    return data.entries
        .where((entry) => entry.value is! Map && entry.value is! List)
        .map(
          (entry) => _tile(
            title: _label(entry.key),
            subtitle: '${entry.value}',
            icon: Icons.analytics_outlined,
          ),
        )
        .toList();
  }

  Widget _tile({
    required String title,
    required String subtitle,
    required IconData icon,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: VisionSpacing.item),
    child: VisionCard(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    ),
  );

  String _label(String value) => value
      .replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(1)}')
      .trim();
}

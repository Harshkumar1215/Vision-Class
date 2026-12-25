import 'package:material_ui/material_ui.dart';

import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import '../services/local_learning_store.dart';

class LocalLearningRecordsScreen extends StatelessWidget {
  const LocalLearningRecordsScreen({
    super.key,
    required this.title,
    required this.recordName,
    this.bySubject = false,
  });

  final String title;
  final String recordName;
  final bool bySubject;

  @override
  Widget build(BuildContext context) {
    final store = LocalLearningStore();
    if (recordName == 'exam_history') {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: VisionScreenBody(
          children: [
            const VisionPremiumBanner(
              title: 'Examination Results',
              description: 'Review your published examination results here.',
              icon: Icons.assignment_outlined,
            ),
            const SizedBox(height: VisionSpacing.section),
            _tile(
              title: 'Examination history unavailable',
              subtitle: 'Online result history is not connected yet.',
              icon: Icons.info_outline,
            ),
          ],
        ),
      );
    }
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
              final items = _buildItems(context, data);
              return VisionScreenBody(
                children: [
                  VisionPremiumBanner(
                    title: title,
                    description:
                        'Class $classNumber · Stored privately on this device',
                    icon: _icon,
                  ),
                  const SizedBox(height: VisionSpacing.section),
                  if (snapshot.hasError)
                    const VisionCard(
                      child: ListTile(
                        title: Text('Unable to load saved progress.'),
                      ),
                    )
                  else if (items.isEmpty)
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
                    ...items,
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

  List<Widget> _buildItems(
    BuildContext historyContext,
    Map<String, dynamic> data,
  ) {
    if (recordName == 'statistics') {
      final subjects = data['subjects'];
      if (bySubject) {
        if (subjects is! Map) return [];
        return [
          for (final entry in subjects.entries)
            if (entry.value case final Map stats)
              _scoreCard(
                '${entry.key}',
                _count(stats['attempted']),
                _count(stats['correct']),
                _count(stats['incorrect']),
              ),
        ];
      }
      if (data.isEmpty) return [];
      return [
        _scoreCard(
          'Overall Practice',
          _count(data['totalAttempted']),
          _count(data['totalCorrect']),
          _count(data['totalIncorrect']),
        ),
        if (data['lastOpenedChapter'] case final String chapter)
          _tile(
            title: 'Last practiced chapter',
            subtitle: chapter,
            icon: Icons.menu_book_outlined,
          ),
      ];
    }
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
      return items.whereType<Map>().map((item) {
        final date = DateTime.tryParse('${item['completedAt']}')?.toLocal();
        return Padding(
          padding: const EdgeInsets.only(bottom: VisionSpacing.item),
          child: VisionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: const Icon(Icons.checklist_rounded),
                  title: Text('${item['subject']} · Set ${item['setNumber']}'),
                  subtitle: Text('${item['chapter'] ?? ''}'),
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    Chip(
                      label: Text(
                        '${item['correct']}/${item['total']} correct',
                      ),
                    ),
                    Chip(label: Text('${item['attempted'] ?? 0} attempted')),
                    if (date != null)
                      Chip(
                        label: Text(
                          MaterialLocalizations.of(historyContext)
                              .formatCompactDate(date),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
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

  int _count(Object? value) => value is num ? value.toInt() : 0;

  Widget _scoreCard(String title, int attempted, int correct, int incorrect) {
    final accuracy = attempted > 0
        ? (correct / attempted).clamp(0.0, 1.0).toDouble()
        : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: VisionSpacing.item),
      child: VisionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VisionSectionTitle(title),
            const SizedBox(height: 8),
            Text('Accuracy: ${(accuracy * 100).round()}%'),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: accuracy),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Text('$attempted attempted'),
                Text('$correct correct'),
                Text('$incorrect incorrect'),
              ],
            ),
          ],
        ),
      ),
    );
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

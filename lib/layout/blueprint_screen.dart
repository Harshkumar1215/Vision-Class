import 'package:material_ui/material_ui.dart';

import '../design_system/vision_colors.dart';
import '../design_system/vision_components.dart';
import '../design_system/vision_spacing.dart';
import 'screen_catalog.dart';
import 'screen_spec.dart';

class BlueprintScreen extends StatelessWidget {
  const BlueprintScreen({super.key, required this.spec});
  final ScreenSpec spec;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            VisionBadge(
              label: spec.id,
              color: VisionColors.royalBlue,
              textColor: VisionColors.white,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                spec.title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _showIndex(context),
            icon: const Icon(Icons.grid_view_rounded),
            tooltip: 'All Catalog Screens',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(VisionSpacing.screen),
        children: [
          Container(
            padding: const EdgeInsets.all(VisionSpacing.card),
            decoration: BoxDecoration(
              gradient: VisionColors.premiumGradient,
              borderRadius: BorderRadius.circular(VisionSpacing.cardRadius),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${spec.id} · ${spec.title}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: VisionColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bihar Board Class 8th, 9th & 10th Spec Blueprint',
                        style: TextStyle(
                          color: VisionColors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.auto_stories_rounded,
                  size: 40,
                  color: VisionColors.goldenYellow,
                ),
              ],
            ),
          ),
          const SizedBox(height: VisionSpacing.section),
          for (final block in spec.blocks) ...[
            _BlockView(block),
            const SizedBox(height: VisionSpacing.section),
          ],
          if (spec.nextRoute != null)
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, spec.nextRoute!),
              child: Text(spec.nextLabel ?? 'Continue to Next Screen'),
            ),
          const SizedBox(height: VisionSpacing.item),
        ],
      ),
    );
  }

  void _showIndex(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, controller) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: VisionColors.secondaryText.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.apps_rounded, color: VisionColors.royalBlue),
                const SizedBox(width: 8),
                Text(
                  'Application Catalog (${allScreens.length} Screens)',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: controller,
              itemCount: allScreens.length,
              itemBuilder: (context, index) {
                final item = allScreens[index];
                return ListTile(
                  leading: VisionBadge(
                    label: item.id,
                    color: VisionColors.lightBlue,
                    textColor: VisionColors.royalBlue,
                  ),
                  title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(item.route, style: const TextStyle(fontSize: 11)),
                  trailing: const Icon(Icons.chevron_right, size: 18),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.pushNamed(context, item.route);
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _BlockView extends StatelessWidget {
  const _BlockView(this.block);
  final LayoutBlock block;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (block.title.isNotEmpty) ...[
        VisionSectionTitle(block.title),
        const SizedBox(height: VisionSpacing.item),
      ],
      switch (block.type) {
        LayoutBlockType.text => VisionCard(
          child: Text(
            block.items.join('\n'),
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
        ),
        LayoutBlockType.fields => VisionCard(
          child: Column(
            children: [
              for (final item in block.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: VisionSpacing.item),
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: item,
                      prefixIcon: const Icon(Icons.edit_note_rounded),
                    ),
                  ),
                ),
            ],
          ),
        ),
        LayoutBlockType.actions => Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in block.items)
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.touch_app_outlined, size: 16),
                label: Text(item),
              ),
          ],
        ),
        LayoutBlockType.grid || LayoutBlockType.stats => GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            for (final item in block.items)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).dividerTheme.color ?? VisionColors.border,
                  ),
                ),
                child: Center(
                  child: Text(
                    item,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ),
          ],
        ),
        LayoutBlockType.tabs => DefaultTabController(
          length: block.items.length,
          child: VisionCard(
            child: TabBar(
              isScrollable: true,
              labelColor: VisionColors.royalBlue,
              unselectedLabelColor: VisionColors.secondaryText,
              tabs: [for (final item in block.items) Tab(text: item)],
            ),
          ),
        ),
        LayoutBlockType.toggles => VisionCard(
          child: Column(
            children: [
              for (final item in block.items)
                SwitchListTile(
                  title: Text(item, style: const TextStyle(fontWeight: FontWeight.w500)),
                  value: false,
                  onChanged: (_) {},
                ),
            ],
          ),
        ),
        LayoutBlockType.list => Column(
          children: [
            for (final item in block.items)
              Padding(
                padding: const EdgeInsets.only(bottom: VisionSpacing.small),
                child: VisionCard(
                  onTap: () {},
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: VisionColors.royalBlue.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.article_outlined,
                          color: VisionColors.royalBlue,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: VisionColors.secondaryText),
                    ],
                  ),
                ),
              ),
          ],
        ),
      },
    ],
  );
}


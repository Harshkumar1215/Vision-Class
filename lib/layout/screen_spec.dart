enum LayoutBlockType { text, fields, actions, list, grid, stats, tabs, toggles }

class LayoutBlock {
  const LayoutBlock(this.title, this.items, {this.type = LayoutBlockType.list});
  final String title;
  final List<String> items;
  final LayoutBlockType type;
}

class ScreenSpec {
  const ScreenSpec({
    required this.id,
    required this.route,
    required this.title,
    required this.blocks,
    this.nextRoute,
    this.nextLabel,
  });
  final String id;
  final String route;
  final String title;
  final List<LayoutBlock> blocks;
  final String? nextRoute;
  final String? nextLabel;
}

LayoutBlock textBlock(String text) =>
    LayoutBlock('', [text], type: LayoutBlockType.text);
LayoutBlock fields(String title, List<String> items) =>
    LayoutBlock(title, items, type: LayoutBlockType.fields);
LayoutBlock actions(String title, List<String> items) =>
    LayoutBlock(title, items, type: LayoutBlockType.actions);
LayoutBlock listBlock(String title, List<String> items) =>
    LayoutBlock(title, items);
LayoutBlock gridBlock(String title, List<String> items) =>
    LayoutBlock(title, items, type: LayoutBlockType.grid);
LayoutBlock stats(String title, List<String> items) =>
    LayoutBlock(title, items, type: LayoutBlockType.stats);
LayoutBlock tabs(String title, List<String> items) =>
    LayoutBlock(title, items, type: LayoutBlockType.tabs);
LayoutBlock toggles(String title, List<String> items) =>
    LayoutBlock(title, items, type: LayoutBlockType.toggles);

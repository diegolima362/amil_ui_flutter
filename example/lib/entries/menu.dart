import '../catalog/entry.dart';
import '../examples/menu_basic.dart';

const menuEntry = Entry(
  id: 'menu',
  name: 'Menu',
  description: 'MenuAnchor. Gathers the actions for an item.',
  group: EntryGroup.overlays,
  examples: [
    Example(title: 'Basic', file: 'menu_basic.dart', child: MenuBasic()),
  ],
);

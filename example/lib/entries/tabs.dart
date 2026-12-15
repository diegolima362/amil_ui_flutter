import '../catalog/entry.dart';
import '../examples/tabs_basic.dart';

const tabsEntry = Entry(
  id: 'tabs',
  name: 'Tabs',
  description: 'TabBar and TabBarView. Switch between parts of one screen.',
  group: EntryGroup.navigation,
  examples: [
    Example(title: 'Basic', file: 'tabs_basic.dart', child: TabsBasic()),
  ],
);

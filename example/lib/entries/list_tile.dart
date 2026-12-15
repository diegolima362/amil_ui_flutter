import '../catalog/entry.dart';
import '../examples/list_tile_basic.dart';

const listTileEntry = Entry(
  id: 'list-tile',
  name: 'List tile',
  description:
      'ListTile. A row with a title, a description and content at each end.',
  group: EntryGroup.content,
  examples: [
    Example(
      title: 'Basic',
      file: 'list_tile_basic.dart',
      child: ListTileBasic(),
    ),
  ],
);

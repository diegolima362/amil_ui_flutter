import '../catalog/entry.dart';
import '../examples/table_basic.dart';

const tableEntry = Entry(
  id: 'table',
  name: 'Table',
  description: 'DataTable. Compares values in rows and columns. On narrow screens it scrolls sideways.',
  group: EntryGroup.content,
  examples: [
    Example(title: 'Basic', file: 'table_basic.dart', child: TableBasic()),
  ],
);

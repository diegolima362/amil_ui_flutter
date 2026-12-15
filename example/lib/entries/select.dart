import '../catalog/entry.dart';
import '../examples/select_basic.dart';
import '../examples/select_states.dart';

const selectEntry = Entry(
  id: 'select',
  name: 'Select',
  description:
      'DropdownMenu. Use it for more than five options or when space is tight.',
  group: EntryGroup.forms,
  examples: [
    Example(title: 'Basic', file: 'select_basic.dart', child: SelectBasic()),
    Example(
      title: 'Error and disabled',
      file: 'select_states.dart',
      child: SelectStates(),
    ),
  ],
);

import '../catalog/entry.dart';
import '../examples/checkbox_basic.dart';
import '../examples/checkbox_disabled.dart';
import '../examples/checkbox_list.dart';

const checkboxEntry = Entry(
  id: 'checkbox',
  name: 'Checkbox',
  description:
      'CheckboxListTile. Use it to accept terms or pick several options.',
  group: EntryGroup.forms,
  examples: [
    Example(
      title: 'Basic',
      file: 'checkbox_basic.dart',
      child: CheckboxBasic(),
    ),
    Example(
      title: 'Multiple options',
      file: 'checkbox_list.dart',
      child: CheckboxList(),
    ),
    Example(
      title: 'Disabled',
      file: 'checkbox_disabled.dart',
      child: CheckboxDisabled(),
    ),
  ],
);

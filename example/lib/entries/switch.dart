import '../catalog/entry.dart';
import '../examples/switch_basic.dart';
import '../examples/switch_disabled.dart';

const switchEntry = Entry(
  id: 'switch',
  name: 'Switch',
  description: 'SwitchListTile. Turns a setting on or off right away.',
  group: EntryGroup.forms,
  examples: [
    Example(title: 'Basic', file: 'switch_basic.dart', child: SwitchBasic()),
    Example(
      title: 'Disabled',
      file: 'switch_disabled.dart',
      child: SwitchDisabled(),
    ),
  ],
);

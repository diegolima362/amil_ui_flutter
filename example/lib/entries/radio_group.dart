import '../catalog/entry.dart';
import '../examples/radio_group_basic.dart';
import '../examples/radio_group_disabled.dart';

const radioGroupEntry = Entry(
  id: 'radio-group',
  name: 'Radio group',
  description: 'RadioGroup and RadioListTile. Use it to pick one of a few visible options.',
  group: EntryGroup.forms,
  examples: [
    Example(
      title: 'Basic',
      description: 'Arrow keys change the option.',
      file: 'radio_group_basic.dart',
      child: RadioGroupBasic(),
    ),
    Example(
      title: 'Disabled',
      file: 'radio_group_disabled.dart',
      child: RadioGroupDisabled(),
    ),
  ],
);

import '../catalog/entry.dart';
import '../examples/text_field_basic.dart';
import '../examples/text_field_form.dart';
import '../examples/text_field_multiline.dart';
import '../examples/text_field_states.dart';

const textFieldEntry = Entry(
  id: 'text-field',
  name: 'Text field',
  description:
      'TextField and TextFormField. Use them for data people need to type.',
  group: EntryGroup.forms,
  examples: [
    Example(
      title: 'Basic',
      file: 'text_field_basic.dart',
      child: TextFieldBasic(),
    ),
    Example(
      title: 'Help, error and disabled',
      description: 'The error replaces the help text and says how to fix it.',
      file: 'text_field_states.dart',
      child: TextFieldStates(),
    ),
    Example(
      title: 'Multiple lines',
      file: 'text_field_multiline.dart',
      child: TextFieldMultiline(),
    ),
    Example(
      title: 'Form with validation',
      description: 'Errors show up on save.',
      file: 'text_field_form.dart',
      child: TextFieldForm(),
    ),
  ],
);

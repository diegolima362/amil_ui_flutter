import '../catalog/entry.dart';
import '../examples/button_disabled.dart';
import '../examples/button_expand.dart';
import '../examples/button_icon.dart';
import '../examples/button_variants.dart';

const buttonEntry = Entry(
  id: 'button',
  name: 'Button',
  description: 'Native Flutter buttons with your theme. Use one primary button per screen.',
  group: EntryGroup.actions,
  examples: [
    Example(
      title: 'Variants',
      file: 'button_variants.dart',
      child: ButtonVariants(),
    ),
    Example(
      title: 'With icon',
      description:
          'The icon supports the label. An icon-only button needs a tooltip.',
      file: 'button_icon.dart',
      child: ButtonIcon(),
    ),
    Example(
      title: 'Full width',
      description: 'For narrow forms and phone screens.',
      file: 'button_expand.dart',
      child: ButtonExpand(),
    ),
    Example(
      title: 'Disabled',
      description: 'Without onPressed, the button ignores taps.',
      file: 'button_disabled.dart',
      child: ButtonDisabled(),
    ),
  ],
);
